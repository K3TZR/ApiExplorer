//
//  MeterSubView.swift
//  ApiExplorer/ObjectsSubViews
//
//  Created by Douglas Adams on 1/24/22.
//

import SwiftUI

import ApiPackage

// MARK: - View

struct SliceMeterSubView: View {
  let sliceId: UInt32?
  let sliceClientHandle: UInt32?
  let handle: UInt32
  
  @Environment(ViewModel.self) private var viewModel
  
  var body: some View {
    
    VStack(alignment: .leading, spacing: 0) {
      HeadingView
      DetailView
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .textSelection(.enabled)
  }
  
  @ViewBuilder
  private var HeadingView: some View {
    HStack(spacing: 0) {
      Text("METERS ")
        .objectProperties(viewModel.api.meters.filter { showMeter(sliceId, handle, $0.source, $0.group) })
        .frame(width: 110, alignment: .trailing)
      
      Text("ID")
        .frame(width: 40, alignment: .leading)
      
      Text("Group")
        .frame(width: 100, alignment: .trailing)
      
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
      MeterRow(meter: meter, sliceId: sliceId, handle: handle)
    }
  }
}

private struct MeterRow: View {
  let meter: Meter
  let sliceId: UInt32?
  let handle: UInt32
  
  @State private var throttledValue: CGFloat = 0.0
  
  var body: some View {
    if showMeter(sliceId, handle, meter.source, meter.group) {
      HStack(spacing: 0) {
        
        Color.clear
          .frame(width: 110, alignment: .leading)
        
        Text("\(meter.id)")
          .objectProperties(meter)
          .accessibilityLabel("ID: \(meter.id)")
          .frame(width: 40, alignment: .trailing)
        
        Text(meter.group)
          .accessibilityLabel("Group: \(meter.group)")
          .frame(width: 100, alignment: .trailing)
          .monospacedDigit()
        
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
}
  
private func showMeter(_ sliceId: UInt32?, _ handle: UInt32, _ source: String, _ group: String) -> Bool {
  if sliceId == nil { return false }
  //    if sliceClientHandle != handle { return false }
  if source != "slc" { return false }
  if UInt32(group) != sliceId { return false }
  return true
}


// MARK: - Preview

//#Preview {
//  SliceMeterSubView()
//    .environment(ViewModel(PreferencesStore()))
//
//    .frame(width: 1000)
//}
  
