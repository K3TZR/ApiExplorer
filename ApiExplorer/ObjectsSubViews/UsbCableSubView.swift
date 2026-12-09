//
//  UsbCableSubView.swift
//  ApiExplorer
//
//  Created by Douglas Adams on 4/12/25.
//

import SwiftUI

import ApiPackage

// ----------------------------------------------------------------------------
// MARK: - View

struct UsbCableSubView: View {
  let labelWidth: CGFloat
  
  @Environment(ViewModel.self) private var viewModel
  
  
  var body: some View {
    
    VStack(alignment: .trailing, spacing: 0) {
      
      HStack(spacing: 0) {
        Text("UsbCables")
          .frame(width: labelWidth, alignment: .leading)
          .foregroundStyle(.yellow)
        
        Text("----- NOT IMPLEMENTED -----").foregroundColor(.red)
      }
      
      //        ForEach(viewModel.api.usbCables, id: \.id) { cable in
      //          GridRow {
      //            Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
      //
      //            Text(tnf.id.formatted(.number))
      //            Text(tnf.frequency, format: .number)
      //            Text(tnf.width, format: .number)
      //            Text(depthName(tnf.depth))
      //            Text(tnf.permanent ? "Y" : "N")
      //              .foregroundColor(tnf.permanent ? .green : .red)
      //          }
      //          .foregroundColor(.secondary)
      //        }
      
      //      } else {
      //        GridRow {
      //          Text("UsbCable")
      //            .frame(width: 80, alignment: .leading)
      //
      //          Text("----- NONE -----").foregroundColor(.red)
      //        }
      //      }
    }
  }
  
  @ViewBuilder
  private var HeadingView: some View {
    HStack(spacing: 0) {
      Text("USB Cables")
        .frame(width: labelWidth, alignment: .leading)
      
      Text("Name")
        .frame(width: 50, alignment: .leading)
      
      Text("Serial")
      Text("Enabled")
      Text("Logging")
      Text("Type")
    }
  }
}

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  UsbCableSubView(labelWidth: 80)
    .environment(ViewModel(SettingsModel()))
  
    .frame(minWidth: 1000)
}
