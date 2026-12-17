//
//  EqualizerSubView.swift
//  ApiExplorer/ObjectsSubViews
//
//  Created by Douglas Adams on 8/8/22.
//

import SwiftUI

import ApiPackage

// MARK: - View

struct EqualizerSubView: View {
  let labelWidth: CGFloat
  
  @Environment(ViewModel.self) private var viewModel

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      HeadingView
      DetailView
    }
  }
  
  @ViewBuilder
  private var HeadingView: some View {
    HStack(spacing: 0) {
      Group {
        Text("EQ")
          .objectProperties(viewModel.api.equalizers)
        Text("ID")
      }
      .frame(width: labelWidth, alignment: .leading)
      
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
      .frame(width: labelWidth, alignment: .trailing)
    }
    .foregroundStyle(.yellow)
  }
  
  @ViewBuilder
  private var DetailView: some View {
    ForEach(viewModel.api.equalizers) { eq in
      HStack(spacing: 0) {
        Group {
          Color.clear
          Text(eq.id)
            .objectProperties(eq)
        }
        .frame(width: labelWidth, alignment: .leading)
        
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
        .frame(width: labelWidth, alignment: .trailing)
        .monospaced()
      }
    }
  }
}

// MARK: - Preview

#Preview {
  EqualizerSubView(labelWidth: 80)
    .environment(ViewModel(PreferencesStore()))
  
    .frame(minWidth: 1000)
}

