//
//  InterlockSubView.swift
//  ApiExplorer/ObjectsSubViews
//
//  Created by Douglas Adams on 8/1/22.
//

import SwiftUI

import ApiPackage

// MARK: - View

struct InterlockSubView: View {
  let labelWidth: CGFloat

  @Environment(ViewModel.self) private var viewModel

  var body: some View {
    
    VStack(alignment: .leading, spacing: 0) {
      Line1View
      Line2View
    }
  }

  @ViewBuilder
  private var Line1View: some View {
    HStack(spacing: 0) {
      Text("INTLCK")
        .objectProperties(viewModel.api.interlock)
        .frame(width: 80, alignment: .leading)
        .foregroundStyle(.yellow)
      
      Group {
        ToggleView(label: "Tx Allowed", isOn: viewModel.api.interlock.txAllowed)
        ToggleView(label: "Tx1 Enabled", isOn: viewModel.api.interlock.tx1Enabled)
        ToggleView(label: "Tx2 Enabled", isOn: viewModel.api.interlock.tx2Enabled)
        ToggleView(label: "Tx3 Enabled", isOn: viewModel.api.interlock.tx3Enabled)
        ToggleView(label: "Acc Tx", isOn: viewModel.api.interlock.accTxEnabled)
        ToggleView(label: "Acc Req", isOn: viewModel.api.interlock.accTxReqEnabled)
        ToggleView(label: "Rca Req", isOn: viewModel.api.interlock.rcaTxReqEnabled)
      }
      .frame(width: 160, alignment: .leading)
    }
  }

  @ViewBuilder
  private var Line2View: some View {
    HStack(spacing: 0) {
      Color.clear
        .frame(width: 80, alignment: .leading)
      
      Group {
        LabeledView(label: "Delay", value: viewModel.api.interlock.txDelay.formatted(), valueColor: .secondary)
        LabeledView(label: "Delay", value: viewModel.api.interlock.tx1Delay.formatted(), valueColor: .secondary)
        LabeledView(label: "Delay", value: viewModel.api.interlock.tx2Delay.formatted(), valueColor: .secondary)
        LabeledView(label: "Delay", value: viewModel.api.interlock.tx3Delay.formatted(), valueColor: .secondary)
        LabeledView(label: "Delay", value: viewModel.api.interlock.accTxDelay.formatted(), valueColor: .secondary)
        LabeledView(label: "Polarity", value: viewModel.api.interlock.accTxReqPolarity ? "+" : "-", valueColor: .secondary)
        LabeledView(label: "Polarity", value: viewModel.api.interlock.rcaTxReqPolarity ? "+" : "-", valueColor: .secondary)
      }
      .frame(width: 160, alignment: .leading)
    }
  }
}

// MARK: - Preview

#Preview {
  InterlockSubView(labelWidth: 80)
    .environment(ViewModel(PreferencesStore()))
  
    .frame(width: 1000)
}
