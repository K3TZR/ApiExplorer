import Foundation
import ApiPackage

enum SettingsKey: String, CaseIterable {
    case alertOnError
    case alertOnWarning
    case clearOnSend
    case clearOnStart
    case clearOnStop
    case commandsArray
    case commandsIndex
    case commandToSend
    case daxSelection
    case defaultGui
    case defaultNonGui
    case defaultSmartlinkGui
    case defaultSmartlinkNonGui
    case directEnabled
    case discoveryDisplayType
    case discoveryPort
    case fontSize
    case gotoBottom
    case guiClientId
    case ignoreGps
    case isGui
    case localEnabled
    case lowBandwidthConnect
    case lowBandwidthDax
    case messageFilter
    case messageFilterText
    case mtuValue
    case newLineBetweenMessages
    case radioObjectFilters
    case remoteRxAudioCompressed
    case remoteRxAudioEnabled
    case remoteTxAudioCompressed
    case remoteTxAudioEnabled
    case showPings
    case showReplies
    case showTimes
    case smartlinkEnabled
    case smartlinkLoginRequired
    case smartlinkUser
    case stationName
    case stationObjectFilters
    case useDefaultEnabled
    case viewMode
    case allRadioPaneFraction
    case allStationPaneFraction
    case objectsRadioPaneFraction
  }
  

@MainActor
enum Preferences {
  static let newLineBetweenMessages = false
  static let showTimes = false
  static let fontSize = 12
  static let allRadioPaneFraction = 1.0 / 3.0
  static let allStationPaneFraction = 1.0 / 3.0
  static let objectsRadioPaneFraction = 0.5

  static let defaultValues: [String: Any] = [
    SettingsKey.alertOnError.rawValue: true,
    SettingsKey.alertOnWarning.rawValue: true,
    SettingsKey.clearOnSend.rawValue: false,
    SettingsKey.clearOnStart.rawValue: false,
    SettingsKey.clearOnStop.rawValue: false,
    SettingsKey.directEnabled.rawValue: false,
    SettingsKey.gotoBottom.rawValue: false,
    SettingsKey.ignoreGps.rawValue: false,
    SettingsKey.isGui.rawValue: true,
    SettingsKey.localEnabled.rawValue: true,
    SettingsKey.lowBandwidthConnect.rawValue: false,
    SettingsKey.lowBandwidthDax.rawValue: false,
    SettingsKey.newLineBetweenMessages.rawValue: newLineBetweenMessages,
    SettingsKey.remoteRxAudioCompressed.rawValue: false,
    SettingsKey.remoteRxAudioEnabled.rawValue: false,
    SettingsKey.remoteTxAudioCompressed.rawValue: false,
    SettingsKey.remoteTxAudioEnabled.rawValue: false,
    SettingsKey.showPings.rawValue: false,
    SettingsKey.showReplies.rawValue: false,
    SettingsKey.showTimes.rawValue: showTimes,
    SettingsKey.smartlinkEnabled.rawValue: false,
    SettingsKey.smartlinkLoginRequired.rawValue: false,
    SettingsKey.useDefaultEnabled.rawValue: false,
    SettingsKey.commandsArray.rawValue: [String](),
    SettingsKey.commandsIndex.rawValue: 0,
    SettingsKey.commandToSend.rawValue: "",
    SettingsKey.daxSelection.rawValue: DaxChoice.none.rawValue,
    SettingsKey.discoveryDisplayType.rawValue: DiscoveryDisplayType.vitaHeaderView.rawValue,
    SettingsKey.discoveryPort.rawValue: 4992,
    SettingsKey.fontSize.rawValue: fontSize,
    SettingsKey.guiClientId.rawValue: "",
    SettingsKey.messageFilter.rawValue: MessagesModel.Filter.all.rawValue,
    SettingsKey.messageFilterText.rawValue: "",
    SettingsKey.mtuValue.rawValue: 1250,
    SettingsKey.radioObjectFilters.rawValue: [String](),
    SettingsKey.smartlinkUser.rawValue: "",
    SettingsKey.stationName.rawValue: "ApiExplorer",
    SettingsKey.stationObjectFilters.rawValue: [StationObjectFilter.panadapters, .waterfalls, .slices, .meters].map(\.rawValue),
    SettingsKey.viewMode.rawValue: ViewMode.all.rawValue,
    SettingsKey.allRadioPaneFraction.rawValue: allRadioPaneFraction,
    SettingsKey.allStationPaneFraction.rawValue: allStationPaneFraction,
    SettingsKey.objectsRadioPaneFraction.rawValue: objectsRadioPaneFraction,
  ]

  static func register(in defaults: UserDefaults) {
    defaults.register(defaults: defaultValues)
  }

  static func reset(in defaults: UserDefaults, tokenStore: any SmartlinkTokenStore) throws {
    try tokenStore.write(nil)
    for key in SettingsKey.allCases {
      defaults.removeObject(forKey: key.rawValue)
    }
  }
}
