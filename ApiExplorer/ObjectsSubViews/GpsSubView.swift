//
//  GpsSubView.swift
//  ApiExplorer/ObjectsSubViews
//
//  Created by Douglas Adams on 1/23/22.
//

import SwiftUI

import ApiPackage

// MARK: - View

struct GpsSubView: View {
  let labelWidth: CGFloat
  let radio: Radio

  @Environment(ViewModel.self) private var viewModel
  
  var body: some View {
    if radio.gpsPresent {
      HeadingView
      DetailView
    } else {
      NoGpsView
    }
  }
  
  @ViewBuilder
  private var NoGpsView: some View {
    HStack(spacing: 0) {
      Text("GPS")
        .frame(width: labelWidth, alignment: .leading)
        .accessibilityLabel("Amplifier column")
        .foregroundStyle(.yellow)
      
      Text("----- NOT INSTALLED -----")
        .foregroundStyle(.red)
        .accessibilityLabel("Not installed")
    }
  }

  @ViewBuilder
  private var HeadingView: some View {
    HStack(spacing: 0) {
      Text("GPS")
        .objectProperties(viewModel.api.gps)
        .frame(width: labelWidth, alignment: .leading)
      
      Group {
        Text("Altitude")
        Text("Freq Error")
        Text("Grid")
        Text("Latitude")
        Text("Longitude")
        Text("Speed")
        Text("Time")
        Text("Track")
        Text("Tracked")
        Text("Visible")
      }
      .frame(width: 100, alignment: .leading)
    }
    .foregroundStyle(.yellow)
  }
  
  @ViewBuilder
  private var DetailView: some View {
    HStack(spacing: 0) {
      Color.clear
        .frame(width: labelWidth)
      
      Group {
        Text(viewModel.api.gps.altitude)
        Text(viewModel.api.gps.frequencyError.formatted(.percent.precision(.fractionLength(4))))
        Text(viewModel.api.gps.grid)
        Text(viewModel.api.gps.latitude)
        Text(viewModel.api.gps.longitude)
        Text(viewModel.api.gps.speed)
        Text(viewModel.api.gps.time)
        Text(viewModel.api.gps.track.formatted(.percent.precision(.fractionLength(4))))
      }
      .frame(width: 100, alignment: .trailing)
      .foregroundStyle(.secondary)

      Group {
        Text(viewModel.api.gps.tracked ? "Y" : "N").foregroundStyle(viewModel.api.gps.tracked ? .green : .red)
        Text(viewModel.api.gps.visible ? "Y" : "N").foregroundStyle(viewModel.api.gps.visible ? .green : .red)
      }
      .frame(width: 100, alignment: .trailing)
    }
  }
}

// MARK: - Preview

#Preview {
  GpsSubView(labelWidth: 80, radio: Radio(Packet(.local, []), [], nil))
    .environment(ViewModel(PreferencesStore()))
  
    .frame(maxWidth: .infinity, alignment: .leading)
}
