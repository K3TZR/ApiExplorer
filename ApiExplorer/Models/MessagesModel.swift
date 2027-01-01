//
//  MessagesModel.swift
//  SDRApi
//
//  Created by Douglas Adams on 10/07/24.
//

import Foundation
import Synchronization
import Observation

import ApiPackage

/// A MainActor-isolated model that collects TCP messages, filters them, and formats them for display or export.
@MainActor
@Observable
public final class MessagesModel: TcpProcessor {

  public init(_ settings: PreferencesStore, historyLimit: Int = 10_000) {
    _settings = settings
    let limit = max(1, historyLimit)
    capture = Mutex(CaptureBuffer(limit: limit))
    let (stream, continuation) = AsyncStream<Void>.makeStream(bufferingPolicy: .bufferingNewest(1))
    updates = continuation
    Task { [weak self] in
      for await _ in stream {
        try? await Task.sleep(for: .milliseconds(16))
        guard let self else { return }
        await self.refresh()
      }
    }
    observeFilterSettings()
  }

  private func observeFilterSettings() {
    withObservationTracking {
      _ = _settings.messageFilter
      _ = _settings.messageFilterText
      _ = _settings.showReplies
      _ = _settings.ignoreGps
      _ = _settings.showPings
    } onChange: { [weak self] in
      Task { @MainActor [weak self] in
        guard let self else { return }
        self.reFilter()
        self.observeFilterSettings()
      }
    }
  }

  // MARK: - Public properties

  public private(set) var filteredMessages = [TcpMessage]()

  public enum Filter: String, Codable, CaseIterable, Sendable {
    case all
    case prefix
    case includes
    case excludes
    case command
    case status
    case reply
    case S0
  }

  // MARK: - Private properties

  nonisolated private let capture: Mutex<CaptureBuffer>
  nonisolated private let updates: AsyncStream<Void>.Continuation
  private var revision = 0
  private var processedCount = 0
  private let _settings: PreferencesStore
  deinit { updates.finish() }

  private var intervalFormatter: NumberFormatter = {
    let f = NumberFormatter()
    f.minimumFractionDigits = 6
    f.positiveFormat = " * ##0.000000"
    return f
  }()

  // MARK: - Public methods

  /// Discard retained and pending messages without interrupting capture.
  public func clear() {
    revision += 1
    capture.withLock { $0.clear() }
    visiblePositions.removeAll()
    processedCount = 0
    filteredMessages.removeAll()
  }

  /// Returns a newline-separated string of the filtered messages with formatted time intervals for exporting or saving.
  public func formattedMessagesText() -> String {
    let textArray = filteredMessages.compactMap { msg -> String? in
      guard let formattedInterval = intervalFormatter.string(from: NSNumber(value: msg.interval)) else { return nil }
      return formattedInterval + " " + msg.text
    }
    return textArray.joined(separator: "\n")
  }

  public func reFilter() {
    revision += 1
    processedCount = 0
    updates.yield()
  }

  public func start(_ clearOnStart: Bool) {
    if clearOnStart { clear() }
    capture.withLock { $0.start = Date() }
  }

  public func stop(_ clearOnStop: Bool) {
    capture.withLock { $0.start = nil }
    if clearOnStop { clear() }
  }

  nonisolated public func tcpProcessor(_ text: String, isInput: Bool) {
    if capture.withLock({ $0.append(text, input: isInput) }) {
      updates.yield()
    }
  }

  // Only refresh notifications are coalesced. The ring retains every line up to the limit.
  private nonisolated struct CaptureBuffer: Sendable {
    let limit: Int
    var start: Date?
    var count = 0
    var storage = [TcpMessage]()

    mutating func clear() {
      storage.removeAll()
      count = 0
    }

    mutating func append(_ text: String, input: Bool) -> Bool {
      guard let start else { return false }
      let date = Date()
      let message = TcpMessage(text: text, isInput: input, timeStamp: date, interval: date.timeIntervalSince(start))
      if storage.count < limit {
        storage.append(message)
      } else {
        storage[count % limit] = message
      }
      count += 1
      return true
    }

    func snapshot(since processed: Int) -> (lines: [TcpMessage], first: Int, end: Int) {
      let first = count - storage.count
      let lines = (max(first, processed)..<count).map { storage[$0 % limit] }
      return (lines, first, count)
    }
  }

  // Track the capture position of each visible row so hidden lines also evict old rows.
  @ObservationIgnored private var visiblePositions = [Int]()

  private func refresh() async {
    let currentRevision = revision
    let processed = processedCount
    let batch = capture.withLock { $0.snapshot(since: processed) }
    let matches = await Self.filter(batch.lines, using: Options(_settings))
    guard revision == currentRevision else { return }

    if processed == 0 {
      visiblePositions.removeAll()
      filteredMessages.removeAll()
    } else {
      let expired = visiblePositions.prefix { $0 < batch.first }.count
      if expired > 0 {
        visiblePositions.removeFirst(expired)
        filteredMessages.removeFirst(expired)
      }
    }
    let offset = batch.end - batch.lines.count
    if !matches.isEmpty {
      visiblePositions.append(contentsOf: matches.map { offset + $0 })
      filteredMessages.append(contentsOf: matches.map { batch.lines[$0] })
    }
    processedCount = batch.end
  }

  @concurrent
  private static func filter(_ lines: [TcpMessage], using options: Options) async -> [Int] {
    lines.indices.filter { options.matches(lines[$0]) }
  }

  private struct Options: Sendable {
    let filter: Filter
    let filterText: String
    let showReplies: Bool
    let ignoreGps: Bool
    let showPings: Bool

    @MainActor init(_ settings: PreferencesStore) {
      filter = settings.messageFilter
      filterText = settings.messageFilterText
      showReplies = settings.showReplies
      ignoreGps = settings.ignoreGps
      showPings = settings.showPings
    }

    nonisolated func matches(_ msg: TcpMessage) -> Bool {
      let text = msg.text
      if msg.isInput && !showReplies && text.hasPrefix("R") {
        let parts = text.split(separator: "|", omittingEmptySubsequences: false)
        if parts.count >= 3 && parts[1] == "0" && parts[2].isEmpty { return false }
      }
      if msg.isInput && ignoreGps && text.hasPrefix("S0|gps") { return false }
      if !showPings, !msg.isInput, text.hasPrefix("C"),
         let separator = text.firstIndex(of: "|"),
         text[text.index(after: separator)...].trimmingCharacters(in: .whitespacesAndNewlines) == "ping" {
        return false
      }

      switch filter {
      case .all:
        return true

      case .prefix:
        // Empty prefix shows all
        guard !filterText.isEmpty else { return true }
        // Allow user to specify with or without leading pipe
        let normalized = filterText.hasPrefix("|") ? String(filterText.dropFirst()) : filterText
        return text.localizedCaseInsensitiveContains("|" + normalized)

      case .includes:
        guard !filterText.isEmpty else { return true }
        return text.range(of: filterText, options: [.caseInsensitive]) != nil

      case .excludes:
        guard !filterText.isEmpty else { return true }
        return text.range(of: filterText, options: [.caseInsensitive]) == nil

      case .command:
        return text.hasPrefix("C")

      case .S0:
        return text.hasPrefix("S0|")

      case .status:
        // Status messages start with 'S' but exclude S0 (which is handled above)
        return text.hasPrefix("S") && !text.hasPrefix("S0|")

      case .reply:
        return text.hasPrefix("R")
      }
    }
  }
}
