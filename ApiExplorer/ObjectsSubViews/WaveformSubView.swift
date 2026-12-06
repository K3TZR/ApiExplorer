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

  @Environment(ViewModel.self) private var viewModel
  

  var body: some View {
    
    Grid(alignment: .trailing, horizontalSpacing: 0, verticalSpacing: 0) {
//        HeaderView()

        GridRow {
          Text("Waveforms")
            .frame(width: 80, alignment: .leading)
            .foregroundStyle(.yellow)

          Text("----- NONE -----")
            .foregroundStyle(.red)
            .frame(width: 250, alignment: .leading)
         }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

private struct HeaderView: View {

  var body: some View {
    
    GridRow {
      Text("Waveforms")
        .frame(width: 80, alignment: .leading)

      Text("Name")
        .frame(width: 80, alignment: .leading)
    }
  }
}

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  WaveformSubView()
    .environment(ViewModel(SettingsModel()))
  
    .frame(minWidth: 1000)
}

