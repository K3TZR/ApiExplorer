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
        HeadingView
        DetailView(streamModel: viewModel.api.streamModel!, labelWidth: labelWidth)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }
  }
  
  @ViewBuilder
  private var HeadingView: some View {
    HStack(spacing: 0) {
      Text("STREAM")
        .frame(width: labelWidth, alignment: .leading)
 
      Text("ID")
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
  
  //  @ViewBuilder
  //  private var DetailView: some View {
  //  }
}

private struct DetailView: View {
  @ObservedObject var streamModel: StreamModel
  let labelWidth: CGFloat
  
  @State var throttledStats: [StreamStatus] = [
    StreamStatus(.daxAudio),            // = 0
    StreamStatus(.daxAudioReducedBw),   // = 1
    StreamStatus(.daxIq24),             // = 2
    StreamStatus(.daxIq48),             // = 3
    StreamStatus(.daxIq96),             // = 4
    StreamStatus(.daxIq192),            // = 5
    StreamStatus(.meter),               // = 6
    StreamStatus(.opus),                // = 7
    StreamStatus(.panadapter),          // = 8
    StreamStatus(.waterfall),           // = 9
  ]
  
  func errorPerCent(_ packets: Int, _ errors: Int) -> Float {
    if packets == 0 { return 0 }
    return Float(errors) / Float(packets)
  }
  
  var body: some View {
    ForEach(throttledStats, id: \.type) { status in
      HStack(spacing: 0) {
        Color.clear
          .frame(width: labelWidth, alignment: .leading)
        
          Text(status.type.rawValue)
          .frame(width: 140, alignment: .leading)

        Group {
          Text(status.packets.formatted(.number))
          Text(status.errors.formatted(.number))
          Text(errorPerCent(status.errors, status.packets).formatted(.percent.precision(.fractionLength(4))))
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
