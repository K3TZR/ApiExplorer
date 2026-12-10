//
//  SettingsView.swift
//  ApiExplorer
//
//  Created by Douglas Adams on 3/1/25.
//


import SwiftUI

import ApiPackage

// ----------------------------------------------------------------------------
// MARK: - View(s)

public struct SettingsView: View {
  
  @Environment(ViewModel.self) private var viewModel
  @Environment(\.dismiss) var dismiss
  @AppStorage(SettingsKey.fontSize.rawValue) private var fontSize = Preferences.fontSize
  @AppStorage(SettingsKey.discoveryPort.rawValue) private var discoveryPort = 4992
  @AppStorage(SettingsKey.localEnabled.rawValue) private var localEnabled = true
  @AppStorage(SettingsKey.stationName.rawValue) private var stationName = "ApiExplorer"
  @AppStorage(SettingsKey.alertOnError.rawValue) private var alertOnError = true
  @AppStorage(SettingsKey.alertOnWarning.rawValue) private var alertOnWarning = true
  @AppStorage(SettingsKey.clearOnStart.rawValue) private var clearOnStart = false
  @AppStorage(SettingsKey.clearOnStop.rawValue) private var clearOnStop = false
  @AppStorage(SettingsKey.ignoreGps.rawValue) private var ignoreGps = false
  @AppStorage(SettingsKey.lowBandwidthConnect.rawValue) private var lowBandwidthConnect = false
  @AppStorage(SettingsKey.lowBandwidthDax.rawValue) private var lowBandwidthDax = false
  @AppStorage(SettingsKey.smartlinkLoginRequired.rawValue) private var smartlinkLoginRequired = false
  @AppStorage(SettingsKey.remoteRxAudioCompressed.rawValue) private var remoteRxAudioCompressed = false
  @AppStorage(SettingsKey.remoteTxAudioCompressed.rawValue) private var remoteTxAudioCompressed = false
  @AppStorage(SettingsKey.useDefaultEnabled.rawValue) private var useDefaultEnabled = false
  
  func version() -> String {
    let versions = Bundle.main.infoDictionary!["CFBundleShortVersionString"] as? String ?? "?"
    let build   = Bundle.main.infoDictionary![kCFBundleVersionKey as String] as? String ?? "?"
    return versions + ".\(build)"

  }
  public var body: some View {

    VStack {

      Grid(alignment: .leading) {
        GridRow {
          Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
          Text("Settings")
            .font(.title)
        }
        
        Divider()
          .frame(height: 2)
          .background(Color.gray)
        
        GridRow {
          Text("Station Name")
          TextField("", text: $stationName)
            .frame(width: 200)
        }
        
        GridRow {
          Text("Alert on Error")
          Toggle("", isOn: $alertOnError)
        }
        
        GridRow {
          Text("Alert on Warning")
          Toggle("", isOn: $alertOnWarning)
        }
        
        GridRow {
          Text("Clear messages on Start")
          Toggle("", isOn: $clearOnStart)
        }
        
        GridRow {
          Text("Clear messages on Stop")
          Toggle("", isOn: $clearOnStop)
        }
        
        GridRow {
          Text("Discovert Port")
          Picker("", selection: $discoveryPort) {
            Text(4992, format: .number)
              .tag(4992)
            Text(14992, format: .number)
              .tag(14992)
          }
          .labelsHidden()
//          .frame(width: 75)
          .onChange(of: discoveryPort) {
            localEnabled = false
          }
        }
        
        GridRow {
          Text("Ignore Gps status")
          Toggle("", isOn: $ignoreGps)
        }
        
        GridRow {
          Text("Low BW Connect")
          Toggle("", isOn: $lowBandwidthConnect)
        }
        
        GridRow {
          Text("Low BW Dax")
          Toggle("", isOn: $lowBandwidthDax)
        }
        
        GridRow {
          Text("Require Smartlink Login")
          Toggle("", isOn: $smartlinkLoginRequired)
        }
        
        GridRow {
          Text("Rx Audio compression")
          Toggle("", isOn: $remoteRxAudioCompressed)
        }
        
        GridRow {
          Text("Tx Audio compression")
          Toggle("", isOn: $remoteTxAudioCompressed)
        }
        
        GridRow {
          Text("Use saved Defaults")
          Toggle("", isOn: $useDefaultEnabled)
        }
        
        GridRow {
            Text("Font Size")
            Picker("", selection: $fontSize) {
              Text(8, format: .number).tag(8)
              Text(10, format: .number).tag(10)
              Text(12, format: .number).tag(12)
              Text(14, format: .number).tag(14)
            }
            .labelsHidden()
        }
      }
      
      Divider()
        .frame(height: 2)
        .background(Color.gray)
      
      HStack() {
        Text("v" + version())
        Spacer()
        Button("Close") { dismiss() }
          .keyboardShortcut(.defaultAction)
#if os(iOS)
          .buttonStyle(.bordered)
#endif
      }
    }
    .padding()
  }
}

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview("SettingsView") {
  SettingsView()
    .environment(ViewModel(PreferencesStore()))
}
