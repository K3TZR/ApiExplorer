//
//  XvtrSubView.swift
//  Api6000/SubViews
//
//  Created by Douglas Adams on 4/12/25.
//

import SwiftUI

import ApiPackage

// ----------------------------------------------------------------------------
// MARK: - View

struct XvtrSubView: View {

  @Environment(ViewModel.self) private var viewModel
  
  var body: some View {
    
    let xvtrs = viewModel.api.xvtrs.sorted { $0.rfFrequency < $1.rfFrequency }
    
    Grid(alignment: .trailing, horizontalSpacing: 0, verticalSpacing: 0) {
      if xvtrs.isEmpty {
        GridRow {
          Text("XVTR")
            .frame(width: 80, alignment: .leading)
            .foregroundStyle(.yellow)

          Text("----- NONE -----")
            .foregroundStyle(.red)
            .frame(width: 250, alignment: .leading)
        }
      } else {
        HeaderView()
        
        ForEach(xvtrs, id: \.id) { xvtr in
          GridRow {
            Color.clear
              .frame(width: 80, alignment: .leading)
//              .gridCellUnsizedAxes([.horizontal, .vertical])
            
            Text(xvtr.name)
              .frame(width: 80, alignment: .leading)

            Group {
              Text(xvtr.ifFrequency, format: .number).monospacedDigit()
              Text(xvtr.rfFrequency, format: .number).monospacedDigit()
              Text(xvtr.maxPower, format: .number).monospacedDigit()
              Text(xvtr.rxGain, format: .number).monospacedDigit()
              Text(xvtr.rxOnly ? "Y" : "N")
                .foregroundStyle(xvtr.rxOnly ? .red : .green)
            }
            .frame(width: 80, alignment: .trailing)
          }
          .accessibilityElement(children: .ignore)
          .accessibilityLabel("Name \(xvtr.name), IF \(xvtr.ifFrequency), RF \(xvtr.rfFrequency), Max Power \(xvtr.maxPower), Rx Gain \(xvtr.rxGain), Rx Only \(xvtr.rxOnly ? "yes" : "no")")
        }
      }
    }
//    .frame(maxWidth: .infinity, alignment: .leading)
    .textSelection(.enabled)
  }
}

private struct HeaderView: View {

  var body: some View {
    
    GridRow {
      Text("XVTR")
        .frame(width: 80, alignment: .leading)

      Text("Name")
        .frame(width: 50, alignment: .leading)

      Group {
        Text("If Frequency")
        Text("Rf Frequency")
        Text("Max Power")
        Text("Rx Gain")
        Text("Rx Only")
      }
      .frame(width: 80, alignment: .trailing)
    }
    .foregroundStyle(.yellow)
  }
}

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  XvtrSubView()
    .environment(ViewModel(SettingsModel()))
  
    .frame(minWidth: 1000)
}

