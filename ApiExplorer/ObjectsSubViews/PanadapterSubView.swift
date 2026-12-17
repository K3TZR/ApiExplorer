//
//  PanadapterSubView.swift
//  ApiExplorer/ObjectsSubViews
//
//  Created by Douglas Adams on 1/24/22.
//

import SwiftUI

import ApiPackage

// MARK: - View

struct PanadapterSubView: View {
  let handle: UInt32
  let filters: Set<StationObjectFilter>
  
  @Environment(ViewModel.self) var viewModel
  
  var body: some View {
    
    let panadapters = viewModel.api.panadapters
    
    if panadapters.isEmpty {
      NoPanadapterView
    } else {
      DetailView
    }
  }
  
  @ViewBuilder
  private var NoPanadapterView: some View {
    HStack(spacing: 20) {
      Text("PANADAPTER").frame(width: 110, alignment: .leading)
        .foregroundStyle(.yellow)
      Text("----- NONE PRESENT -----").foregroundStyle(.red)
    }
  }
  
  @ViewBuilder
  private var DetailView: some View {
    let panadapters = viewModel.api.panadapters
    
    VStack(alignment: .leading) {
      ForEach(panadapters, id: \.id) { panadapter in
        
        if panadapter.clientHandle == handle {
          
          VStack(alignment: .leading) {
            
            // Panadapter
            if filters.contains(.panadapters) {
              PanadapterDetailView(panadapter: panadapter)
            }
            
            // corresponding Waterfall
            ForEach(viewModel.api.waterfalls.filter { $0.panadapterId == panadapter.id} ) { waterfall in
              if filters.contains(.waterfalls) {
                WaterfallDetailView(waterfall: waterfall)
              }
            }
            
            // corresponding Slice(s)
            ForEach(viewModel.api.slices.filter { $0.panadapterId == panadapter.id}) { slice in
              if filters.contains(.slices) {
                SliceDetailView(slice: slice)
              }
              
              // corresponding Slice Meters
              if filters.contains(.meters) {
                // slice meter(s)
                SliceMeterSubView(sliceId: slice.id, sliceClientHandle: slice.clientHandle, handle: handle) }
            }
          }
          .padding(.bottom, 20)
          .frame(maxWidth: .infinity, alignment: .leading) // Ensure left alignment
          .textSelection(.enabled)
        }
      }
    }
  }
}

private struct PanadapterDetailView: View {
  let panadapter: Panadapter
  
  var body: some View {
    
    HStack(spacing: 0) {
      Text("PANADAPTER")
        .objectProperties(panadapter)
        .frame(width: 110, alignment: .leading)
        .foregroundStyle(.yellow)
      Group {
        LabeledView(label: "ID", value: panadapter.id.hex)
        LabeledView(label: "Bandwidth", value: IntegerFormat(panadapter.bandwidth))
        LabeledView(label: "Center", value: IntegerFormat(panadapter.center))
      }
      .frame(width: 150, alignment: .leading)
      .foregroundColor(.secondary)
    }
    .frame(maxWidth: .infinity, alignment: .leading) // Ensure left alignment
  }
}

private struct WaterfallDetailView: View {
  var waterfall: Waterfall
  
  var body: some View {
    
    HStack(spacing: 0) {
      Text("WATERFALL ")
        .objectProperties(waterfall)
        .frame(width: 110, alignment: .trailing)
        .foregroundStyle(.yellow)
      
      Group {
        LabeledView(label: "ID", value: waterfall.id.hex)
        ToggleView(label: "Auto Black", isOn: waterfall.autoBlackEnabled)
        LabeledView(label: "Color Gain", value: IntegerFormat(waterfall.colorGain))
        LabeledView(label: "Black Level", value: IntegerFormat(waterfall.blackLevel))
        LabeledView(label: "Duration", value: IntegerFormat(waterfall.lineDuration))
      }
      .frame(width: 120, alignment: .leading)
      .foregroundColor(.secondary)
    }
    .frame(maxWidth: .infinity, alignment: .leading) // Ensure left alignment
  }
}

private struct SliceDetailView: View {
  var slice: Slice
  
  var body: some View {
    
    HStack(spacing: 0) {
      Text("SLICE ")
        .objectProperties(slice)
        .frame(width: 110, alignment: .trailing)
        .foregroundStyle(.yellow)
      
      Group {
        LabeledView(label: "ID", value: slice.id.hex)
        LabeledView(label: "Freq", value: IntegerFormat(slice.frequency))
      }
      .frame(width: 120, alignment: .leading)
      .foregroundColor(.secondary)
      
      Group {
        LabeledView(label: "Mode", value: slice.mode)
      }
      .frame(width: 80, alignment: .leading)
      .foregroundColor(.secondary)
      
      Group {
        LabeledView(label: "Rx Ant", value: slice.rxAnt)
        LabeledView(label: "Tx Ant", value: slice.txAnt)
        LabeledView(label: "DAX_channel", value: IntegerFormat(slice.daxChannel))
        LabeledView(label: "DAX_clients", value: IntegerFormat(slice.daxClients))
      }
      .frame(width: 110, alignment: .leading)
      .foregroundColor(.secondary)
      
      Group {
        LabeledView(label: "Low", value: IntegerFormat(slice.filterLow))
        LabeledView(label: "High", value: IntegerFormat(slice.filterHigh))
        ToggleView(label: "Active", isOn: slice.active)
        ToggleView(label: "Locked", isOn: slice.locked)
      }
      .frame(width: 80, alignment: .leading)
      .foregroundColor(.secondary)
    }
    .frame(maxWidth: .infinity, alignment: .leading) // Ensure left alignment
  }
}

private func IntegerFormat(_ value: Int) -> String {
  value.formatted(.number.grouping(.automatic).locale(Locale(identifier: "en_US")))
}

// MARK: - Preview

#Preview {
  PanadapterSubView(handle: 1, filters: [])
    .environment(ViewModel(PreferencesStore()))
  
    .frame(minWidth: 1000)
}

