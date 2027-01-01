//
//  RadioSubView.swift
//  ApiExplorer/ObjectsSubViews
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
  
  @AppStorage(SettingsKey.radioObjectFilters.rawValue) private var radioFiltersData = SelectionStorage.encodeFilters(Set<RadioObjectFilter>())
  private let labelWidth: CGFloat = 200
  
  var body: some View {
    
    if let radio {
      VStack(alignment: .leading, spacing: 0) {
        Line1View
        Line2View
        Line3View
        Divider()
          .background(.green)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      
      if viewMode != .messages {
        DetailView(filters: SelectionStorage.decodeFilters(RadioObjectFilter.self, from: radioFiltersData) ?? [], radio: radio)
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
          .objectProperties(radio)
          .frame(width: labelWidth, alignment: .leading)
          .bold()
          .foregroundStyle(radio.packet.source == .local ? .green : .red)
          .truncationMode(.tail)
          .lineLimit(1)   // This is critical
          .clipped()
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
  let filters: Set<RadioObjectFilter>
  let radio: Radio
  
  @Environment(ViewModel.self) var viewModel
  
  private let labelWidth: CGFloat = 80
  @AppStorage(SettingsKey.fontSize.rawValue) private var fontSize = Preferences.fontSize
  
  var body: some View {
    ScrollView([.vertical]) {
      VStack(alignment: .leading, spacing: 4) {
        
        ForEach(RadioObjectFilter.allCases, id: \.self) { filter in
          if filters.contains(filter) {
            switch filter {
            case .amplifiers: AmplifierSubView(labelWidth: labelWidth)
            case .atu: AtuSubView(labelWidth: labelWidth, radio: radio)
            case .bandSettings: BandSettingSubView(labelWidth: labelWidth)
            case .cwx: CwxSubView(labelWidth: labelWidth)
            case .equalizers: EqualizerSubView(labelWidth: labelWidth)
            case .gps: GpsSubView(labelWidth: labelWidth, radio: radio)
            case .interlocks: InterlockSubView(labelWidth: labelWidth)
            case .memories: MemorySubView(labelWidth: labelWidth)
            case .meters: MeterSubView(labelWidth: labelWidth)
            case .streams: StreamSubView(labelWidth: labelWidth)
            case .profiles: ProfileSubView(labelWidth: labelWidth)
            case .tnfs: TnfSubView(labelWidth: labelWidth)
            case .transmit: TransmitSubView(labelWidth: labelWidth)
            case .usbCables: UsbCableSubView(labelWidth: labelWidth)
            case .wan: WanSubView(labelWidth: labelWidth)
            case .waveforms: WaveformSubView(labelWidth: labelWidth)
            case .xvtrs: XvtrSubView(labelWidth: labelWidth)
            }
          }
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .textSelection(.enabled)
      .font(.system(size: CGFloat(fontSize), weight: .regular, design: .monospaced))
#if os(macOS)
      .background(AlwaysVisibleScroller())
#endif
    }
  }
}

// MARK: - Preview

#Preview {
  RadioSubView(radio: nil, viewMode: .all)
    .environment(ViewModel(PreferencesStore()))
  
    .frame(minWidth: 1000)
}
