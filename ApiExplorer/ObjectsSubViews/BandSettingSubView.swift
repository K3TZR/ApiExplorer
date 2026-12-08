//
//  BandSettingsSubView.swift
//  SDRApi/ObjectsSubViews
//
//  Created by Douglas Adams on 1/23/22.
//

import SwiftUI

import ApiPackage

// ----------------------------------------------------------------------------
// MARK: - View

struct BandSettingSubView: View {
  let labelWidth: CGFloat

  @Environment(ViewModel.self) private var viewModel
  
//  private let labelWidth: CGFloat = 80
  private let dataWidth: CGFloat = 85

  var body: some View {
    
    let bandSettings = viewModel.api.bandSettings

    if bandSettings.isEmpty {
      HStack {
        Color.clear
          .frame(width: labelWidth)
        Text("----- NONE -----")
          .foregroundStyle(.red)
          .frame(width: 250, alignment: .leading)
      }
      
    } else {
      Grid(alignment: .trailing, horizontalSpacing: 0, verticalSpacing: 0) {
        HeadingView(labelWidth: labelWidth, dataWidth: dataWidth)
        BandSettingView(bandSettings: bandSettings, labelWidth: labelWidth, dataWidth: dataWidth)
      }
      .textSelection(.enabled)
    }
  }
}

private struct HeadingView: View {
  var labelWidth: CGFloat
  var dataWidth: CGFloat

  var body: some View {
    
    GridRow {
      Group {
        Text("BAND SET")
        Text("Band")
      }
      .frame(width: labelWidth, alignment: .leading)

      Group {
        Text("Rf Power")
        Text("Tune Power")
        Text("PTT Inh")
        Text("ACC TX")
        Text("RCA Req")
        Text("ACC Req")
        Text("RCA TX1")
        Text("RCA TX2")
        Text("RCA TX3")
        Text("HW ALC")
      }
      .frame(width: dataWidth, alignment: .trailing)
    }
    .foregroundStyle(.yellow)
  }
}

private struct BandSettingView: View {
  var bandSettings: [BandSetting]
  let labelWidth: CGFloat
  let dataWidth: CGFloat
  
  var body: some View {

    ForEach(bandSettings.sorted(by: { (Int($0.name) ?? 0) < (Int($1.name) ?? 0) })) { bandSetting in
      GridRow {
        Group {
          Color.clear
          Text(bandSetting.name)
        }
        .frame(width: labelWidth, alignment: .trailing)
        
        Group {
          Text(bandSetting.rfPower, format: .number)
          Text(bandSetting.tunePower, format: .number)
          Text("\(bandSetting.inhibit ? "ON" : "OFF")").foregroundStyle(bandSetting.inhibit ? .green : .red)
          Text("\(bandSetting.accTxEnabled ? "ON" : "OFF")").foregroundStyle(bandSetting.accTxEnabled ? .green : .red)
          Text("\(bandSetting.rcaTxReqEnabled ? "ON" : "OFF")").foregroundStyle(bandSetting.rcaTxReqEnabled ? .green : .red)
          Text("\(bandSetting.accTxReqEnabled ? "ON" : "OFF")").foregroundStyle(bandSetting.accTxReqEnabled ? .green : .red)
          Text("\(bandSetting.tx1Enabled ? "ON" : "OFF")").foregroundStyle(bandSetting.tx1Enabled ? .green : .red)
          Text("\(bandSetting.tx2Enabled ? "ON" : "OFF")").foregroundStyle(bandSetting.tx2Enabled ? .green : .red)
          Text("\(bandSetting.tx3Enabled ? "ON" : "OFF")").foregroundStyle(bandSetting.tx3Enabled ? .green : .red)
          Text("\(bandSetting.hwAlcEnabled ? "ON" : "OFF")").foregroundStyle(bandSetting.hwAlcEnabled ? .green : .red)
        }
        .frame(width: dataWidth, alignment: .trailing)
        .monospaced()
      }
    }
  }
}

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  BandSettingSubView(labelWidth: 80)
    .environment(ViewModel(SettingsModel()))
  
    .frame(width: 1250)
}
