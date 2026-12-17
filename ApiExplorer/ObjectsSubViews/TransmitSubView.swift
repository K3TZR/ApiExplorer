//
//  TransmitSubView.swift
//  ApiExplorer/ObjectsSubViews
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
      VStack(alignment: .leading, spacing: 0) {
        HeadingView
        TransmitView
        CwView
      }
    }
  }

  @ViewBuilder
  private var HeadingView: some View {
    HStack(spacing: 0) {
      Text("Transmit")
        .objectProperties(viewModel.api.transmit)
        .frame(width: labelWidth, alignment: .leading)
        .foregroundStyle(.yellow)
      Text("Mode")
        .foregroundStyle(.yellow)
    }
  }

  @ViewBuilder
  private var TransmitView: some View {
    HStack(spacing: 0) {
      Color.clear
        .frame(width: labelWidth, alignment: .leading)
      
      Group {
        Text("PHONE")
        ToggleView(label: "Compander", isOn: viewModel.api.transmit.companderEnabled)
        ToggleView(label: "Processor", isOn: viewModel.api.transmit.speechProcessorEnabled)
        ToggleView(label: "Monitor", isOn: viewModel.api.transmit.txMonitorEnabled)
        ToggleView(label: "Mic Acc", isOn: viewModel.api.transmit.micAccEnabled)
        ToggleView(label: "Dax", isOn: viewModel.api.transmit.daxEnabled)
        ToggleView(label: "Vox", isOn: viewModel.api.transmit.voxEnabled)
        LabeledView(label: "Vox Delay", value: String(viewModel.api.transmit.voxDelay))
        LabeledView(label: "Vox Level", value: String(viewModel.api.transmit.voxLevel))
      }
      .frame(width: 100, alignment: .leading)
    }
  }
  
  @ViewBuilder
  private var CwView: some View {
    HStack(spacing: 0) {
      Color.clear
        .frame(width: labelWidth)
      
      Group {
        Text("CW")
        ToggleView(label: "Sidetone", isOn: viewModel.api.transmit.cwSidetoneEnabled)
        LabeledView(label: "Level", value: String(viewModel.api.transmit.cwMonitorGain))
        LabeledView(label: "Pan", value: String(viewModel.api.transmit.cwMonitorPan))
        LabeledView(label: "Pitch", value: String(viewModel.api.transmit.cwPitch))
        LabeledView(label: "Speed", value: String(viewModel.api.transmit.cwSpeed))
      }
      .frame(width: 100, alignment: .leading)
    }
  }
}

// MARK: - Preview

#Preview {
  TransmitSubView(labelWidth: 80)
    .environment(ViewModel(PreferencesStore()))
  
    .frame(minWidth: 1000)
}

