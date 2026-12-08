//
//  AtuSubView.swift
//  SDRApi/ObjectsSubViews
//
//  Created by Douglas Adams on 1/23/22.
//

import SwiftUI

import ApiPackage

// ----------------------------------------------------------------------------
// MARK: - View

struct AtuSubView: View {
  let labelWidth: CGFloat
  let radio: Radio?
  
  @Environment(ViewModel.self) private var viewModel
  
  // Consistent label width for alignment across states
  private let valueWidth: CGFloat = 160
  private let statusWidth: CGFloat = 240
  
  var body: some View {
    Group {
      if radio?.atuPresent != nil {
        detailView
      } else {
        atuNotInstalled
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
  
  // MARK: - Sections
  
  private var detailView: some View {
    let atu = viewModel.api.atu
    
    return HStack(spacing: 0) {
      Text("ATU")
        .frame(width: labelWidth, alignment: .leading)
        .foregroundStyle(.yellow)
      
      Group {
        ToggleView(label: "ATU Enabled", isOn: atu.enabled)
        ToggleView(label: "Memories Enabled", isOn: atu.memoriesEnabled)
        ToggleView(label: "Using Memories", isOn: atu.usingMemory)
      }
      .frame(width: valueWidth, alignment: .leading)
      
      LabeledView(label: "Tune Status", value: atu.status.rawValue, valueColor: .secondary)
        .frame(width: statusWidth, alignment: .leading)
    }
  }
  
  private var atuNotInstalled: some View {
    HStack(spacing:0) {
      Text("ATU")
        .frame(width: labelWidth, alignment: .leading)
        .foregroundStyle(.yellow)
      
      Text("----- NOT INSTALLED -----")
        .foregroundStyle(.red)
    }
  }
}
  
// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  AtuSubView(labelWidth: 80, radio: nil)
    .environment(ViewModel(SettingsModel()))
    .frame(width: 1000)
}
