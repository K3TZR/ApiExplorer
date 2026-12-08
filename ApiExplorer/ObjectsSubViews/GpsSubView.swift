//
//  GpsSubView.swift
//  SDRApi/ObjectsSubViews
//
//  Created by Douglas Adams on 1/23/22.
//

import SwiftUI

import ApiPackage

// ----------------------------------------------------------------------------
// MARK: - View

struct GpsSubView: View {
  let radio: Radio?
  let labelWidth: CGFloat
  
  @Environment(ViewModel.self) var viewModel
  
  // Consistent label width for alignment
  
  var body: some View {
    if radio?.gpsPresent == nil {
      HStack(spacing: 0) {
        Text("GPS")
          .frame(width: labelWidth, alignment: .leading)
          .accessibilityLabel("Amplifier column")
          .foregroundStyle(.yellow)
        
        Text("----- NOT INSTALLED -----")
          .frame(alignment: .leading)
          .foregroundStyle(.red)
          .accessibilityLabel("Not installed")
      }
      
    } else {
      HeadingView(labelWidth: labelWidth)
      DetailView(labelWidth: labelWidth, gps: viewModel.api.gps)
    }
  }
}


private struct HeadingView: View {
  let labelWidth: CGFloat
  
  var body: some View {
    
    HStack(spacing: 0) {
      Text("GPS")
        .frame(width: labelWidth, alignment: .leading)
      
      Group {
        Text("Altitude")
        Text("Frequency Error")
        Text("Grid")
        Text("Latitude")
        Text("Longitude")
        Text("Speed")
        Text("Time")
        Text("Track")
        Text("Tracked")
        Text("Visible")
      }
      .frame(width: 80, alignment: .leading)
    }
    .foregroundStyle(.yellow)
  }
}


private struct DetailView: View {
  let labelWidth: CGFloat
  let gps: Gps

  var body: some View {
    
    HStack(spacing: 0) {
      Color.clear
        .gridCellUnsizedAxes([.horizontal, .vertical])
        .frame(width: labelWidth, alignment: .leading)
      
      Group {
        LabeledView(label: "Altitude", value: gps.altitude, valueColor: .secondary)
        LabeledView(label: "Frequency Error", value: gps.frequencyError.formatted(.percent.precision(.fractionLength(4))), valueColor: .secondary)
        LabeledView(label: "Grid", value: gps.grid, valueColor: .secondary)
        LabeledView(label: "Latitude", value: gps.latitude, valueColor: .secondary)
        LabeledView(label: "Longitude", value: gps.longitude, valueColor: .secondary)
        LabeledView(label: "Speed", value: gps.speed, valueColor: .secondary)
        LabeledView(label: "Time", value: gps.time, valueColor: .secondary)
        LabeledView(label: "Track", value: gps.track.formatted(.percent.precision(.fractionLength(4))), valueColor: .secondary)
        ToggleView(label: "Tracked", isOn: gps.tracked, onText: "Y", offText: "N")
        ToggleView(label: "Visible", isOn: gps.visible, onText: "Y", offText: "N")
      }
      .frame(width: 80, alignment: .trailing)
    }
  }
}

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  GpsSubView(radio: nil, labelWidth: 80)
    .environment(ViewModel(SettingsModel()))
  
    .frame(width: 1000)
}
