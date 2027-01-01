//
//  ViewModel.swift
//  ApiExplorer
//
//  Created by Douglas Adams on 10/6/24.
//

import Foundation
import SwiftUI
import SwiftyPing

import ApiPackage
import AudioPackage

@MainActor
@Observable
public class ViewModel {
  // ----------------------------------------------------------------------------
  // MARK: - Initialization
  
  public init(_ settings: PreferencesStore) {
    messages = MessagesModel(settings)
    api = ApiModel()
    self.settings = settings
  }
  
  // ----------------------------------------------------------------------------
  // MARK: - Public properties
  
  // models
  public let messages: MessagesModel
  public let api: ApiModel
  public let settings: PreferencesStore

  // transient properties
  public var activeSheet: ActiveSheet?
  public var alertInfo: AlertInfo?
  public var initialized: Bool = false
  public var isConnected: Bool = false
  public var pingResult: String = ""
  public var selection: String?
#if os(iOS)
  public var showSettings: Bool = false
#endif
  
  // ----------------------------------------------------------------------------
  // MARK: - Private properties
  
  private var _smartlinkIdToken: String?
  private var pendingAlerts: [AlertInfo] = []
  private var showPickerAfterAlerts = false
  private(set) var failedDaxChannel: Int?
  private var daxPlaybackRequestId: UUID?
  
  private let kDomain             = "https://frtest.auth0.com/"
  private let kClientId           = "4Y9fEIIsVYyQo5u6jr7yBWc4lV5ugC2m"
  
  // ----------------------------------------------------------------------------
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
    updateDaxPlayback(newValue)
  }

  private func updateDaxPlayback(_ selection: DaxChoice) {
    let requestId = UUID()
    daxPlaybackRequestId = requestId
    failedDaxChannel = nil
    guard isConnected, let streamModel = api.streamModel else { return }

    if let playback = streamModel.daxRxPlayback {
      streamModel.daxRxPlayback = nil
      api.streamRemove(playback.streamId)
      Task { await playback.output.stop() }
    }

    let channel: Int? = switch selection {
    case .rx0: 1
    case .rx1: 2
    case .rx2: 3
    case .rx3: 4
    default: nil
    }
    guard let channel else { return }

    api.streamRequest(.daxRxAudioStream, daxChannel: channel) { [weak self, weak streamModel] _, reply in
      guard let self, let streamModel, api.streamModel === streamModel else { return }
      // The callback receives the full R<sequence>|<status>|<payload> reply.
      let fields = reply.split(separator: "|", omittingEmptySubsequences: false)
      guard fields.count >= 2, fields[1] == "0" else {
        if daxPlaybackRequestId == requestId { failedDaxChannel = channel }
        return
      }
      guard fields.count >= 3, let streamId = String(fields[2]).trimmed.streamId else {
        if daxPlaybackRequestId == requestId { failedDaxChannel = channel }
        appLog(.error, "Invalid stream ID for DAX channel \(channel): \(reply)")
        return
      }
      guard daxPlaybackRequestId == requestId else {
        api.streamRemove(streamId)
        return
      }

      let output = RxAudioOutput()
      streamModel.daxRxPlayback = (streamId, output)
      Task {
        do {
          try await output.start()
          if daxPlaybackRequestId != requestId || api.streamModel !== streamModel {
            await output.stop()
          }
        } catch {
          if streamModel.daxRxPlayback?.output === output {
            streamModel.daxRxPlayback = nil
            if api.streamModel === streamModel {
              api.streamRemove(streamId)
            }
            appLog(.error, "Unable to start DAX audio: \(error.localizedDescription)")
          }
        }
      }
    }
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
        do {
          try await listener.start(port: settings.discoveryPort)
          if !settings.localEnabled { await listener.stop() }
        } catch {
          settings.localEnabled = false
          appLog(.error, "Local discovery failed: \(error.localizedDescription)")
        }
      } else {
        await listener.stop()
      }
    }
  }

  public func multiflexCancelButtonTapped() {
    activeSheet = nil
  }
  
  public func multiflexConnectButtonTapped(_ disconnectHandle: String?) {
    activeSheet = nil
    if let activeSelection = api.activeSelection {
      if let disconnectHandle {
        api.activeSelection!.disconnectHandle = disconnectHandle

      } else {
        Task { await connect(activeSelection) }
      }
    }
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
          try! await api.listenerLocal!.start(port: settings.discoveryPort)

        }
        if settings.smartlinkEnabled {
          settings.directEnabled = false
          startSmartlinkListener()
        }
      }
      
      // make sure we have a Client Id
      if settings.guiClientId.isEmpty {
        settings.guiClientId = UUID().uuidString
      }
      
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
    let simplePingQ = DispatchQueue(label: "simplePingQ")
    //    var results: [String] = []
    //    print("Pinging", ipAddress )
    
    // Ping indefinitely
    let pinger = try? SwiftyPing(host: ipAddress, configuration: PingConfiguration(interval: 0.5, with: 5), queue: simplePingQ)
    //    pinger?.observer = { (response) in
    //      print("time = " + String(format: "%.3f ms", response.duration * 1000))
    //      results.append("time = " + String(format: "%.3f ms", response.duration * 1000))
    //    }
    pinger?.targetCount = 5
    pinger?.finished = { result in
      //      print(results.joined(separator: "\n"))
      let min =  String(format: "%.3f", (result.roundtrip?.minimum ?? 0) * 1_000)
      let max =  String(format: "%.3f", (result.roundtrip?.maximum ?? 0) * 1_000)
      let avg =  String(format: "%.3f", (result.roundtrip?.average ?? 0) * 1_000)
      
      self.pingResult = "Ping \(ipAddress):  Min = \(min), Max = \(max), Avg = \(avg) (ms)"
      //      self.alertInfo = AlertInfo.init("Ping Results", "Min = \(min)\nMax = \(max)\nAvg = \(avg)")
      //      self.showAlert = true
    }
    try? pinger?.startPinging()
  }
  
  public func remoteRxAudioEnabledButtonChanged(_ newValue: Bool) {
    settings.remoteRxAudioEnabled = newValue
    if isConnected {
      if newValue {
        guard let streamModel = api.streamModel else {
          settings.remoteRxAudioEnabled = false
          appLog(.error, "Unable to start Rx audio: stream model is unavailable")
          return
        }
        let output = RxAudioOutput()
        streamModel.rxAudioOutput = output
        Task {
          do {
            try await output.start()
            guard settings.remoteRxAudioEnabled, streamModel.rxAudioOutput === output else {
              await output.stop()
              return
            }
            api.remoteRxAudioRequest(compressed: settings.remoteRxAudioCompressed)
          } catch {
            if streamModel.rxAudioOutput === output {
              streamModel.rxAudioOutput = nil
              settings.remoteRxAudioEnabled = false
              appLog(.error, "Unable to start Rx audio: \(error.localizedDescription)")
            }
          }
        }
      } else {
        api.remoteRxAudioRemove()
        let output = api.streamModel?.rxAudioOutput
        api.streamModel?.rxAudioOutput = nil
        Task { await output?.stop() }
      }
    }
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
    if isConnected {
      Task { await connectionStop() }
      
    } else if settings.useDefaultEnabled {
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
  
  
  // ----------------------------------------------------------------------------
  // MARK: - Public supporting methods
  
  public func vitaHeader(_ data: Data) -> [String ]{
    var stringArray: [String] = []
    let byteStrings = data.map { String(format: "%02X", $0) }
    for i in stride(from: 0, to: 28, by: 16) {
      let row = byteStrings[i..<min(i+16, 28)].joined(separator: " ")
      stringArray.append(row)
    }
    return stringArray
  }
  
  /// Converts Data to an array of formatted hex string lines (16 bytes per row).
  public func vitaPayload(_ data: Data, _ utf8: Bool) -> [String] {
    var stringArray: [String] = []
    
    if utf8 {
      if data.count > 28 { // Ensure data has at least 28 bytes to avoid errors
        let trimmedData = data.dropFirst(28) // Skip first 28 bytes
        
        if let string = String(data: trimmedData, encoding: .utf8) {
          for i in stride(from: 0, to: 4, by: 16) {
            let startIndex = string.index(string.startIndex, offsetBy: i)
            let endIndex = string.index(startIndex, offsetBy: 4, limitedBy: string.endIndex) ?? string.endIndex
            let row = String(string[startIndex..<endIndex])
            stringArray.append(row)
          }
          for i in stride(from: 4, to: string.count, by: 16) {
            let startIndex = string.index(string.startIndex, offsetBy: i)
            let endIndex = string.index(startIndex, offsetBy: 16, limitedBy: string.endIndex) ?? string.endIndex
            let row = String(string[startIndex..<endIndex])
            stringArray.append(row)
          }
        }
      }
      
    } else {
      let byteStrings = data.map { String(format: "%02X", $0) }
      for i in stride(from: 16, to: byteStrings.count, by: 16) {
        if i == 16 {
          stringArray.append( String(repeating: " ", count: 36) + byteStrings[28...31].joined(separator: " ") )
        } else {
          let row = byteStrings[i..<min(i+16, byteStrings.count)].joined(separator: " ")
          stringArray.append(row)
        }
      }
    }
    return stringArray
  }
  
  public func vitaString(_ data: Data, _ utf8: Bool) -> String {
    var string = "--- Header ---\n"
    string += vitaHeader(data).joined(separator: "\n")
    string += "\n\n --- Payload ---\n"
    return string + vitaPayload(data, utf8).joined(separator: "\n")
  }
  
  public func payloadProperties(_ data: Data) -> KeyValuesArrayIndexed {
    //    let len = 552
    let len = data.count
    var bytes = [UInt8](repeating: 0x00, count: len)
    
    (data as NSData).getBytes(&bytes, range: NSMakeRange(0, len - 1))
    
    let payloadBytes = bytes[27...len-1]
    let text = String(decoding: payloadBytes, as: UTF8.self)
    return text.keyValuesArrayIndexed()
  }
  
  // ----------------------------------------------------------------------------
  // MARK: - Private supporting methods
  
  private func connect(_ selection: PickerSelection) async {
    messages.start(settings.clearOnStart)
    
    // attempt to connect to the selected Radio / Station
    // try to connect
    let connectTask = Task {
      do {
        try await api.connect(selection: selection,
                              isGui: settings.isGui,
                              programName: "ApiExplorer",
                              mtuValue: settings.mtuValue,
                              guiClientId: UUID(uuidString: settings.guiClientId)!,
                              lowBandwidthDax: settings.lowBandwidthDax,
                              lowBandwidthConnect: settings.lowBandwidthConnect,
                              testDelegate: messages)
        // connection succesful
        return true
        
      } catch {
        // connection attempt failed
        await api.disconnect()
        appLog(.error, "Connection FAILED, error: \(error.localizedDescription)")
        return false
      }
    }
    isConnected = await connectTask.result.get()
    if isConnected {
      appLog(.info, "Connection SUCCEEDED, ID <\(selection.radioId)>")
      updateDaxPlayback(settings.daxSelection)
      
      // start mac audio if enabled
      if settings.remoteRxAudioEnabled {
        remoteRxAudioEnabledButtonChanged(true)
      }
      
    } else {
      appLog(.debug, "Connection FAILED, ID <\(selection.radioId)>")
    }
  }
  
  private func connectionStart(_ selection: PickerSelection)  {
    // validate the radio id
    if let radio = api.radios.first(where: {$0.id == selection.radioId}) {
      api.activeSelection = selection
      
      // handle Multiflex
      if settings.isGui && radio.guiClients.count > 0 {
        activeSheet = .multiflex
        
      } else {
        Task { await connect(selection) }
      }
      
    } else {
      let message = "Radio not found, ID <\(selection.radioId)>. Select a discovered radio."
      appLog(.info, message)
      showPickerAfterAlerts = true
      showLogAlert(AlertInfo("Radio Not Found", message))
    }
  }
  
  private func connectionStop() async {
    updateDaxPlayback(.none)
    api.activeSelection = nil
    messages.stop(settings.clearOnStop)
    await api.disconnect()
    isConnected = false
    daxPlaybackRequestId = nil
    failedDaxChannel = nil
  }
}

// ----------------------------------------------------------------------------
// MARK: - Save support

import UniformTypeIdentifiers

public struct SaveDocument: FileDocument {
  public static var readableContentTypes: [UTType] { [.plainText] }
  
  var text: String
  
  public init(text: String = "") {
      self.text = text
  }

    // this initializer loads data that has been saved previously
  public init(configuration: ReadConfiguration) throws {
      if let data = configuration.file.regularFileContents,
         let string = String(data: data, encoding: .utf8) {
          text = string
      } else {
          throw CocoaError(.fileReadCorruptFile)
      }
  }
  
  public func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
      let data = text.data(using: .utf8) ?? Data()
      return FileWrapper(regularFileWithContents: data)
  }
}

