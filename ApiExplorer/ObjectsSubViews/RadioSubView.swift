//
//  RadioSubView.swift
//  Api6000/SubViews
//
//  Created by Douglas Adams on 1/23/22.
//

import SwiftUI

import ApiPackage

// MARK: - View

struct RadioSubView: View {
  let radio: Radio?
  let viewMode: ViewMode
  
  @Environment(ViewModel.self) var viewModel
  
  private let labelWidth: CGFloat = 200
  
  var body: some View {
    
    if let radio {
      VStack(alignment: .leading, spacing: 0) {
        Line1View
        Line2View
        Line3View
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      
      if viewMode != .messages {
        DetailView(filters: viewModel.settings.radioObjectFilters, radio: radio)
      }
      //      }
    } else {
      Spacer()
    }
  }
  
  @ViewBuilder
  private var Line1View: some View {
    if let radio {
      HStack(spacing: 0) {
        Text(radio.packet.nickname)
          .frame(width: labelWidth, alignment: .leading)
          .bold()
          .foregroundStyle(radio.packet.source == .local ? .green : .red)
          .truncationMode(.tail)
          .lineLimit(1)   // This is critical
          .clipped()
          .help(radio.packet.nickname)
          .accessibilityLabel("Nickname: \(radio.packet.nickname)")
        
        Group {
          LabeledView(label: "Model", value: radio.packet.model)
          LabeledView(label: "ip", value: radio.packet.publicIp)
          LabeledView(label: "FW", value: radio.packet.version)
          LabeledView(label: "FW", value: radio.packet.version)
        }
        .frame(width: 150, alignment: .leading)
        .foregroundColor(.secondary)
        
        LabeledView(label: "Serial", value: radio.packet.serial)
          .frame(alignment: .leading)
          .foregroundColor(.secondary)
      }
    }
  }
  
  @ViewBuilder
  private var Line2View: some View {
    if let radio {
      HStack(spacing: 0) {
        Color.clear
          .frame(width: labelWidth, height: 0)
        Group {
          LabeledView(label: "HW", value: viewModel.api.hardwareVersion ?? "")
          LabeledView(label: "Uptime", value: "\(radio.uptime)")
        }
        .frame(width: 150, alignment: .leading)
        .foregroundColor(.secondary)
        
        LabeledView(label: "Ant List", value: radio.antList.joined(separator: ", "))
          .frame(alignment: .leading)
          .foregroundColor(.secondary)
      }
    }
  }
  
  @ViewBuilder
  private var Line3View: some View {
    if let radio {
      HStack(spacing: 0) {
        Color.clear
          .frame(width: labelWidth, height: 0)
        Group {
          ToggleView(label: "TNF's Enabled", isOn: radio.tnfsEnabled)
          ToggleView(label: "MF Enabled", isOn: radio.multiflexEnabled)
        }
        .frame(width: 150, alignment: .leading)
        .foregroundColor(.secondary)
        
        LabeledView(label: "Mic List", value: radio.micList.joined(separator: ", "))
          .frame(alignment: .leading)
          .foregroundColor(.secondary)
      }
    }
  }
}

private struct DetailView: View {
  let filters: Set<String>
  let radio: Radio
  
  @Environment(ViewModel.self) var viewModel
  
  private let labelWidth: CGFloat = 80
  
  var body: some View {
    ScrollView([.vertical]) {
      VStack(alignment: .leading, spacing: 4) {
        
        if filters.contains(RadioObjectFilter.amplifiers.rawValue) {AmplifierSubView(labelWidth: labelWidth)}
        if filters.contains(RadioObjectFilter.atu.rawValue) {AtuSubView(labelWidth: labelWidth, radio: radio)}
        if filters.contains(RadioObjectFilter.bandSettings.rawValue) {BandSettingSubView(labelWidth: labelWidth)}
        if filters.contains(RadioObjectFilter.cwx.rawValue) {CwxSubView(labelWidth: labelWidth)}
        if filters.contains(RadioObjectFilter.equalizers.rawValue) {EqualizerSubView(labelWidth: labelWidth)}
        if filters.contains(RadioObjectFilter.gps.rawValue) {GpsSubView(labelWidth: labelWidth, radio: radio)}
        if filters.contains(RadioObjectFilter.interlocks.rawValue) {InterlockSubView(labelWidth: labelWidth)}
        if filters.contains(RadioObjectFilter.memories.rawValue) {MemorySubView(labelWidth: labelWidth)}
        if filters.contains(RadioObjectFilter.meters.rawValue) {MeterSubView(labelWidth: labelWidth)}
        if filters.contains(RadioObjectFilter.streams.rawValue) {StreamSubView()}
        if filters.contains(RadioObjectFilter.profiles.rawValue) {ProfileSubView()}
        if filters.contains(RadioObjectFilter.tnfs.rawValue) {TnfSubView(labelWidth: labelWidth)}
        if filters.contains(RadioObjectFilter.transmit.rawValue) {TransmitSubView(labelWidth: labelWidth)}
        if filters.contains(RadioObjectFilter.usbCables.rawValue) {UsbCableSubView(labelWidth: labelWidth)}
        if filters.contains(RadioObjectFilter.wan.rawValue) {WanSubView(labelWidth: labelWidth)}
        if filters.contains(RadioObjectFilter.waveforms.rawValue) {WaveformSubView(labelWidth: labelWidth)}
        if filters.contains(RadioObjectFilter.xvtrs.rawValue) {XvtrSubView(labelWidth: labelWidth)}
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .textSelection(.enabled)
      .font(.system(size: CGFloat(viewModel.settings.fontSize), weight: .regular, design: .monospaced))
    }
  }
}

// MARK: - Preview

#Preview {
  RadioSubView(radio: nil, viewMode: .all)
    .environment(ViewModel(SettingsModel()))
  
    .frame(minWidth: 1000)
}
