//
//  TopButtonsView.swift
//  ApiExplorer/Subviews
//
//  Created by Douglas Adams on 10/06/24.
//

import SwiftUI

import ApiPackage

// MARK: - View

public struct TopButtonsView: View {
  
  @Environment(ViewModel.self) private var viewModel
  @AppStorage(SettingsKey.isGui.rawValue) private var isGui = true
  @AppStorage(SettingsKey.directEnabled.rawValue) private var directEnabled = false
  @AppStorage(SettingsKey.localEnabled.rawValue) private var localEnabled = true
  @AppStorage(SettingsKey.smartlinkEnabled.rawValue) private var smartlinkEnabled = false
  @AppStorage(SettingsKey.remoteRxAudioEnabled.rawValue) private var remoteRxAudioEnabled = false
  @AppStorage(SettingsKey.remoteTxAudioEnabled.rawValue) private var remoteTxAudioEnabled = false
  @AppStorage(SettingsKey.daxSelection.rawValue) private var daxSelection = DaxChoice.none
  
//  @State private var daxChanged = false
  @State private var directChanged = false
  @State private var showRxStreams = false

  private var startButtonDisabled: Bool {
    viewModel.connectionState == .disconnecting ||
      (viewModel.connectionState == .disconnected && !(directEnabled || localEnabled || smartlinkEnabled))
  }

  private var connectionButtonTitle: LocalizedStringKey {
    switch viewModel.connectionState {
    case .disconnected: "Start"
    case .connecting: "Cancel"
    case .connected: "Stop"
    case .disconnecting: "Stopping…"
    }
  }
  
  public var body: some View {
    
    HStack(spacing: 0) {
      // Connection initiation
      Button(connectionButtonTitle) {
        viewModel.settings.reloadChangedPreferences()
        viewModel.startButtonTapped()
      }
//      .foregroundColor(.primary)
      .disabled(startButtonDisabled)
      
      Spacer()
      
      Toggle("Gui", isOn: $isGui)
        .toggleStyle(CustomToggleStyle())
        .disabled(viewModel.connectionState != .disconnected)
      
      Spacer()
      
      // Connection types
      HStack(spacing: 5) {
        Toggle("Direct", isOn: Binding(
          get: { directEnabled },
          set: { viewModel.directButtonChanged($0) }
        ))
        Toggle("Local", isOn: Binding(
          get: { localEnabled },
          set: { viewModel.localButtonChanged($0) }
        ))
        Toggle("Smartlink", isOn: Binding(
          get: { smartlinkEnabled },
          set: { viewModel.smartlinkButtonChanged($0) }
        ))
      }
      .disabled(viewModel.connectionState != .disconnected)
      .toggleStyle(CustomToggleStyle())
      
      Spacer()
      
      HStack(spacing: 10) {
        Button("Dax RX Streams") {
          showRxStreams.toggle()
        }
        .buttonStyle(.bordered)
        .popover(isPresented: $showRxStreams, arrowEdge: .bottom) {
          RxStreamsView(
            selection: $daxSelection,
            api: viewModel.api,
            failedChannel: viewModel.failedDaxChannel
          )
            .frame(width: 362)
            .padding(8)
        }
        .onChange(of: daxSelection) {
          viewModel.daxSelectionChanged($0, $1)
        }

        Toggle("Rx Audio", isOn: $remoteRxAudioEnabled)
          .disabled(isGui == false)
          .toggleStyle(.button)
          .onChange(of: remoteRxAudioEnabled) { oldValue, newValue in
            viewModel.remoteRxAudioEnabledButtonChanged(newValue)
          }
        
        Toggle( "Tx Audio", isOn: $remoteTxAudioEnabled)
          .disabled(isGui == false)
          .toggleStyle(.button)
          .popover(isPresented: $remoteTxAudioEnabled) {
            NotImplementedView()
          }
//          .onChange(of: remoteTxAudioEnabled) {
//            viewModel.remoteTxAudioEnabledButtonChanged($1)
//          }
      }
    }
  }
}

// MARK: - Preview

#Preview {
  TopButtonsView()
    .environment(ViewModel(PreferencesStore()))
  
    .frame(width: 1000)
}


public struct CustomToggleStyle: ToggleStyle {
  public func makeBody(configuration: Configuration) -> some View {
    Button(action: {
      configuration.isOn.toggle()
    }) {
      configuration.label
        .padding(.vertical, 1)
        .padding(.horizontal, 12)
        .background(configuration.isOn ? Color.accentColor : Color.accentColor.opacity(0.3))
        .foregroundColor(.primary)
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
//        .overlay(
//          RoundedRectangle(cornerRadius: 4, style: .continuous)
//            .stroke(Color.accentColor.opacity(configuration.isOn ? 1 : 0.4), lineWidth: 1)
//        )
    }
    .buttonStyle(PlainButtonStyle()) // prevents default button tinting
  }
}

