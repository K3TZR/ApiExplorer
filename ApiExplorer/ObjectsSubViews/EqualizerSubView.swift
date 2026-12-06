//
//  EqualizerSubView.swift
//  SDRApi/ObjectsSubViews
//
//  Created by Douglas Adams on 8/8/22.
//

import SwiftUI

import ApiPackage

// ----------------------------------------------------------------------------
// MARK: - View

struct EqualizerSubView: View {
  
  @Environment(ViewModel.self) private var viewModel
  
  var body: some View {
    
    let equalizers = viewModel.api.equalizers
    
    Grid(alignment: .leading, horizontalSpacing: 0, verticalSpacing: 0) {
      
      HeadingView()
      
      ForEach(equalizers) { eq in
        GridRow {
          Group {
            Color.clear
            Text(eq.id)
          }
          .frame(width: 80, alignment: .leading)
          
          Group {
            Text("\(eq.eqEnabled ? "ON" : "OFF")")
              .foregroundStyle(eq.eqEnabled ? .green : .red)
            Text(eq.hz63.formatted(.number))
            Text(eq.hz125.formatted(.number))
            Text(eq.hz250.formatted(.number))
            Text(eq.hz500.formatted(.number))
            Text(eq.hz1000.formatted(.number))
            Text(eq.hz2000.formatted(.number))
            Text(eq.hz4000.formatted(.number))
            Text(eq.hz8000.formatted(.number))
          }
          .frame(width: 80, alignment: .trailing)
          .monospaced()
        }
      }
    }
    .textSelection(.enabled)
  }
}

private struct HeadingView: View {
  
  var body: some View {
    
    GridRow {
      Group {
        Text("EQ")
        Text("ID")
      }
      .frame(width: 80, alignment: .leading)
      
      Group {
        Text("Enabled")
        Text("63 Hz")
        Text("125 Hz")
        Text("250 Hz")
        Text("500 Hz")
        Text("1000 Hz")
        Text("2000 Hz")
        Text("4000 Hz")
        Text("8000 Hz")
      }
      .frame(width: 80, alignment: .trailing)
    }
    .foregroundStyle(.yellow)
  }
}

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  EqualizerSubView()
    .environment(ViewModel(SettingsModel()))
  
    .frame(minWidth: 1000)
}

