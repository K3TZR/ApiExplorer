//
//  AmplifierSubView.swift
//  SDRApi/ObjectsSubViews
//
//  Created by Douglas Adams on 1/24/22.
//

import SwiftUI

import ApiPackage

// ----------------------------------------------------------------------------
// MARK: - View

struct AmplifierSubView: View {
  let labelWidth: CGFloat
  
  @Environment(ViewModel.self) private var viewModel
  
  var body: some View {
    
    let amplifiers = viewModel.api.amplifiers
    
    if amplifiers.isEmpty {
      HStack(spacing: 0) {
        Text("AMP")
          .frame(width: labelWidth, alignment: .leading)
          .accessibilityLabel("Amplifier column")
          .foregroundStyle(.yellow)
                
        Text("----- NONE -----")
          .foregroundStyle(.red)
          .accessibilityLabel("None")
      }
    
    } else {
      VStack(alignment: .trailing, spacing: 0) {
        HeadingView(labelWidth: labelWidth)
        DetailView(labelWidth: labelWidth, amplifiers: amplifiers)
      }
    }
  }
}

private struct DetailView: View {
  let labelWidth: CGFloat
  let amplifiers: [Amplifier]
  
  var body: some View {
    ForEach(amplifiers) { amplifier in
      HStack(spacing: 0) {
        Color.clear
          .frame(width: labelWidth)
        Text(amplifier.id.hex)
          .monospaced()
          .accessibilityLabel("ID: \(amplifier.id.hex)")
        Text(amplifier.model)
          .accessibilityLabel("Model: \(amplifier.model)")
        Text(amplifier.ip)
          .accessibilityLabel("Address: \(amplifier.ip)")
        Text(amplifier.port, format: .number)
          .monospacedDigit()
          .accessibilityLabel("Port: \(amplifier.port)")
        Text(amplifier.state)
          .accessibilityLabel("State: \(amplifier.state)")
      }
      .foregroundStyle(.secondary)
      .textSelection(.enabled)
    }
  }
}

private struct HeadingView: View {
  let labelWidth: CGFloat
  
  var body: some View {
    
    GridRow {
      Text("AMPLIFIER")
        .frame(width: labelWidth, alignment: .leading)
        .accessibilityLabel("Amplifier column")
      Text("ID")
        .accessibilityLabel("ID column")
      Text("Model")
        .accessibilityLabel("Model column")
      Text("Address")
        .accessibilityLabel("Address column")
      Text("Port")
        .accessibilityLabel("Port column")
      Text("State")
        .accessibilityLabel("State column")
    }
    .gridCellAnchor(.leading)
  }
}

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  AmplifierSubView(labelWidth: 80)
    .environment(ViewModel(SettingsModel()))
    .frame(width: 1250)
}

