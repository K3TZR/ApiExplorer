//
//  SimpleSettings.swift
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

  // MARK: - Settings Keys
  
  // MARK: - Initialization
  
  public convenience init(_ settings: UserDefaults = UserDefaults.standard) {
    self.init(settings, tokenStore: KeychainTokenStore())
  }

  init(_ settings: UserDefaults, tokenStore: any SmartlinkTokenStore) {
    _settings = settings
    _tokenStore = tokenStore
    
    Preferences.register(in: _settings)
    
    // read values from UserDefaults
    alertOnError = _settings.bool(forKey: SettingsKey.alertOnError.rawValue)
    alertOnWarning = _settings.bool(forKey: SettingsKey.alertOnWarning.rawValue)
    clearOnSend = _settings.bool(forKey: SettingsKey.clearOnSend.rawValue)
    clearOnStart = _settings.bool(forKey: SettingsKey.clearOnStart.rawValue)
    clearOnStop = _settings.bool(forKey: SettingsKey.clearOnStop.rawValue)
    commandsArray = _settings.stringArray(forKey: SettingsKey.commandsArray.rawValue) ?? []
    commandsIndex = _settings.integer(forKey: SettingsKey.commandsIndex.rawValue)
    commandToSend = _settings.string(forKey: SettingsKey.commandToSend.rawValue) ?? ""
    daxSelection = DaxChoice(rawValue: _settings.string(forKey: SettingsKey.daxSelection.rawValue) ?? DaxChoice.none.rawValue) ?? .none
    defaultGui = SelectionStorage.readSelection(from: _settings, key: SettingsKey.defaultGui.rawValue)
    defaultNonGui = SelectionStorage.readSelection(from: _settings, key: SettingsKey.defaultNonGui.rawValue)
    defaultSmartlinkGui = SelectionStorage.readSelection(from: _settings, key: SettingsKey.defaultSmartlinkGui.rawValue)
    defaultSmartlinkNonGui = SelectionStorage.readSelection(from: _settings, key: SettingsKey.defaultSmartlinkNonGui.rawValue)
    directEnabled = _settings.bool(forKey: SettingsKey.directEnabled.rawValue)
    discoveryDisplayType = DiscoveryDisplayType(rawValue: _settings.string(forKey: SettingsKey.discoveryDisplayType.rawValue) ?? DiscoveryDisplayType.vitaHeaderView.rawValue) ?? .vitaHeaderView
    discoveryPort = _settings.integer(forKey: SettingsKey.discoveryPort.rawValue)
    gotoBottom = _settings.bool(forKey: SettingsKey.gotoBottom.rawValue)
    guiClientId = _settings.string(forKey: SettingsKey.guiClientId.rawValue) ?? ""
    ignoreGps = _settings.bool(forKey: SettingsKey.ignoreGps.rawValue)
    isGui = _settings.bool(forKey: SettingsKey.isGui.rawValue)
    localEnabled = _settings.bool(forKey: SettingsKey.localEnabled.rawValue)
    lowBandwidthConnect = _settings.bool(forKey: SettingsKey.lowBandwidthConnect.rawValue)
    lowBandwidthDax = _settings.bool(forKey: SettingsKey.lowBandwidthDax.rawValue)
    messageFilter = MessagesModel.Filter(rawValue: _settings.string(forKey: SettingsKey.messageFilter.rawValue) ?? MessagesModel.Filter.all.rawValue) ?? .all
    messageFilterText = _settings.string(forKey: SettingsKey.messageFilterText.rawValue) ?? ""
    mtuValue = _settings.integer(forKey: SettingsKey.mtuValue.rawValue)
    radioObjectFilters = SelectionStorage.readFilters(RadioObjectFilter.self, from: _settings, key: SettingsKey.radioObjectFilters.rawValue)
    remoteRxAudioCompressed = _settings.bool(forKey: SettingsKey.remoteRxAudioCompressed.rawValue)
    remoteRxAudioEnabled = _settings.bool(forKey: SettingsKey.remoteRxAudioEnabled.rawValue)
    remoteTxAudioCompressed = _settings.bool(forKey: SettingsKey.remoteTxAudioCompressed.rawValue)
    remoteTxAudioEnabled = _settings.bool(forKey: SettingsKey.remoteTxAudioEnabled.rawValue)
    showPings = _settings.bool(forKey: SettingsKey.showPings.rawValue)
    showReplies = _settings.bool(forKey: SettingsKey.showReplies.rawValue)
    smartlinkEnabled = _settings.bool(forKey: SettingsKey.smartlinkEnabled.rawValue)
    smartlinkLoginRequired = _settings.bool(forKey: SettingsKey.smartlinkLoginRequired.rawValue)
    smartlinkUser = _settings.string(forKey: SettingsKey.smartlinkUser.rawValue) ?? ""
    stationName = _settings.string(forKey: SettingsKey.stationName.rawValue) ?? "ApiExplorer"
    stationObjectFilters = SelectionStorage.readFilters(StationObjectFilter.self, from: _settings, key: SettingsKey.stationObjectFilters.rawValue)
    useDefaultEnabled = _settings.bool(forKey: SettingsKey.useDefaultEnabled.rawValue)
    viewMode = ViewMode(rawValue: _settings.string(forKey: SettingsKey.viewMode.rawValue) ?? ViewMode.all.rawValue) ?? .all

    defaultsObserver = NotificationCenter.default.addObserver(
      forName: UserDefaults.didChangeNotification, object: nil, queue: .main
    ) { [weak self] _ in
      Task { @MainActor [weak self] in self?.reloadChangedPreferences() }
    }
  }

  func reloadChangedPreferences() {
    let new_alertOnError = _settings.bool(forKey: SettingsKey.alertOnError.rawValue)
    if alertOnError != new_alertOnError { alertOnError = new_alertOnError }
    let new_alertOnWarning = _settings.bool(forKey: SettingsKey.alertOnWarning.rawValue)
    if alertOnWarning != new_alertOnWarning { alertOnWarning = new_alertOnWarning }
    let new_clearOnSend = _settings.bool(forKey: SettingsKey.clearOnSend.rawValue)
    if clearOnSend != new_clearOnSend { clearOnSend = new_clearOnSend }
    let new_clearOnStart = _settings.bool(forKey: SettingsKey.clearOnStart.rawValue)
    if clearOnStart != new_clearOnStart { clearOnStart = new_clearOnStart }
    let new_clearOnStop = _settings.bool(forKey: SettingsKey.clearOnStop.rawValue)
    if clearOnStop != new_clearOnStop { clearOnStop = new_clearOnStop }
    let new_commandsArray = _settings.stringArray(forKey: SettingsKey.commandsArray.rawValue) ?? []
    if commandsArray != new_commandsArray { commandsArray = new_commandsArray }
    let new_commandsIndex = _settings.integer(forKey: SettingsKey.commandsIndex.rawValue)
    if commandsIndex != new_commandsIndex { commandsIndex = new_commandsIndex }
    let new_commandToSend = _settings.string(forKey: SettingsKey.commandToSend.rawValue) ?? ""
    if commandToSend != new_commandToSend { commandToSend = new_commandToSend }
    let new_daxSelection = DaxChoice(rawValue: _settings.string(forKey: SettingsKey.daxSelection.rawValue) ?? DaxChoice.none.rawValue) ?? .none
    if daxSelection != new_daxSelection { daxSelection = new_daxSelection }
    let new_defaultGui = SelectionStorage.readSelection(from: _settings, key: SettingsKey.defaultGui.rawValue)
    if defaultGui != new_defaultGui { defaultGui = new_defaultGui }
    let new_defaultNonGui = SelectionStorage.readSelection(from: _settings, key: SettingsKey.defaultNonGui.rawValue)
    if defaultNonGui != new_defaultNonGui { defaultNonGui = new_defaultNonGui }
    let new_defaultSmartlinkGui = SelectionStorage.readSelection(from: _settings, key: SettingsKey.defaultSmartlinkGui.rawValue)
    if defaultSmartlinkGui != new_defaultSmartlinkGui { defaultSmartlinkGui = new_defaultSmartlinkGui }
    let new_defaultSmartlinkNonGui = SelectionStorage.readSelection(from: _settings, key: SettingsKey.defaultSmartlinkNonGui.rawValue)
    if defaultSmartlinkNonGui != new_defaultSmartlinkNonGui { defaultSmartlinkNonGui = new_defaultSmartlinkNonGui }
    let new_directEnabled = _settings.bool(forKey: SettingsKey.directEnabled.rawValue)
    if directEnabled != new_directEnabled { directEnabled = new_directEnabled }
    let new_discoveryDisplayType = DiscoveryDisplayType(rawValue: _settings.string(forKey: SettingsKey.discoveryDisplayType.rawValue) ?? DiscoveryDisplayType.vitaHeaderView.rawValue) ?? .vitaHeaderView
    if discoveryDisplayType != new_discoveryDisplayType { discoveryDisplayType = new_discoveryDisplayType }
    let new_discoveryPort = _settings.integer(forKey: SettingsKey.discoveryPort.rawValue)
    if discoveryPort != new_discoveryPort { discoveryPort = new_discoveryPort }
    let new_gotoBottom = _settings.bool(forKey: SettingsKey.gotoBottom.rawValue)
    if gotoBottom != new_gotoBottom { gotoBottom = new_gotoBottom }
    let new_guiClientId = _settings.string(forKey: SettingsKey.guiClientId.rawValue) ?? ""
    if guiClientId != new_guiClientId { guiClientId = new_guiClientId }
    let new_ignoreGps = _settings.bool(forKey: SettingsKey.ignoreGps.rawValue)
    if ignoreGps != new_ignoreGps { ignoreGps = new_ignoreGps }
    let new_isGui = _settings.bool(forKey: SettingsKey.isGui.rawValue)
    if isGui != new_isGui { isGui = new_isGui }
    let new_localEnabled = _settings.bool(forKey: SettingsKey.localEnabled.rawValue)
    if localEnabled != new_localEnabled { localEnabled = new_localEnabled }
    let new_lowBandwidthConnect = _settings.bool(forKey: SettingsKey.lowBandwidthConnect.rawValue)
    if lowBandwidthConnect != new_lowBandwidthConnect { lowBandwidthConnect = new_lowBandwidthConnect }
    let new_lowBandwidthDax = _settings.bool(forKey: SettingsKey.lowBandwidthDax.rawValue)
    if lowBandwidthDax != new_lowBandwidthDax { lowBandwidthDax = new_lowBandwidthDax }
    let new_messageFilter = MessagesModel.Filter(rawValue: _settings.string(forKey: SettingsKey.messageFilter.rawValue) ?? MessagesModel.Filter.all.rawValue) ?? .all
    if messageFilter != new_messageFilter { messageFilter = new_messageFilter }
    let new_messageFilterText = _settings.string(forKey: SettingsKey.messageFilterText.rawValue) ?? ""
    if messageFilterText != new_messageFilterText { messageFilterText = new_messageFilterText }
    let new_mtuValue = _settings.integer(forKey: SettingsKey.mtuValue.rawValue)
    if mtuValue != new_mtuValue { mtuValue = new_mtuValue }
    let new_radioObjectFilters = SelectionStorage.readFilters(RadioObjectFilter.self, from: _settings, key: SettingsKey.radioObjectFilters.rawValue)
    if radioObjectFilters != new_radioObjectFilters { radioObjectFilters = new_radioObjectFilters }
    let new_remoteRxAudioCompressed = _settings.bool(forKey: SettingsKey.remoteRxAudioCompressed.rawValue)
    if remoteRxAudioCompressed != new_remoteRxAudioCompressed { remoteRxAudioCompressed = new_remoteRxAudioCompressed }
    let new_remoteRxAudioEnabled = _settings.bool(forKey: SettingsKey.remoteRxAudioEnabled.rawValue)
    if remoteRxAudioEnabled != new_remoteRxAudioEnabled { remoteRxAudioEnabled = new_remoteRxAudioEnabled }
    let new_remoteTxAudioCompressed = _settings.bool(forKey: SettingsKey.remoteTxAudioCompressed.rawValue)
    if remoteTxAudioCompressed != new_remoteTxAudioCompressed { remoteTxAudioCompressed = new_remoteTxAudioCompressed }
    let new_remoteTxAudioEnabled = _settings.bool(forKey: SettingsKey.remoteTxAudioEnabled.rawValue)
    if remoteTxAudioEnabled != new_remoteTxAudioEnabled { remoteTxAudioEnabled = new_remoteTxAudioEnabled }
    let new_showPings = _settings.bool(forKey: SettingsKey.showPings.rawValue)
    if showPings != new_showPings { showPings = new_showPings }
    let new_showReplies = _settings.bool(forKey: SettingsKey.showReplies.rawValue)
    if showReplies != new_showReplies { showReplies = new_showReplies }
    let new_smartlinkEnabled = _settings.bool(forKey: SettingsKey.smartlinkEnabled.rawValue)
    if smartlinkEnabled != new_smartlinkEnabled { smartlinkEnabled = new_smartlinkEnabled }
    let new_smartlinkLoginRequired = _settings.bool(forKey: SettingsKey.smartlinkLoginRequired.rawValue)
    if smartlinkLoginRequired != new_smartlinkLoginRequired { smartlinkLoginRequired = new_smartlinkLoginRequired }
    let new_smartlinkUser = _settings.string(forKey: SettingsKey.smartlinkUser.rawValue) ?? ""
    if smartlinkUser != new_smartlinkUser { smartlinkUser = new_smartlinkUser }
    let new_stationName = _settings.string(forKey: SettingsKey.stationName.rawValue) ?? "ApiExplorer"
    if stationName != new_stationName { stationName = new_stationName }
    let new_stationObjectFilters = SelectionStorage.readFilters(StationObjectFilter.self, from: _settings, key: SettingsKey.stationObjectFilters.rawValue)
    if stationObjectFilters != new_stationObjectFilters { stationObjectFilters = new_stationObjectFilters }
    let new_useDefaultEnabled = _settings.bool(forKey: SettingsKey.useDefaultEnabled.rawValue)
    if useDefaultEnabled != new_useDefaultEnabled { useDefaultEnabled = new_useDefaultEnabled }
    let new_viewMode = ViewMode(rawValue: _settings.string(forKey: SettingsKey.viewMode.rawValue) ?? ViewMode.all.rawValue) ?? .all
    if viewMode != new_viewMode { viewMode = new_viewMode }
  }

  deinit {
    if let defaultsObserver { NotificationCenter.default.removeObserver(defaultsObserver) }
  }
  
  // MARK: - Public (Observable) properties
  
  public var alertOnError: Bool { didSet { _settings.set(alertOnError, forKey: SettingsKey.alertOnError.rawValue) }}
  public var alertOnWarning: Bool { didSet { _settings.set(alertOnWarning, forKey: SettingsKey.alertOnWarning.rawValue) }}
  public var clearOnSend: Bool { didSet { _settings.set(clearOnSend, forKey: SettingsKey.clearOnSend.rawValue) }}
  public var clearOnStart: Bool { didSet { _settings.set(clearOnStart, forKey: SettingsKey.clearOnStart.rawValue) }}
  public var clearOnStop: Bool { didSet { _settings.set(clearOnStop, forKey: SettingsKey.clearOnStop.rawValue) }}
  public var commandsArray: [String] { didSet { _settings.set(commandsArray, forKey: SettingsKey.commandsArray.rawValue) }}
  public var commandsIndex: Int { didSet { _settings.set(commandsIndex, forKey: SettingsKey.commandsIndex.rawValue) }}
  public var commandToSend: String { didSet { _settings.set(commandToSend, forKey: SettingsKey.commandToSend.rawValue) }}
  public var daxSelection: DaxChoice { didSet { _settings.set(daxSelection.rawValue, forKey: SettingsKey.daxSelection.rawValue) }}
  public var defaultGui: PickerSelection? { didSet { SelectionStorage.writeSelection(defaultGui, to: _settings, key: SettingsKey.defaultGui.rawValue) }}
  public var defaultNonGui: PickerSelection? { didSet { SelectionStorage.writeSelection(defaultNonGui, to: _settings, key: SettingsKey.defaultNonGui.rawValue) }}
  public var defaultSmartlinkGui: PickerSelection? { didSet { SelectionStorage.writeSelection(defaultSmartlinkGui, to: _settings, key: SettingsKey.defaultSmartlinkGui.rawValue) }}
  public var defaultSmartlinkNonGui: PickerSelection? { didSet { SelectionStorage.writeSelection(defaultSmartlinkNonGui, to: _settings, key: SettingsKey.defaultSmartlinkNonGui.rawValue) }}
  public var directEnabled: Bool { didSet { _settings.set(directEnabled, forKey: SettingsKey.directEnabled.rawValue) }}
  public var discoveryDisplayType: DiscoveryDisplayType { didSet { _settings.set(discoveryDisplayType.rawValue, forKey: SettingsKey.discoveryDisplayType.rawValue) }}
  public var discoveryPort: Int { didSet { _settings.set(discoveryPort, forKey: SettingsKey.discoveryPort.rawValue) }}
  public var gotoBottom: Bool { didSet { _settings.set(gotoBottom, forKey: SettingsKey.gotoBottom.rawValue) }}
  public var guiClientId: String { didSet { _settings.set(guiClientId, forKey: SettingsKey.guiClientId.rawValue) }}
  public var ignoreGps: Bool { didSet { _settings.set(ignoreGps, forKey: SettingsKey.ignoreGps.rawValue) }}
  public var isGui: Bool { didSet { _settings.set(isGui, forKey: SettingsKey.isGui.rawValue) }}
  public var localEnabled: Bool { didSet {  _settings.set(localEnabled, forKey: SettingsKey.localEnabled.rawValue) }}
  public var lowBandwidthConnect: Bool { didSet { _settings.set(lowBandwidthConnect, forKey: SettingsKey.lowBandwidthConnect.rawValue) }}
  public var lowBandwidthDax: Bool { didSet { _settings.set(lowBandwidthDax, forKey: SettingsKey.lowBandwidthDax.rawValue) }}
  public var messageFilter: MessagesModel.Filter { didSet { _settings.set(messageFilter.rawValue, forKey: SettingsKey.messageFilter.rawValue) }}
  public var messageFilterText: String { didSet { _settings.set(messageFilterText, forKey: SettingsKey.messageFilterText.rawValue) }}
  public var mtuValue: Int { didSet { _settings.set(mtuValue, forKey: SettingsKey.mtuValue.rawValue) }}
  public var radioObjectFilters: Set<RadioObjectFilter> { didSet { _settings.set(SelectionStorage.encodeFilters(radioObjectFilters), forKey: SettingsKey.radioObjectFilters.rawValue) }}
  public var remoteRxAudioCompressed: Bool { didSet { _settings.set(remoteRxAudioCompressed, forKey: SettingsKey.remoteRxAudioCompressed.rawValue) }}
  public var remoteRxAudioEnabled: Bool { didSet { _settings.set(remoteRxAudioEnabled, forKey: SettingsKey.remoteRxAudioEnabled.rawValue) }}
  public var remoteTxAudioCompressed: Bool { didSet { _settings.set(remoteTxAudioCompressed, forKey: SettingsKey.remoteTxAudioCompressed.rawValue) }}
  public var remoteTxAudioEnabled: Bool { didSet { _settings.set(remoteTxAudioEnabled, forKey: SettingsKey.remoteTxAudioEnabled.rawValue) }}
  public var showPings: Bool { didSet { _settings.set(showPings, forKey: SettingsKey.showPings.rawValue) }}
  public var showReplies: Bool { didSet { _settings.set(showReplies, forKey: SettingsKey.showReplies.rawValue) }}
  public var smartlinkEnabled: Bool { didSet { _settings.set(smartlinkEnabled, forKey: SettingsKey.smartlinkEnabled.rawValue) }}
  public var smartlinkLoginRequired: Bool { didSet { _settings.set(smartlinkLoginRequired, forKey: SettingsKey.smartlinkLoginRequired.rawValue) }}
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

  public var smartlinkUser: String { didSet { _settings.set(smartlinkUser, forKey: SettingsKey.smartlinkUser.rawValue) }}
  public var stationName: String { didSet { _settings.set(stationName, forKey: SettingsKey.stationName.rawValue) }}
  public var stationObjectFilters: Set<StationObjectFilter> { didSet { _settings.set(SelectionStorage.encodeFilters(stationObjectFilters), forKey: SettingsKey.stationObjectFilters.rawValue) }}
  public var useDefaultEnabled: Bool { didSet { _settings.set(useDefaultEnabled, forKey: SettingsKey.useDefaultEnabled.rawValue) }}
  public var viewMode: ViewMode { didSet { _settings.set(viewMode.rawValue, forKey: SettingsKey.viewMode.rawValue) }}

  // MARK: - Private properties
  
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

    let defaults = PreferencesStore(_settings, tokenStore: _tokenStore)
    alertOnError = defaults.alertOnError
    alertOnWarning = defaults.alertOnWarning
    clearOnSend = defaults.clearOnSend
    clearOnStart = defaults.clearOnStart
    clearOnStop = defaults.clearOnStop
    commandsArray = defaults.commandsArray
    commandsIndex = defaults.commandsIndex
    commandToSend = defaults.commandToSend
    daxSelection = defaults.daxSelection
    defaultGui = defaults.defaultGui
    defaultNonGui = defaults.defaultNonGui
    defaultSmartlinkGui = defaults.defaultSmartlinkGui
    defaultSmartlinkNonGui = defaults.defaultSmartlinkNonGui
    directEnabled = defaults.directEnabled
    discoveryDisplayType = defaults.discoveryDisplayType
    discoveryPort = defaults.discoveryPort
    gotoBottom = defaults.gotoBottom
    guiClientId = defaults.guiClientId
    ignoreGps = defaults.ignoreGps
    isGui = defaults.isGui
    localEnabled = defaults.localEnabled
    lowBandwidthConnect = defaults.lowBandwidthConnect
    lowBandwidthDax = defaults.lowBandwidthDax
    messageFilter = defaults.messageFilter
    messageFilterText = defaults.messageFilterText
    mtuValue = defaults.mtuValue
    radioObjectFilters = defaults.radioObjectFilters
    remoteRxAudioCompressed = defaults.remoteRxAudioCompressed
    remoteRxAudioEnabled = defaults.remoteRxAudioEnabled
    remoteTxAudioCompressed = defaults.remoteTxAudioCompressed
    remoteTxAudioEnabled = defaults.remoteTxAudioEnabled
    showPings = defaults.showPings
    showReplies = defaults.showReplies
    smartlinkEnabled = defaults.smartlinkEnabled
    smartlinkLoginRequired = defaults.smartlinkLoginRequired
    smartlinkRefreshToken = defaults.smartlinkRefreshToken
    smartlinkUser = defaults.smartlinkUser
    stationName = defaults.stationName
    stationObjectFilters = defaults.stationObjectFilters
    useDefaultEnabled = defaults.useDefaultEnabled
    viewMode = defaults.viewMode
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
