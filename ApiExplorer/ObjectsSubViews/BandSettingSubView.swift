//
//  BandSettingsSubView.swift
//  ApiExplorer/ObjectsSubViews
//
//  Created by Douglas Adams on 1/23/22.
//

import SwiftUI

import ApiPackage

// MARK: - View

struct BandSettingSubView: View {
  let labelWidth: CGFloat
  
  @Environment(ViewModel.self) private var viewModel

  var body: some View {
    
    if viewModel.api.bandSettings.isEmpty {
      NoBandSettingView
    } else {
      VStack(alignment: .leading, spacing: 0) {
        HeadingView
        DetailView
      }
      .textSelection(.enabled)
    }
  }
  
  @ViewBuilder
  private var NoBandSettingView: some View {
    HStack {
      Color.clear
        .frame(width: labelWidth)
      Text("----- NONE -----")
        .foregroundStyle(.red)
    }
  }
  
  @ViewBuilder
  private var HeadingView: some View {
    HStack(spacing:0) {
      Group {
        Text("BAND SET")
          .objectProperties(viewModel.api.bandSettings)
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
      .frame(width: 85, alignment: .trailing)
    }
    .foregroundStyle(.yellow)
  }
  
  @ViewBuilder
  private var DetailView: some View {
    ForEach(viewModel.api.bandSettings.sorted(by: { (Int($0.name) ?? 0) < (Int($1.name) ?? 0) })) { bandSetting in
      HStack(spacing: 0) {
        Group {
          Color.clear
          Text(bandSetting.name)
            .objectProperties(bandSetting)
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
        .frame(width: 85, alignment: .trailing)
        .monospaced()
      }
    }
  }
}

// MARK: - Preview

#Preview {
  BandSettingSubView(labelWidth: 80)
    .environment(ViewModel(PreferencesStore()))
  
    .frame(width: 1250)
}
