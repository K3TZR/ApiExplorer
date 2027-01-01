//
//  PreferencesStore.swift
//  ApiExplorer
//
//  Created by Douglas Adams on 12/30/24.
//

import Foundation
import OSLog

import ApiPackage

@MainActor
@Observable
public class PreferencesStore {

  // MARK: - Initialization
  
  public convenience init(_ settings: UserDefaults = UserDefaults.standard) {
    self.init(settings, tokenStore: KeychainTokenStore())
  }

  init(_ settings: UserDefaults, tokenStore: any SmartlinkTokenStore) {
    _settings = settings
    _tokenStore = tokenStore
    
    Preferences.register(in: _settings)
    
    reloadChangedPreferences()

    defaultsObserver = NotificationCenter.default.addObserver(
      forName: UserDefaults.didChangeNotification, object: nil, queue: .main
    ) { [weak self] _ in
      Task { @MainActor [weak self] in self?.reloadChangedPreferences() }
    }
  }

  // Startup, external changes and reset all use the same decoding path.
  func reloadChangedPreferences() {
    isReloading = true
    defer { isReloading = false }

    update(\.alertOnError, _settings.bool(forKey: SettingsKey.alertOnError.rawValue))
    update(\.alertOnWarning, _settings.bool(forKey: SettingsKey.alertOnWarning.rawValue))
    update(\.clearOnSend, _settings.bool(forKey: SettingsKey.clearOnSend.rawValue))
    update(\.clearOnStart, _settings.bool(forKey: SettingsKey.clearOnStart.rawValue))
    update(\.clearOnStop, _settings.bool(forKey: SettingsKey.clearOnStop.rawValue))
    update(\.commandsArray, _settings.stringArray(forKey: SettingsKey.commandsArray.rawValue) ?? [])
    update(\.commandsIndex, _settings.integer(forKey: SettingsKey.commandsIndex.rawValue))
    update(\.commandToSend, _settings.string(forKey: SettingsKey.commandToSend.rawValue) ?? "")
    update(\.daxSelection, enumValue(.daxSelection, fallback: .none))
    update(\.defaultGui, SelectionStorage.readSelection(from: _settings, key: SettingsKey.defaultGui.rawValue))
    update(\.defaultNonGui, SelectionStorage.readSelection(from: _settings, key: SettingsKey.defaultNonGui.rawValue))
    update(\.defaultSmartlinkGui, SelectionStorage.readSelection(from: _settings, key: SettingsKey.defaultSmartlinkGui.rawValue))
    update(\.defaultSmartlinkNonGui, SelectionStorage.readSelection(from: _settings, key: SettingsKey.defaultSmartlinkNonGui.rawValue))
    update(\.directEnabled, _settings.bool(forKey: SettingsKey.directEnabled.rawValue))
    update(\.discoveryDisplayType, enumValue(.discoveryDisplayType, fallback: .vitaHeaderView))
    update(\.discoveryPort, _settings.integer(forKey: SettingsKey.discoveryPort.rawValue))
    update(\.gotoBottom, _settings.bool(forKey: SettingsKey.gotoBottom.rawValue))
    update(\.guiClientId, _settings.string(forKey: SettingsKey.guiClientId.rawValue) ?? "")
    update(\.ignoreGps, _settings.bool(forKey: SettingsKey.ignoreGps.rawValue))
    update(\.isGui, _settings.bool(forKey: SettingsKey.isGui.rawValue))
    update(\.localEnabled, _settings.bool(forKey: SettingsKey.localEnabled.rawValue))
    update(\.lowBandwidthConnect, _settings.bool(forKey: SettingsKey.lowBandwidthConnect.rawValue))
    update(\.lowBandwidthDax, _settings.bool(forKey: SettingsKey.lowBandwidthDax.rawValue))
    update(\.messageFilter, enumValue(.messageFilter, fallback: .all))
    update(\.messageFilterText, _settings.string(forKey: SettingsKey.messageFilterText.rawValue) ?? "")
    update(\.mtuValue, _settings.integer(forKey: SettingsKey.mtuValue.rawValue))
    update(\.radioObjectFilters, SelectionStorage.readFilters(RadioObjectFilter.self, from: _settings, key: SettingsKey.radioObjectFilters.rawValue))
    update(\.remoteRxAudioCompressed, _settings.bool(forKey: SettingsKey.remoteRxAudioCompressed.rawValue))
    update(\.remoteRxAudioEnabled, _settings.bool(forKey: SettingsKey.remoteRxAudioEnabled.rawValue))
    update(\.remoteTxAudioCompressed, _settings.bool(forKey: SettingsKey.remoteTxAudioCompressed.rawValue))
    update(\.remoteTxAudioEnabled, _settings.bool(forKey: SettingsKey.remoteTxAudioEnabled.rawValue))
    update(\.showPings, _settings.bool(forKey: SettingsKey.showPings.rawValue))
    update(\.showReplies, _settings.bool(forKey: SettingsKey.showReplies.rawValue))
    update(\.smartlinkEnabled, _settings.bool(forKey: SettingsKey.smartlinkEnabled.rawValue))
    update(\.smartlinkLoginRequired, _settings.bool(forKey: SettingsKey.smartlinkLoginRequired.rawValue))
    update(\.smartlinkUser, _settings.string(forKey: SettingsKey.smartlinkUser.rawValue) ?? "")
    update(\.stationName, _settings.string(forKey: SettingsKey.stationName.rawValue) ?? "ApiExplorer")
    update(\.stationObjectFilters, SelectionStorage.readFilters(StationObjectFilter.self, from: _settings, key: SettingsKey.stationObjectFilters.rawValue))
    update(\.useDefaultEnabled, _settings.bool(forKey: SettingsKey.useDefaultEnabled.rawValue))
    update(\.viewMode, enumValue(.viewMode, fallback: .all))
  }

  private func update<Value: Equatable>(_ path: ReferenceWritableKeyPath<PreferencesStore, Value>, _ value: Value) {
    if self[keyPath: path] != value { self[keyPath: path] = value }
  }

  private func enumValue<Value: RawRepresentable>(_ key: SettingsKey, fallback: Value) -> Value where Value.RawValue == String {
    guard let raw = _settings.string(forKey: key.rawValue) else { return fallback }
    return Value(rawValue: raw) ?? fallback
  }

  private func save(_ value: Any, for key: SettingsKey) {
    guard !isReloading else { return }
    _settings.set(value, forKey: key.rawValue)
  }

  private func saveSelection(_ value: PickerSelection?, for key: SettingsKey) {
    guard !isReloading else { return }
    SelectionStorage.writeSelection(value, to: _settings, key: key.rawValue)
  }

  deinit {
    if let defaultsObserver { NotificationCenter.default.removeObserver(defaultsObserver) }
  }
  
  // MARK: - Public (Observable) properties
  
  public var alertOnError: Bool = false { didSet { save(alertOnError, for: .alertOnError) } }
  public var alertOnWarning: Bool = false { didSet { save(alertOnWarning, for: .alertOnWarning) } }
  public var clearOnSend: Bool = false { didSet { save(clearOnSend, for: .clearOnSend) } }
  public var clearOnStart: Bool = false { didSet { save(clearOnStart, for: .clearOnStart) } }
  public var clearOnStop: Bool = false { didSet { save(clearOnStop, for: .clearOnStop) } }
  public var commandsArray: [String] = [] { didSet { save(commandsArray, for: .commandsArray) } }
  public var commandsIndex: Int = 0 { didSet { save(commandsIndex, for: .commandsIndex) } }
  public var commandToSend: String = "" { didSet { save(commandToSend, for: .commandToSend) } }
  public var daxSelection: DaxChoice = .none { didSet { save(daxSelection.rawValue, for: .daxSelection) } }
  public var defaultGui: PickerSelection? { didSet { saveSelection(defaultGui, for: .defaultGui) } }
  public var defaultNonGui: PickerSelection? { didSet { saveSelection(defaultNonGui, for: .defaultNonGui) } }
  public var defaultSmartlinkGui: PickerSelection? { didSet { saveSelection(defaultSmartlinkGui, for: .defaultSmartlinkGui) } }
  public var defaultSmartlinkNonGui: PickerSelection? { didSet { saveSelection(defaultSmartlinkNonGui, for: .defaultSmartlinkNonGui) } }
  public var directEnabled: Bool = false { didSet { save(directEnabled, for: .directEnabled) } }
  public var discoveryDisplayType: DiscoveryDisplayType = .vitaHeaderView { didSet { save(discoveryDisplayType.rawValue, for: .discoveryDisplayType) } }
  public var discoveryPort: Int = 0 { didSet { save(discoveryPort, for: .discoveryPort) } }
  public var gotoBottom: Bool = false { didSet { save(gotoBottom, for: .gotoBottom) } }
  public var guiClientId: String = "" { didSet { save(guiClientId, for: .guiClientId) } }
  public var ignoreGps: Bool = false { didSet { save(ignoreGps, for: .ignoreGps) } }
  public var isGui: Bool = false { didSet { save(isGui, for: .isGui) } }
  public var localEnabled: Bool = false { didSet { save(localEnabled, for: .localEnabled) } }
  public var lowBandwidthConnect: Bool = false { didSet { save(lowBandwidthConnect, for: .lowBandwidthConnect) } }
  public var lowBandwidthDax: Bool = false { didSet { save(lowBandwidthDax, for: .lowBandwidthDax) } }
  public var messageFilter: MessagesModel.Filter = .all { didSet { save(messageFilter.rawValue, for: .messageFilter) } }
  public var messageFilterText: String = "" { didSet { save(messageFilterText, for: .messageFilterText) } }
  public var mtuValue: Int = 0 { didSet { save(mtuValue, for: .mtuValue) } }
  public var radioObjectFilters: Set<RadioObjectFilter> = [] { didSet { save(SelectionStorage.encodeFilters(radioObjectFilters), for: .radioObjectFilters) } }
  public var remoteRxAudioCompressed: Bool = false { didSet { save(remoteRxAudioCompressed, for: .remoteRxAudioCompressed) } }
  public var remoteRxAudioEnabled: Bool = false { didSet { save(remoteRxAudioEnabled, for: .remoteRxAudioEnabled) } }
  public var remoteTxAudioCompressed: Bool = false { didSet { save(remoteTxAudioCompressed, for: .remoteTxAudioCompressed) } }
  public var remoteTxAudioEnabled: Bool = false { didSet { save(remoteTxAudioEnabled, for: .remoteTxAudioEnabled) } }
  public var showPings: Bool = false { didSet { save(showPings, for: .showPings) } }
  public var showReplies: Bool = false { didSet { save(showReplies, for: .showReplies) } }
  public var smartlinkEnabled: Bool = false { didSet { save(smartlinkEnabled, for: .smartlinkEnabled) } }
  public var smartlinkLoginRequired: Bool = false { didSet { save(smartlinkLoginRequired, for: .smartlinkLoginRequired) } }
  public var smartlinkUser: String = "" { didSet { save(smartlinkUser, for: .smartlinkUser) } }
  public var stationName: String = "" { didSet { save(stationName, for: .stationName) } }
  public var stationObjectFilters: Set<StationObjectFilter> = [] { didSet { save(SelectionStorage.encodeFilters(stationObjectFilters), for: .stationObjectFilters) } }
  public var useDefaultEnabled: Bool = false { didSet { save(useDefaultEnabled, for: .useDefaultEnabled) } }
  public var viewMode: ViewMode = .all { didSet { save(viewMode.rawValue, for: .viewMode) } }

  public private(set) var smartlinkRefreshToken: String?

  public func loadSmartlinkRefreshToken() async -> String? {
    if let smartlinkRefreshToken { return smartlinkRefreshToken }
    let revisionAtRead = tokenRevision
    do {
      let token = try await _tokenStore.read()
      // A login or reset may have completed while the Keychain was reading.
      if tokenRevision == revisionAtRead { smartlinkRefreshToken = token }
    } catch {
      Logger.settings.error("Unable to read SmartLink token: \(error.localizedDescription, privacy: .public)")
    }
    return smartlinkRefreshToken
  }

  public func saveSmartlinkRefreshToken(_ token: String?) async {
    tokenRevision += 1
    smartlinkRefreshToken = token
    do {
      try await _tokenStore.write(token)
    } catch {
      Logger.settings.error("Unable to save SmartLink token: \(error.localizedDescription, privacy: .public)")
    }
  }

  // MARK: - Private properties

  @ObservationIgnored private var isReloading = false
  
  @ObservationIgnored nonisolated(unsafe) private var defaultsObserver: NSObjectProtocol?
  private let _settings: UserDefaults
  @ObservationIgnored private var tokenRevision = 0
  private let _tokenStore: any SmartlinkTokenStore
  
  // MARK: - Public methods
  
  /// Restores this model's settings to their defaults, leaving unrelated preferences intact.
  /// If the token cannot be deleted, no settings are reset.
  public func reset() async throws {
    try await _tokenStore.write(nil)
    tokenRevision += 1
    Preferences.reset(in: _settings)

    smartlinkRefreshToken = nil
    reloadChangedPreferences()
  }
}

private extension Logger {
  static let settings = Logger(subsystem: Bundle.main.bundleIdentifier ?? "ApiExplorer", category: "Settings")
}

extension UserDefaults {
  
  /// Save a Codable struct to UserDefaults
  func setStruct<T: Codable>(_ value: T, forKey key: String) {
    if let encoded = try? JSONEncoder().encode(value) {
      self.set(encoded, forKey: key)
    }
  }
  
  /// Retrieve a Codable struct from UserDefaults
  func getStruct<T: Codable>(forKey key: String, as type: T.Type) -> T? {
    guard let savedData = self.data(forKey: key),
          let decodedObject = try? JSONDecoder().decode(T.self, from: savedData) else {
      return nil
    }
    return decodedObject
  }
}
