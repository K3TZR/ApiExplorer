//
//  MeterSubView.swift
//  ApiExplorer
//
//  Created by Douglas Adams on 3/6/25.
//


import SwiftUI

import ApiPackage

// ----------------------------------------------------------------------------
// MARK: - View

struct MeterSubView: View {
  let labelWidth: CGFloat
  let meters: [Meter]
  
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
    
    @State var throttledValue: CGFloat = 0.0
    
    ForEach(meters.sorted(by: { $0.id < $1.id })) { meter in
      HStack(spacing: 0) {
        
        Color.clear
          .frame(width: 80, alignment: .leading)
        
        Text("\(meter.id)")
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
          .accessibilityLabel("Name: \(meter.name)")
          .frame(width: 100, alignment: .trailing)
        
        Group {
          Text(String(format: "%-4.2f", throttledValue))
            .help("        range: \(String(format: "%-4.2f", meter.low)) to \(String(format: "%-4.2f", meter.high))")
            .foregroundStyle(meter.value > meter.high ? .red : .green)
            .onReceive(meter.$value.throttle(for: 1, scheduler: RunLoop.main, latest: true)) { throttledValue = CGFloat($0) }
            .monospacedDigit()
            .accessibilityLabel("Value: \(meter.value)")
          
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
          .accessibilityLabel("Description: \(meter.desc)")
      }
    }
  }
}

// MARK: - Preview

#Preview {
  MeterSubView(labelWidth: 80, meters: [])
    .environment(ViewModel(SettingsModel()))
  
    .frame(width: 1000)
}
