//
//  AtuSubView.swift
//  ApiExplorer/ObjectsSubViews
//
//  Created by Douglas Adams on 1/23/22.
//

import SwiftUI

import ApiPackage

// MARK: - View

struct AtuSubView: View {
  let labelWidth: CGFloat
  let radio: Radio?
    
  @Environment(ViewModel.self) private var viewModel
  
  var body: some View {
    Group {
      if radio?.atuPresent == nil {
        NoAtuView
      } else {
        DetailView
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
  
  @ViewBuilder
  private var NoAtuView: some View {
    HStack(spacing:0) {
      Text("ATU")
        .frame(width: labelWidth, alignment: .leading)
        .foregroundStyle(.yellow)
      
      Text("----- NOT INSTALLED -----")
        .foregroundStyle(.red)
    }
  }

  @ViewBuilder
  private var DetailView: some View {

    HStack(spacing: 0) {
      Text("ATU")
        .objectProperties(viewModel.api.atu)
        .frame(width: labelWidth, alignment: .leading)
        .foregroundStyle(.yellow)
      
      Group {
        ToggleView(label: "ATU Enabled", isOn: viewModel.api.atu.enabled)
        ToggleView(label: "Memories Enabled", isOn: viewModel.api.atu.memoriesEnabled)
        ToggleView(label: "Using Memories", isOn: viewModel.api.atu.usingMemory)
      }
      .frame(width: 160, alignment: .leading)
      
      LabeledView(label: "Tune Status", value: viewModel.api.atu.status.rawValue, valueColor: .secondary)
        .frame(width: 240, alignment: .leading)
    }
  }
}
  
// MARK: - Preview

#Preview {
  AtuSubView(labelWidth: 80, radio: nil)
    .environment(ViewModel(PreferencesStore()))
    .frame(width: 1000)
}
