//
//  TnfSubView.swift
//  Api6000/SubViews
//
//  Created by Douglas Adams on 1/23/22.
//

import SwiftUI

import ApiPackage

// ----------------------------------------------------------------------------
// MARK: - View

struct TnfSubView: View {

  @Environment(ViewModel.self) private var viewModel
  
 var body: some View {
    
    let tnfs = viewModel.api.tnfs.sorted { $0.frequency < $1.frequency }
    
    Grid(alignment: .trailing, horizontalSpacing: 0, verticalSpacing: 0) {
      if tnfs.isEmpty {
        GridRow {
          Text("TNFs")
            .frame(width: 80, alignment: .leading)
            .foregroundStyle(.yellow)

          Text("----- NONE -----")
            .foregroundStyle(.red)
            .frame(width: 250, alignment: .leading)
        }
      } else {
        HeaderView()
        
        ForEach(tnfs, id: \.id) { tnf in
          GridRow {
            Group {
              Color.clear
              //              .gridCellUnsizedAxes([.horizontal, .vertical])
              Text(tnf.id.formatted(.number))
            }
            .frame(width: 80, alignment: .leading)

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
    .textSelection(.enabled)
  }
}

private struct HeaderView: View {

  var body: some View {
    
    GridRow {
      Group {
        Text("TNFs")
        Text("ID")
      }
      .frame(width: 80, alignment: .leading)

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

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  TnfSubView()    
    .environment(ViewModel(SettingsModel()))
  
    .frame(minWidth: 1000)
}

