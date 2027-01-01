//
//  ViewModel.swift
//  ApiExplorer
//
//  Created by Douglas Adams on 10/6/24.
//

import Foundation
import Observation

import ApiPackage

@MainActor
@Observable
public class ViewModel {
  // MARK: - Initialization
  
  public init(_ settings: PreferencesStore) {
    messages = MessagesModel(settings)
    let api = ApiModel()
    self.api = api
    audio = AudioPlaybackController(api: api, settings: settings)
    self.settings = settings
  }
  
  // MARK: - Public properties
  
  // models
  public let messages: MessagesModel
  public let api: ApiModel
  public let settings: PreferencesStore

  // transient properties
  public var activeSheet: ActiveSheet?
  public var alertInfo: AlertInfo?
  public var initialized: Bool = false
  public enum ConnectionState {
    case disconnected, connecting, connected, disconnecting
  }

  public private(set) var connectionState: ConnectionState = .disconnected
  public var isConnected: Bool { connectionState == .connected }
  @ObservationIgnored private(set) var connectionTask: Task<Void, Never>?
  public var pingResult: String { pingService.result }
  public var selection: String?
#if os(iOS)
  public var showSettings: Bool = false
#endif
  
  // MARK: - Private properties
  
  private var _smartlinkIdToken: String?
  private var pendingAlerts: [AlertInfo] = []
  private var showPickerAfterAlerts = false
  private let pingService = PingService()
  private let audio: AudioPlaybackController
  var failedDaxChannel: Int? { audio.failedDaxChannel }
  
  private let kDomain             = "https://frtest.auth0.com/"
  private let kClientId           = "4Y9fEIIsVYyQo5u6jr7yBWc4lV5ugC2m"
  
  // MARK: - Public action methods
  
  public func showLogAlert(_ info: AlertInfo) {
    if activeSheet == .picker {
      showPickerAfterAlerts = true
      pendingAlerts.append(info)
      activeSheet = nil
    } else if activeSheet == .alert || activeSheet == .simpleAlert || !pendingAlerts.isEmpty {
      pendingAlerts.append(info)
    } else {
      alertInfo = info
      activeSheet = .alert
    }
  }

  public func sheetDidDismiss() {
    if !pendingAlerts.isEmpty {
      alertInfo = pendingAlerts.removeFirst()
      activeSheet = .alert
    } else if showPickerAfterAlerts {
      showPickerAfterAlerts = false
      activeSheet = .picker
    }
  }

  public func clearTextButtonTapped() {
    settings.commandToSend = ""
  }
  
  public func daxSelectionChanged(_ oldValue: DaxChoice, _ newValue: DaxChoice) {
    settings.daxSelection = newValue
    if isConnected { audio.updateDaxPlayback(newValue) }
  }


  public func directButtonChanged(_ newValue: Bool) {
    guard newValue else { settings.directEnabled = false; return }
    alertInfo = AlertInfo("Direct Connect", "Not Implemented (yet)")
    activeSheet = .simpleAlert
    settings.directEnabled = false
  }

  public func guiButtonTapped() {
    settings.isGui.toggle()
  }

  public func localButtonChanged(_ newValue: Bool) {
    settings.localEnabled = newValue
    if newValue {
      settings.directEnabled = false
      if settings.smartlinkEnabled {
        settings.smartlinkEnabled = false
        stopSmartlinkListener()
      }
    } else {
      api.removeRadios(.local)
    }
    Task {
      guard let listener = api.listenerLocal else { return }
      if newValue {
        await startLocalDiscovery(listener)
      } else {
        await listener.stop()
      }
    }
  }

  public func multiflexCancelButtonTapped() {
    guard connectionState == .disconnected else { return }
    api.activeSelection = nil
    activeSheet = nil
  }

  public func multiflexConnectButtonTapped(_ disconnectHandle: String?) {
    guard connectionState == .disconnected, var selection = api.activeSelection else { return }
    activeSheet = nil
    selection.disconnectHandle = disconnectHandle
    beginConnection(selection)
  }
  
  public func initialize() async {
    if initialized == false {
      appLog(.debug, "application started")
      
      // initialize the Messages model
      messages.reFilter()
      
      // initialize the listeners
      api.listenerLocal = ListenerLocal(api, port: settings.discoveryPort)
      api.listenerSmartlink = ListenerSmartlink(api)

      // Older settings may have enabled both discovery modes.
      if settings.smartlinkEnabled { settings.localEnabled = false }
      // start the enabled discovery listener
      if settings.localEnabled || settings.smartlinkEnabled {
        if settings.localEnabled {
          settings.directEnabled = false
          if let listener = api.listenerLocal {
            await startLocalDiscovery(listener)
          }

        }
        if settings.smartlinkEnabled {
          settings.directEnabled = false
          startSmartlinkListener()
        }
      }
      
      _ = validatedGuiClientId()
      
      // mark as initialized
      initialized = true
    }
  }
  
  public func pickerConnectButtonTapped(_ selection: PickerSelection) {
    activeSheet = nil
    // try to connect to the selected radio / station
    connectionStart(selection)
  }
  
  public func pickerDefaultButtonTapped(_ selection: PickerSelection) {
    guard let radio = api.radios.first(where: { $0.id == selection.radioId }) else { return }
    if radio.packet.source == .smartlink {
      if settings.isGui {
        settings.defaultSmartlinkGui = settings.defaultSmartlinkGui == selection ? nil : selection
      } else {
        settings.defaultSmartlinkNonGui = settings.defaultSmartlinkNonGui == selection ? nil : selection
      }
    } else if settings.isGui {
      settings.defaultGui = settings.defaultGui?.radioId == selection.radioId ? nil : selection
    } else {
      settings.defaultNonGui = settings.defaultNonGui == selection ? nil : selection
    }
  }

  public func pickerTestButtonTapped(_ selection: String) {
    let parts = selection.split(separator: "|")
    
    // reset the result
    api.smartlinkTestResult = SmartlinkTestResult()
    // perform a connection test on the smartlink radio
    api.sendSmartlinkTest(String(parts[0]))
  }
  
  public func ping(_ ipAddress: String) {
    pingService.ping(ipAddress)
  }

  public func remoteRxAudioEnabledButtonChanged(_ newValue: Bool) {
    settings.remoteRxAudioEnabled = newValue
    if isConnected { audio.setRemoteRxEnabled(newValue) }
  }

  public func remoteTxAudioEnabledButtonChanged(_ newValue: Bool) {
    alertInfo = AlertInfo("Remote Tx Audio Enabled", "Not Implemented (yet)")
    activeSheet = .simpleAlert
    settings.remoteTxAudioEnabled = newValue
  }
  
  public func sendButtonTapped() {
    settings.commandsArray.append(settings.commandToSend.lowercased())
    // send command to the radio
    api.sendTcp(settings.commandToSend.lowercased())
    if settings.clearOnSend { clearTextButtonTapped() }
  }
  
  public func settingsDidDismiss() {
    // no action required
  }
  
  public func smartlinkButtonChanged(_ enabled: Bool) {
    settings.smartlinkEnabled = enabled
    if enabled {
      settings.directEnabled = false
      if settings.localEnabled { localButtonChanged(false) }
      startSmartlinkListener()
    } else {
      stopSmartlinkListener()
    }
  }
  
  public func smartlinkCancelButtonTapped() {
    activeSheet = nil
    settings.smartlinkEnabled = false
  }
  
  public func smartlinkLoginButtonTapped(_ user: String, _ password: String) {
    activeSheet = nil
    Task {
      guard let listener = api.listenerSmartlink,
            let tokens = await listener.requestTokens(user, password),
            listener.connect(tokens) else {
        settings.smartlinkEnabled = false
        showLogAlert(AlertInfo("SmartLink Login Failed", "Unable to sign in. Check your credentials and try again."))
        return
      }
      _smartlinkIdToken = tokens.idToken
      await settings.saveSmartlinkRefreshToken(tokens.refreshToken)
    }
  }
  
  public func smartlinkLoginDidDismiss() {
    // no action required
  }
  
  public func startButtonTapped() {
    switch connectionState {
    case .connecting:
      connectionState = .disconnecting
      connectionTask?.cancel()
      return
    case .connected:
      connectionState = .disconnecting
      connectionTask = Task { await finishDisconnect() }
      return
    case .disconnecting:
      return
    case .disconnected:
      break
    }

    if settings.useDefaultEnabled {
      let savedDefault = settings.isGui ? settings.defaultGui : settings.defaultNonGui
      let savedSource = api.radios.first(where: { $0.id == savedDefault?.radioId })?.packet.source
      // Older versions stored all discovery sources under the same key.
      if savedSource == .smartlink, let savedDefault {
        if settings.isGui {
          if settings.defaultSmartlinkGui == nil { settings.defaultSmartlinkGui = savedDefault }
          settings.defaultGui = nil
        } else {
          if settings.defaultSmartlinkNonGui == nil { settings.defaultSmartlinkNonGui = savedDefault }
          settings.defaultNonGui = nil
        }
      }
      let localDefault = settings.isGui ? settings.defaultGui : settings.defaultNonGui
      let smartlinkDefault = settings.isGui ? settings.defaultSmartlinkGui : settings.defaultSmartlinkNonGui
      let useLocal = settings.localEnabled || settings.directEnabled
      let selection = (useLocal ? localDefault : nil) ?? (settings.smartlinkEnabled ? smartlinkDefault : nil)
      if let selection {
        if useLocal && !api.radios.contains(where: { $0.id == selection.radioId }) {
          activeSheet = .picker
        } else {
          connectionStart(selection)
        }
      } else if settings.smartlinkEnabled && !useLocal {
        showPickerAfterAlerts = true
        showLogAlert(AlertInfo("No SmartLink Default", "No SmartLink default is set. Select a discovered radio."))
      } else {
        activeSheet = .picker
      }
      
    } else {
      activeSheet = .picker
    }
  }
 
  public func startSmartlinkListener()  {
    // disable direct, it is incompatable with other connection types
    settings.directEnabled = false
    
    guard settings.smartlinkLoginRequired  == false else {
      activeSheet = .smartlinkLogin
      return
    }
    
    guard let listener = api.listenerSmartlink else {
      settings.smartlinkEnabled = false
      showLogAlert(AlertInfo("SmartLink Unavailable", "The SmartLink listener is not initialized."))
      return
    }

    Task {
      let refreshToken = await settings.loadSmartlinkRefreshToken()
      guard settings.smartlinkEnabled else { return }
      if let idToken = _smartlinkIdToken, listener.isValid(idToken) {
        if !listener.connect(Tokens(idToken, refreshToken)) {
          activeSheet = .smartlinkLogin
        }
      } else if let refreshToken, !refreshToken.isEmpty {
        let tokens = await listener.refreshTokens(refreshToken)
        if let tokens { await settings.saveSmartlinkRefreshToken(tokens.refreshToken) }
        guard settings.smartlinkEnabled else { return }
        if let tokens {
          _smartlinkIdToken = tokens.idToken
          if !listener.connect(tokens) {
            activeSheet = .smartlinkLogin
          }
        } else {
          activeSheet = .smartlinkLogin
        }
      } else {
        activeSheet = .smartlinkLogin
      }
    }
  }
  
  public func stopSmartlinkListener() {
    // stop smartlink listener
    api.listenerSmartlink?.stop()
//    api.listenerSmartlink = nil
    api.removeRadios(.smartlink)
  }
  
  public func toggleDiscoveryPort() {
    if settings.discoveryPort == 4992 {
      settings.discoveryPort = 14992
    } else {
      settings.discoveryPort = 4992
    }
  }
  
  public func toggleViewMode() {
    switch settings.viewMode {
    case .messages:
      settings.viewMode = .all
    case .objects:
      settings.viewMode = .messages
    case .all:
      settings.viewMode = .objects
    }  }

  // MARK: - Private supporting methods
  
  private func startLocalDiscovery(_ listener: ListenerLocal) async {
    do {
      try await listener.start(port: settings.discoveryPort)
      if !settings.localEnabled { await listener.stop() }
    } catch {
      settings.localEnabled = false
      appLog(.error, "Local discovery failed: \(error.localizedDescription)")
    }
  }

  private func validatedGuiClientId() -> UUID {
    if let id = UUID(uuidString: settings.guiClientId) { return id }
    let id = UUID()
    settings.guiClientId = id.uuidString
    return id
  }

  private func beginConnection(_ selection: PickerSelection) {
    runConnection(selection) {
      guard self.api.radios.contains(where: { $0.id == selection.radioId }) else {
        throw ApiError.connection
      }
      try await self.api.connect(selection: selection,
                                 isGui: self.settings.isGui,
                                 programName: "ApiExplorer",
                                 mtuValue: self.settings.mtuValue,
                                 guiClientId: self.validatedGuiClientId(),
                                 lowBandwidthDax: self.settings.lowBandwidthDax,
                                 lowBandwidthConnect: self.settings.lowBandwidthConnect,
                                 testDelegate: self.messages)
    }
  }

  func runConnection(_ selection: PickerSelection, operation: @escaping @MainActor () async throws -> Void) {
    guard connectionState == .disconnected else { return }
    connectionState = .connecting
    api.activeSelection = selection
    messages.start(settings.clearOnStart)
    connectionTask = Task {
      do {
        try Task.checkCancellation()
        try await operation()
        // The transport may complete successfully after cancellation was requested.
        try Task.checkCancellation()
      } catch {
        connectionState = .disconnecting
        if !Task.isCancelled {
          appLog(.error, "Connection FAILED, error: \(error.localizedDescription)")
        }
        await finishDisconnect()
        return
      }

      connectionTask = nil
      connectionState = .connected
      appLog(.info, "Connection SUCCEEDED, ID <\(selection.radioId)>")
      audio.start()
    }
  }
  
  private func connectionStart(_ selection: PickerSelection)  {
    guard connectionState == .disconnected else { return }
    // validate the radio id
    if let radio = api.radios.first(where: {$0.id == selection.radioId}) {
      api.activeSelection = selection
      
      // handle Multiflex
      if settings.isGui && radio.guiClients.count > 0 {
        activeSheet = .multiflex
        
      } else {
        beginConnection(selection)
      }
      
    } else {
      let message = "Radio not found, ID <\(selection.radioId)>. Select a discovered radio."
      appLog(.info, message)
      showPickerAfterAlerts = true
      showLogAlert(AlertInfo("Radio Not Found", message))
    }
  }
  
  private func finishDisconnect() async {
    messages.stop(settings.clearOnStop)
    await audio.stop()
    await api.disconnect()
    connectionTask = nil
    connectionState = .disconnected
  }
}
