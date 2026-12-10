//
//  TesterSubView.swift
//  ApiExplorer/ObjectsSubViews
//
//  Created by Douglas Adams on 1/25/22.
//

import SwiftUI

// MARK: - View

struct TesterSubView: View {
  let labelWidth: CGFloat
  
  @Environment(ViewModel.self) private var viewModel
  
  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      HeadingView
      DetailView
    }
  }
  
  @ViewBuilder
  private var HeadingView : some View {
    HStack(spacing: 0) {
      Text("Explorer")
        .foregroundStyle(.blue)
        .frame(width: labelWidth, alignment: .leading)
        .font(.title)
      Text("Field")
        .foregroundStyle(.secondary)
      Text("Value")
        .foregroundStyle(.secondary)
    }
  }
  
  @ViewBuilder
  private var DetailView : some View {
    HStack (spacing: 0){
      Text("")
        .frame(width: 100, alignment: .leading)
      
      Text("Bound to Station")
      Text(viewModel.api.activeSelection?.station ?? "Unknown")
        .foregroundStyle(.secondary)
      
      Text("Handle")
      Text(viewModel.api.connectionHandle?.hex ?? "???")
        .foregroundStyle(.secondary)
        .monospacedDigit()
      
      Text("Client Id")
      Text(viewModel.api.boundClientId ?? "???")
        .foregroundStyle(.secondary)
    }
  }
}

// MARK: - Preview

#Preview {
  TesterSubView(labelWidth: 80)
    .environment(ViewModel(PreferencesStore()))
  
    .frame(minWidth: 1000)
}
