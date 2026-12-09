//
//  WaveformSubView.swift
//  ApiExplorer
//
//  Created by Douglas Adams on 5/7/25.
//

import SwiftUI

import ApiPackage

// ----------------------------------------------------------------------------
// MARK: - View

struct WaveformSubView: View {
  let labelWidth: CGFloat
  
  @Environment(ViewModel.self) private var viewModel
  
  var body: some View {
    
    if viewModel.api.waveform.list.isEmpty {
      HStack(spacing: 0) {
        Text("Waveforms")
          .frame(width: 80, alignment: .leading)
          .foregroundStyle(.yellow)
        
        Text("----- NONE -----")
          .foregroundStyle(.red)
          .frame(width: 250, alignment: .leading)
      }
    } else {
      VStack(alignment: .leading, spacing: 0){
        HeadingView
        DetailView
      }
    }
  }
  
  @ViewBuilder
  private var HeadingView: some View {
    HStack(spacing: 0) {
      Text("Waveforms")
        .frame(width: 80, alignment: .leading)
      
      Text("List")
        .frame(width: 80, alignment: .leading)
    }
  }
  
  @ViewBuilder
  private var DetailView: some View {
    HStack(spacing: 0) {
      Color.clear
        .frame(width: labelWidth)
      
      Text(viewModel.api.waveform.list)
        .frame(width: 240, alignment: .leading)
    }
  }
}

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  WaveformSubView(labelWidth: 80)
    .environment(ViewModel(SettingsModel()))
  
    .frame(minWidth: 1000)
}

