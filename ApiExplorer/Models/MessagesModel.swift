//
//  MessagesModel.swift
//  SDRApi
//
//  Created by Douglas Adams on 10/07/24.
//

import Foundation
import SwiftUI
import Observation

import ApiPackage

/// A MainActor-isolated model that collects TCP messages, filters them, and formats them for display or export.
@MainActor
@Observable
public final class MessagesModel: TcpProcessor {

  public init(_ settings: PreferencesStore) {
    _settings = settings
    let (stream, continuation) = AsyncStream<Event>.makeStream()
    events = continuation
    let initial = Options(settings)
    Task { [weak self] in
      await Self.process(stream, initial: initial, events: continuation) { [weak self] batch, replace, revision in
        guard let self, self.revision == revision else { return }
        if replace {
          self.filteredMessages = batch
        } else {
          self.filteredMessages.append(contentsOf: batch)
        }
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

  // ----------------------------------------------------------------------------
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

  // ----------------------------------------------------------------------------
  // MARK: - Private properties

  nonisolated private let events: AsyncStream<Event>.Continuation
  private var revision = 0
  private let _settings: PreferencesStore
  deinit { events.finish() }

  private var intervalFormatter: NumberFormatter = {
    let f = NumberFormatter()
    f.minimumFractionDigits = 6
    f.positiveFormat = " * ##0.000000"
    return f
  }()

  // ----------------------------------------------------------------------------
  // MARK: - Public methods

  /// Clears the current filtered view of messages without modifying the stored message history.
  public func clear() {
    revision += 1
    filteredMessages.removeAll()
    events.yield(.clear(revision))
  }

  /// Returns a newline-separated string of the filtered messages with formatted time intervals for exporting or saving.
  public func formattedMessagesText() -> String {
    let textArray = filteredMessages.compactMap { msg -> String? in
      guard let formattedInterval = intervalFormatter.string(from: NSNumber(value: msg.interval)) else { return nil }
      return formattedInterval + " " + msg.text
    }
    return textArray.joined(separator: "\n")
  }

  /// Rebuilds the filteredMessages array from the full message history using the current filter settings. This is the single source of truth for the filtered view.
  public func reFilter() {
    revision += 1
    events.yield(.filter(Options(_settings), revision))
  }

  public func removePings() {
    events.yield(.removePings)
    reFilter()
  }

  /// Starts message capture and interval timing. Optionally clears the filtered view.
  public func start(_ clearOnStart: Bool) {
    events.yield(.capture(Date()))
    if clearOnStart {
      clear()
    }
  }
    
  /// Stops message capture. Optionally clears the filtered view.
  public func stop(_ clearOnStop: Bool) {
    events.yield(.capture(nil))
    if clearOnStop {
      clear()
    }
  }

  // ----------------------------------------------------------------------------

  nonisolated public func tcpProcessor(_ text: String, isInput: Bool) {
    events.yield(.line(text, isInput, Date()))
  }

  private enum Event: Sendable {
    case capture(Date?)
    case line(String, Bool, Date)
    case filter(Options, Int)
    case clear(Int)
    case removePings
    case flush
  }

  // One consumer preserves ordering across capture, filter changes and incoming lines.
  @concurrent
  private static func process(
    _ stream: AsyncStream<Event>, initial: Options, events: AsyncStream<Event>.Continuation,
    publish: @MainActor @Sendable ([TcpMessage], Bool, Int) -> Void
  ) async {
    var options = initial
    var history = [TcpMessage]()
    var pending = [TcpMessage]()
    var start: Date?
    var revision = 0
    var scheduled = false
    for await event in stream {
      switch event {
      case .capture(let date):
        start = date
      case .clear(let next):
        revision = next
        pending.removeAll()
      case .removePings:
        history.removeAll { $0.text.contains("|ping") }
      case .filter(let updated, let next):
        revision = next
        options = updated
        pending.removeAll()
        await publish(history.filter { options.matches($0) }, true, revision)
      case .line(let text, let input, let date):
        guard let start, options.accepts(text, input: input) else { continue }
        let message = TcpMessage(text: text, isInput: input, timeStamp: date, interval: date.timeIntervalSince(start))
        history.append(message)
        guard options.matches(message) else { continue }
        pending.append(message)
        if !scheduled {
          scheduled = true
          Task {
            try? await Task.sleep(for: .milliseconds(16))
            events.yield(.flush)
          }
        }
      case .flush:
        scheduled = false
        if !pending.isEmpty {
          await publish(pending, false, revision)
          pending.removeAll()
        }
      }
    }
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

    nonisolated func accepts(_ text: String, input: Bool) -> Bool {
      if input && !showReplies && text.hasPrefix("R") {
        let parts = text.split(separator: "|", omittingEmptySubsequences: false)
        if parts.count >= 3 && parts[1] == "0" && parts[2].isEmpty { return false }
      }
      if input && ignoreGps && text.hasPrefix("S0|gps") { return false }
      return showPings || !text.contains("ping")
    }

    nonisolated func matches(_ msg: TcpMessage) -> Bool {
      let text = msg.text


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
