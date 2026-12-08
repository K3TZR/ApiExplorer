//
//  TnfSubView.swift
//  Api6000/SubViews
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
        HStack(spacing: 0) {
          Text("TNFs")
            .frame(width: labelWidth, alignment: .leading)
            .foregroundStyle(.yellow)

          Text("----- NONE -----")
            .foregroundStyle(.red)
            .frame(width: 250, alignment: .leading)
        }
        
      } else {
        VStack(alignment: .leading, spacing: 0) {
          HeaderView(labelWidth: labelWidth)
          DetailView(labelWidth: labelWidth, tnfs: tnfs)
        }
      }
  }
}

private struct HeaderView: View {
  let labelWidth: CGFloat
  var body: some View {
    
    HStack(spacing: 0) {
      Group {
        Text("TNFs")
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
}

private struct DetailView: View {
  let labelWidth: CGFloat
  let tnfs: [Tnf]
  
  var body: some View {
    
    ForEach(tnfs) { tnf in
      HStack(spacing: 0) {
        Group {
          Color.clear
          Text(tnf.id.formatted(.number))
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
    .textSelection(.enabled)
  }
}

// MARK: - Preview

#Preview {
  TnfSubView(labelWidth: 80)
    .environment(ViewModel(SettingsModel()))
  
    .frame(minWidth: 1000)
}

