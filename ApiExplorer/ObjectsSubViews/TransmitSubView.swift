//
//  TransmitSubView.swift
//  Api6000/SubViews
//
//  Created by Douglas Adams on 1/23/22.
//

import SwiftUI

import ApiPackage

// MARK: - View

struct TransmitSubView: View {
  let labelWidth: CGFloat
  
  @Environment(ViewModel.self) var viewModel
  
  var body: some View {
    Group {
      let transmit = viewModel.api.transmit
      VStack(alignment: .leading, spacing: 0) {
        HeadingView(labelWidth: labelWidth)
        TransmitView(labelWidth: labelWidth, transmit: transmit)
        CwView(labelWidth: labelWidth, transmit: transmit)
      }
    }
  }
}

private struct HeadingView: View {
  let labelWidth: CGFloat
  
  var body: some View {
    
    HStack(spacing: 0) {
      Text("Transmit")
        .frame(width: labelWidth, alignment: .leading)
        .foregroundStyle(.yellow)
      Text("Mode")
        .foregroundStyle(.yellow)
    }
  }
}

private struct TransmitView: View {
  let labelWidth: CGFloat
  let transmit: Transmit
  
  var body: some View {
    
    HStack(spacing: 0) {
      Color.clear
        .frame(width: labelWidth, alignment: .leading)
      
      Group {
        Text("PHONE")
        ToggleView(label: "Compander", isOn: transmit.companderEnabled)
        ToggleView(label: "Processor", isOn: transmit.speechProcessorEnabled)
        ToggleView(label: "Monitor", isOn: transmit.txMonitorEnabled)
        ToggleView(label: "Mic Acc", isOn: transmit.micAccEnabled)
        ToggleView(label: "Dax", isOn: transmit.daxEnabled)
        ToggleView(label: "Vox", isOn: transmit.voxEnabled)
        LabeledView(label: "Vox Delay", value: String(transmit.voxDelay))
        LabeledView(label: "Vox Level", value: String(transmit.voxLevel))
      }
      .frame(width: 100, alignment: .leading)
    }
  }
}

private struct CwView: View {
  let labelWidth: CGFloat
  var transmit: Transmit
  
  var body: some View {
    
    HStack(spacing: 0) {
      Color.clear
        .frame(width: labelWidth)
      
      Group {
        Text("CW")
        ToggleView(label: "Sidetone", isOn: transmit.cwSidetoneEnabled)
        LabeledView(label: "Level", value: String(transmit.cwMonitorGain))
        LabeledView(label: "Pan", value: String(transmit.cwMonitorPan))
        LabeledView(label: "Pitch", value: String(transmit.cwPitch))
        LabeledView(label: "Speed", value: String(transmit.cwSpeed))
      }
      .frame(width: 100, alignment: .leading)
    }
  }
}

// MARK: - Preview

#Preview {
  TransmitSubView(labelWidth: 80)
    .environment(ViewModel(SettingsModel()))
  
    .frame(minWidth: 1000)
}

