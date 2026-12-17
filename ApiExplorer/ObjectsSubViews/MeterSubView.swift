//
//  MeterSubView.swift
//  ApiExplorer/ObjectsSubViews
//
//  Created by Douglas Adams on 3/6/25.
//


import SwiftUI

import ApiPackage

// MARK: - View

struct MeterSubView: View {
  let labelWidth: CGFloat

  @Environment(ViewModel.self) private var viewModel

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      HeadingView
      DetailView
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
  
  @ViewBuilder
  private var HeadingView: some View {
    HStack(spacing: 0) {
      Text("METERS")
        .objectProperties(viewModel.api.meters)
        .frame(width: labelWidth, alignment: .leading)
        .accessibilityLabel("Meters column")
      
      Text("ID")
        .frame(width: 40, alignment: .leading)
      
      Text("Group")
        .frame(width: 100, alignment: .trailing)
      
      Text("Source")
        .frame(width: 80, alignment: .trailing)
      
      Text("Name")
        .frame(width: 100, alignment: .trailing)
      
      Group {
        Text("Value")
        Text("Units")
        Text("Fps")
      }
      .frame(width: 80, alignment: .trailing)
      
      Text("  Description")
        .frame(alignment: .leading)
    }
    .foregroundStyle(.yellow)
  }
  
  @ViewBuilder
  private var DetailView: some View {
    ForEach(viewModel.api.meters.sorted(by: { $0.id < $1.id })) { meter in
      MeterRow(meter: meter)
    }
  }
}

private struct MeterRow: View {
  let meter: Meter
  @State private var throttledValue: CGFloat = 0.0

  var body: some View {
      HStack(spacing: 0) {
        
        Color.clear
          .frame(width: 80, alignment: .leading)
        
        Text("\(meter.id)")
          .objectProperties(meter)
          .accessibilityLabel("ID: \(meter.id)")
          .frame(width: 40, alignment: .trailing)
        
        Text(meter.group)
          .accessibilityLabel("Group: \(meter.group)")
          .frame(width: 100, alignment: .trailing)
          .monospacedDigit()
        
        Text(meter.source)
          .accessibilityLabel("Source: \(meter.source)")
          .frame(width: 80, alignment: .trailing)
        
        Text(meter.name)
          .objectProperties(meter)
          .accessibilityLabel("Name: \(meter.name)")
          .frame(width: 100, alignment: .trailing)
        
        Group {
          Text(String(format: "%-4.2f", throttledValue))
            .help("        range: \(String(format: "%-4.2f", meter.low)) to \(String(format: "%-4.2f", meter.high))")
            .foregroundStyle(throttledValue > CGFloat(meter.high) ? .red : .green)
            .onReceive(meter.$value.throttle(for: 1, scheduler: RunLoop.main, latest: true)) { throttledValue = CGFloat($0) }
            .monospacedDigit()
            .accessibilityLabel("Value: \(throttledValue)")
          
          Text(meter.units)
            .accessibilityLabel("Units: \(meter.units)")
          Text(String(format: "% 2d", meter.fps))
            .monospacedDigit()
            .accessibilityLabel("Frames per second: \(meter.fps)")
        }
        .frame(width: 80, alignment: .trailing)
        
        Text("  " + meter.desc)
          .lineLimit(1)
          .truncationMode(.middle)
          .frame(alignment: .trailing)
          .foregroundStyle(.secondary)
          .help(meter.desc)
          .accessibilityLabel("Description: \(meter.desc)")
      }
  }
}

// MARK: - Preview

#Preview {
  MeterSubView(labelWidth: 80)
    .environment(ViewModel(PreferencesStore()))
  
    .frame(width: 1000)
}
