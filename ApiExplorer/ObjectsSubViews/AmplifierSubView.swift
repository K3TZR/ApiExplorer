//
//  AmplifierSubView.swift
//  ApiExplorer/ObjectsSubViews
//
//  Created by Douglas Adams on 1/24/22.
//

import SwiftUI

import ApiPackage

// MARK: - View

struct AmplifierSubView: View {
  let labelWidth: CGFloat
  
  @Environment(ViewModel.self) private var viewModel
  
  var body: some View {
    
    if viewModel.api.amplifiers.isEmpty {
      NoAmplifierView
    } else {
      VStack(alignment: .trailing, spacing: 0) {
        HeadingView
        DetailView
      }
    }
  }
  
  @ViewBuilder
  private var NoAmplifierView: some View {
    HStack(spacing: 0) {
      Text("AMP")
        .frame(width: labelWidth, alignment: .leading)
        .accessibilityLabel("Amplifier column")
        .foregroundStyle(.yellow)
      
      Text("----- NONE -----")
        .foregroundStyle(.red)
        .accessibilityLabel("None")
    }
  }
  
  @ViewBuilder
  private var HeadingView: some View {
    HStack(spacing: 0) {
      Text("AMPLIFIER")
        .objectProperties(viewModel.api.amplifiers)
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
  }
  
  @ViewBuilder
  private var DetailView: some View {
    ForEach(viewModel.api.amplifiers) { amplifier in
      HStack(spacing: 0) {
        Color.clear
          .frame(width: labelWidth)
        Text(amplifier.id.hex)
          .objectProperties(amplifier)
          .monospaced()
          .accessibilityLabel("ID: \(amplifier.id.hex)")
        Text(amplifier.model)
          .objectProperties(amplifier)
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
}

// MARK: - Preview

#Preview {
  AmplifierSubView(labelWidth: 80)
    .environment(ViewModel(PreferencesStore()))
    .frame(width: 1250)
}

