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
      VStack(alignment: .leading, spacing: 4) {
        Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 0) {
          GridRow {
            Text(radio.packet.nickname)
              .frame(width: labelWidth, alignment: .leading)
              .bold()
//              .underline()
//              .font(.title)
              .foregroundStyle(radio.packet.source == .local ? .green : .red)
              .gridColumnAlignment(.leading)
              .truncationMode(.tail)
              .lineLimit(1)   // This is critical
              .clipped()
              .help(radio.packet.nickname)
              .accessibilityLabel("Nickname: \(radio.packet.nickname)")
            
            LabeledView(label: "Model", value: radio.packet.model)
            LabeledView(label: "ip", value: radio.packet.publicIp)
            LabeledView(label: "FW", value: radio.packet.version)
              .foregroundStyle( radio.alpha ? .red : .secondary)
            LabeledView(label: "FW", value: radio.packet.version)
            LabeledView(label: "Serial", value: radio.packet.serial)
              .gridCellColumns(2)
       }
          
          GridRow {
            Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
            
  
            LabeledView(label: "HW", value: viewModel.api.hardwareVersion ?? "")
            LabeledView(label: "Uptime", value: "\(radio.uptime)")
            LabeledView(label: "Ant List", value: radio.antList.joined(separator: ", "))
              .gridCellColumns(3)
            
        }
          
          GridRow {
            Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])

            ToggleView(label: "TNF's Enabled", isOn: radio.tnfsEnabled)
            ToggleView(label: "MF Enabled", isOn: radio.multiflexEnabled)
            LabeledView(label: "Mic List", value: radio.micList.joined(separator: ", "))
              .gridCellColumns(3)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        
        if viewMode != .messages {
          DetailView(filters: viewModel.settings.radioObjectFilters, radio: radio)
        }
      }
    } else {
      Spacer()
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

        if filters.contains(RadioObjectFilter.amplifiers.rawValue) {
          AmplifierSubView(labelWidth: labelWidth, amplifiers: viewModel.api.amplifiers)}
        if filters.contains(RadioObjectFilter.atu.rawValue) {AtuSubView(labelWidth: labelWidth, radio: radio)}
        if filters.contains(RadioObjectFilter.bandSettings.rawValue) {
          BandSettingSubView(labelWidth: labelWidth, bandSettings: viewModel.api.bandSettings)}
        if filters.contains(RadioObjectFilter.cwx.rawValue) {CwxSubView(labelWidth: labelWidth)}
        if filters.contains(RadioObjectFilter.equalizers.rawValue) {
          EqualizerSubView(labelWidth: labelWidth, equalizers: viewModel.api.equalizers)}
        if filters.contains(RadioObjectFilter.gps.rawValue) {
          GpsSubView(labelWidth: labelWidth, radio: radio, gps: viewModel.api.gps)}
        if filters.contains(RadioObjectFilter.interlocks.rawValue) {
          InterlockSubView(labelWidth: labelWidth, interlock: viewModel.api.interlock)}
        if filters.contains(RadioObjectFilter.memories.rawValue) {
          MemorySubView(labelWidth: labelWidth, memories: viewModel.api.memories)}
        if filters.contains(RadioObjectFilter.meters.rawValue) {
          MeterSubView(labelWidth: labelWidth, meters: viewModel.api.meters)}
        if filters.contains(RadioObjectFilter.streams.rawValue) {StreamSubView()}
        if filters.contains(RadioObjectFilter.profiles.rawValue) {ProfileSubView()}
        if filters.contains(RadioObjectFilter.tnfs.rawValue) {TnfSubView(labelWidth: labelWidth)}
        if filters.contains(RadioObjectFilter.transmit.rawValue) {TransmitSubView(labelWidth: labelWidth)}
        if filters.contains(RadioObjectFilter.usbCables.rawValue) {UsbCableSubView(labelWidth: labelWidth)}
        if filters.contains(RadioObjectFilter.wan.rawValue) {WanSubView(labelWidth: labelWidth)}
        if filters.contains(RadioObjectFilter.waveforms.rawValue) {WaveformSubView()}
        if filters.contains(RadioObjectFilter.xvtrs.rawValue) {XvtrSubView()}
      }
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
