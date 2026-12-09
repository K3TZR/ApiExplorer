//
//  XvtrSubView.swift
//  Api6000/SubViews
//
//  Created by Douglas Adams on 4/12/25.
//

import SwiftUI

import ApiPackage

// ----------------------------------------------------------------------------
// MARK: - View

struct XvtrSubView: View {
  let labelWidth: CGFloat
  
  @Environment(ViewModel.self) private var viewModel
  
  var body: some View {
        
    if !viewModel.api.xvtrs.isEmpty {
      NoneView
    } else {
      VStack(alignment: .leading, spacing: 0) {
        HeadingView
        DetailView
      }
    }
  }
  
  @ViewBuilder
  private var NoneView: some View {
    HStack(spacing: 0) {
      Text("XVTR")
        .frame(width: labelWidth, alignment: .leading)
        .foregroundStyle(.yellow)
      
      Text("----- NONE -----")
        .foregroundStyle(.red)
        .frame(width: 250, alignment: .leading)
    }
  }

  @ViewBuilder
  private var HeadingView: some View {
    HStack(spacing: 0) {
      Text("XVTR")
        .frame(width: 80, alignment: .leading)
      
      Text("Name")
        .frame(width: 50, alignment: .leading)
      
      Group {
        Text("If Frequency")
        Text("Rf Frequency")
        Text("Max Power")
        Text("Rx Gain")
        Text("Rx Only")
      }
      .frame(width: 160, alignment: .trailing)
    }
    .foregroundStyle(.yellow)
  }
  
  @ViewBuilder
  private var DetailView: some View {
    ForEach(viewModel.api.xvtrs.sorted { $0.rfFrequency < $1.rfFrequency }, id: \.id) { xvtr in
      HStack(spacing: 0) {
        Color.clear
          .frame(width: 80, alignment: .leading)
        //              .gridCellUnsizedAxes([.horizontal, .vertical])
        
        Text(xvtr.name)
          .frame(width: 80, alignment: .leading)
        
        Group {
          Text(xvtr.ifFrequency, format: .number).monospacedDigit()
          Text(xvtr.rfFrequency, format: .number).monospacedDigit()
          Text(xvtr.maxPower, format: .number).monospacedDigit()
          Text(xvtr.rxGain, format: .number).monospacedDigit()
          Text(xvtr.rxOnly ? "Y" : "N")
            .foregroundStyle(xvtr.rxOnly ? .red : .green)
        }
        .frame(width: 160, alignment: .trailing)
      }
      .accessibilityElement(children: .ignore)
      .accessibilityLabel("Name \(xvtr.name), IF \(xvtr.ifFrequency), RF \(xvtr.rfFrequency), Max Power \(xvtr.maxPower), Rx Gain \(xvtr.rxGain), Rx Only \(xvtr.rxOnly ? "yes" : "no")")
    }
  }
}

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  XvtrSubView(labelWidth: 80)
    .environment(ViewModel(SettingsModel()))
  
    .frame(minWidth: 1000)
}

