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

  @Environment(ViewModel.self) private var viewModel
  
  // Consistent label width for alignment
  private let labelWidth: CGFloat = 80

  var body: some View {
    Grid(alignment: .leading, horizontalSpacing: 0, verticalSpacing: 0) {
      HeadingView(labelWidth: labelWidth)
      ForEach(viewModel.api.meters.sorted(by: { $0.id < $1.id })) { meter in
        DetailView(meter: meter, labelWidth: labelWidth)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

private struct HeadingView: View {
  let labelWidth: CGFloat
  
  var body: some View {
    GridRow {
      Text("METERS")
        .frame(width: 80, alignment: .leading)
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
}

private struct DetailView: View {
  @ObservedObject var meter: Meter
  let labelWidth: CGFloat
  
  func valueColor(_ value: Float, _ low: Float, _ high: Float) -> Color {
    if value > high { return .red }
    if value < low { return .yellow }
    return .green
  }
  
  @State var throttledValue: CGFloat = 0.0
  
  var body: some View {
    GridRow {
      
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
          .foregroundStyle(valueColor(meter.value, meter.low, meter.high))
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

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  MeterSubView()
    .environment(ViewModel(SettingsModel()))

    .frame(width: 1000)
}
