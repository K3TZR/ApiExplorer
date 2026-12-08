//
//  InterlockSubView.swift
//  Api6000/SubViews
//
//  Created by Douglas Adams on 8/1/22.
//

import SwiftUI

import ApiPackage

// MARK: - View

struct InterlockSubView: View {
  let labelWidth: CGFloat
  
  @Environment(ViewModel.self) var viewModel
  
  var body: some View {
    let interlock = viewModel.api.interlock
    
    VStack(alignment: .leading, spacing: 0) {
      Line1View(labelWidth: labelWidth, interlock: interlock)
      Line2View(labelWidth: labelWidth, interlock: interlock)
    }
  }
}

private struct Line1View: View {
  let labelWidth: CGFloat
  let interlock: Interlock
  
  var body: some View {
    
    HStack(spacing: 0) {
      Text("INTLCK")
        .frame(width: 80, alignment: .leading)
        .foregroundStyle(.yellow)
      
      Group {
        ToggleView(label: "Tx Allowed", isOn: interlock.txAllowed)
        ToggleView(label: "Tx1 Enabled", isOn: interlock.tx1Enabled)
        ToggleView(label: "Tx2 Enabled", isOn: interlock.tx2Enabled)
        ToggleView(label: "Tx3 Enabled", isOn: interlock.tx3Enabled)
        ToggleView(label: "Acc Tx", isOn: interlock.accTxEnabled)
        ToggleView(label: "Acc Req", isOn: interlock.accTxReqEnabled)
        ToggleView(label: "Rca Req", isOn: interlock.rcaTxReqEnabled)
      }
      .frame(width: 160, alignment: .leading)
    }
  }
}

private struct Line2View: View {
  let labelWidth: CGFloat
  let interlock: Interlock
  
  var body: some View {
    
    HStack(spacing: 0) {
      Color.clear
        .frame(width: 80, alignment: .leading)
      
      Group {
        LabeledView(label: "Delay", value: interlock.txDelay.formatted(), valueColor: .secondary)
        LabeledView(label: "Delay", value: interlock.tx1Delay.formatted(), valueColor: .secondary)
        LabeledView(label: "Delay", value: interlock.tx2Delay.formatted(), valueColor: .secondary)
        LabeledView(label: "Delay", value: interlock.tx3Delay.formatted(), valueColor: .secondary)
        LabeledView(label: "Delay", value: interlock.accTxDelay.formatted(), valueColor: .secondary)
        LabeledView(label: "Polarity", value: interlock.accTxReqPolarity ? "+" : "-", valueColor: .secondary)
        LabeledView(label: "Polarity", value: interlock.rcaTxReqPolarity ? "+" : "-", valueColor: .secondary)
      }
      .frame(width: 160, alignment: .leading)
    }
  }
}

// MARK: - Preview

#Preview {
  InterlockSubView(labelWidth: 80)
    .environment(ViewModel(SettingsModel()))
  
    .frame(width: 1000)
}
