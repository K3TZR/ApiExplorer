//
//  TnfSubView.swift
//  ApiExplorer/ObjectsSubViews
//
//  Created by Douglas Adams on 1/23/22.
//

import SwiftUI

import ApiPackage

// MARK: - View

struct TnfSubView: View {
  let labelWidth: CGFloat
  
  @Environment(ViewModel.self) private var viewModel
  
  var body: some View {
    
    let tnfs = viewModel.api.tnfs.sorted { $0.frequency < $1.frequency }
    
    if tnfs.isEmpty {
      NoTnfView
    } else {
      VStack(alignment: .leading, spacing: 0) {
        HeadingView
        DetailView
      }
    }
  }

  @ViewBuilder
  private var NoTnfView: some View {
    HStack(spacing: 0) {
      Text("TNFs")
        .frame(width: labelWidth, alignment: .leading)
        .foregroundStyle(.yellow)
      
      Text("----- NONE -----")
        .foregroundStyle(.red)
        .frame(width: 250, alignment: .leading)
    }
  }
  
  @ViewBuilder
  private var HeadingView: some View {
    HStack(spacing: 0) {
      Group {
        Text("TNFs")
          .objectProperties(viewModel.api.tnfs)
        Text("ID")
      }
      .frame(width: labelWidth, alignment: .leading)
      
      Group {
        Text("Frequency")
        Text("Width")
        Text("Depth")
        Text("Permanent")
      }
      .frame(width: 100, alignment: .trailing)
    }
    .foregroundStyle(.yellow)
  }

  @ViewBuilder
  private var DetailView: some View {
    ForEach(viewModel.api.tnfs) { tnf in
      HStack(spacing: 0) {
        Group {
          Color.clear
          Text(tnf.id.formatted(.number))
            .objectProperties(tnf)
        }
        .frame(width: labelWidth, alignment: .trailing)
        
        Group {
          Text(tnf.frequency, format: .number)
          Text(tnf.width, format: .number)
          Text(tnf.depth.rawValue)
          Text(tnf.permanent ? "Y" : "N")
            .foregroundStyle(tnf.permanent ? .green : .red)
        }
        .frame(width: 100, alignment: .trailing)
        .monospaced()
        
      }
      .accessibilityElement(children: .ignore)
      .accessibilityLabel("ID \(tnf.id), Frequency \(tnf.frequency), Width \(tnf.width), Depth \(tnf.depth.rawValue), Permanent \(tnf.permanent ? "yes" : "no")")
    }
  }
}

// MARK: - Preview

#Preview {
  TnfSubView(labelWidth: 80)
    .environment(ViewModel(PreferencesStore()))
  
    .frame(minWidth: 1000)
}

