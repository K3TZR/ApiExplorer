//
//  NetworkSubView.swift
//  ApiExplorer/ObjectsSubViews
//
//  Created by Douglas Adams on 10/3/22.
//

import SwiftUI

import ApiPackage
//import VitaFeature

// MARK: - View

public struct StreamSubView: View {
  let labelWidth: CGFloat
  
  @Environment(ViewModel.self) private var viewModel
  
  public var body: some View {
    
    VStack(alignment: .leading) {
      VStack(alignment: .leading, spacing: 0) {
        if let streamModel = viewModel.api.streamModel {
          DetailView(streamModel: streamModel, labelWidth: labelWidth)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }
  }
  
}

private struct DetailView: View {
  let streamModel: StreamModel
  let labelWidth: CGFloat
  
  @State private var throttledStats: [StreamStatus] = []

  private var displayedStats: [StreamStatus] {
    let primaryTypes: [VitaType] = [.panadapter, .waterfall, .meter]
    let primaryStats = primaryTypes.compactMap { type in
      throttledStats.first { $0.type == type }
    }
    return primaryStats + throttledStats.filter { !primaryTypes.contains($0.type) }
  }
  
  private func streamTypeLabel(_ type: VitaType) -> Text {
    switch type {
    case .panadapter: Text("Panadapter")
    case .waterfall: Text("Waterfall")
    case .meter: Text("Meters")
    default: Text(type.rawValue)
    }
  }

  func errorPerCent(_ packets: Int, _ errors: Int) -> Float {
    if packets == 0 { return 0 }
    return Float(errors) / Float(packets)
  }
  
  @ViewBuilder
  private var HeadingView: some View {
    HStack(spacing: 0) {
      Text("STREAM")
        .objectProperties(displayedStats)
        .frame(width: labelWidth, alignment: .leading)

      Text("Type")
        .frame(width: 140, alignment: .leading)

      Group {
        Text("Packets")
        Text("Errors")
        Text("Error %")
      }
      .frame(width: 120, alignment: .trailing)
    }
    .foregroundStyle(.yellow)
  }

  var body: some View {
    HeadingView
    ForEach(displayedStats, id: \.type) { status in
      HStack(spacing: 0) {
        Color.clear
          .frame(width: labelWidth, alignment: .leading)
        
        streamTypeLabel(status.type)
          .objectProperties(status)
          .frame(width: 140, alignment: .leading)

        Group {
          Text(status.packets.formatted(.number))
          Text(status.errors.formatted(.number))
          Text(errorPerCent(status.packets, status.errors).formatted(.percent.precision(.fractionLength(4))))
        }
        .frame(width: 120, alignment: .trailing)
      }
    }
    
    .onReceive(streamModel.$stats.throttle(for: 1, scheduler: RunLoop.main, latest: true) ) {
      self.throttledStats = $0
    }
  }
}

// MARK: - Preview

#Preview {
  StreamSubView(labelWidth: 80)
    .environment(ViewModel(PreferencesStore()))
  
    .frame(minWidth: 1000)
}
