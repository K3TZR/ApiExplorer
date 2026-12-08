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
      Grid(alignment: .trailing, horizontalSpacing: 0, verticalSpacing: 0) {
        HeadingView(labelWidth: labelWidth)
        ForEach(amplifiers) { amplifier in
          AmplifierRowView(amplifier: amplifier)
        }
      }
      .textSelection(.enabled)
    }
  }
}

private struct AmplifierRowView: View {
  let amplifier: Amplifier
  
  var body: some View {
    GridRow {
      Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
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

