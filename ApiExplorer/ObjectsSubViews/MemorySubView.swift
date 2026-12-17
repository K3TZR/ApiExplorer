//
//  MemorySubView.swift
//  ApiExplorer/ObjectsSubViews
//
//  Created by Douglas Adams on 1/23/22.
//

import SwiftUI

import ApiPackage

// MARK: - View

struct MemorySubView: View {
  let labelWidth: CGFloat

  @Environment(ViewModel.self) private var viewModel

  var body: some View {
    
    if viewModel.api.memories.isEmpty {
      NoMemoryView
    } else {
      VStack(alignment: .trailing, spacing: 0) {
        HeadingView
        DetailView
      }
    }
  }
  
  @ViewBuilder
  private var NoMemoryView: some View {
    HStack(spacing: 0) {
      Color.clear
        .frame(width: labelWidth)
      
      Text("----- NONE -----")
        .foregroundStyle(.red)
        .frame(alignment: .leading)
    }
  }
  
  @ViewBuilder
  private var HeadingView: some View {
    HStack(spacing: 0) {
      Group {
        Text("MEMORIES")
          .objectProperties(viewModel.api.memories)
        Text("ID")
      }
      .frame(width: labelWidth, alignment: .leading)
      
      Text("Name")
        .frame(width: 160, alignment: .leading)
      
      Group {
        Text("Group")
        Text("Owner")
      }
      .frame(width: 80, alignment: .leading)
      
      Group {
        Text("Freq")
        Text("Mode")
        Text("Step")
        Text("Power")
        Text("Low")
        Text("High")
      }
      .frame(width: 100, alignment: .trailing)
      
      
      //          Text("Sqlch")
      //          Text("Level")
      //          Text("Mode")
      //          Text("Offset")
      //          Text("Tone")
      //          Text("Freq")
      //          Text("Mark")
      //          Text("Shift")
      //          Text("DIGU")
      //          Text("DIGL")
      //        }
    }
    .foregroundStyle(.yellow)
  }
  
  @ViewBuilder
  private var DetailView: some View {
    ForEach(viewModel.api.memories.sorted(by: { $0.id < $1.id })) { memory in
      HStack(spacing: 0) {
        Group {
          Color.clear
          Text("\(memory.id)")
            .objectProperties(memory)
        }
        .frame(width: 80, alignment: .leading)
        .monospacedDigit()
        
        Group {
          Text(memory.name)
            .objectProperties(memory)
            .truncationMode(.tail)
            .lineLimit(1)   // This is critical
            .clipped()
        }
        .frame(width: 160, alignment: .leading)
        
        Group {
          Text(memory.group.isEmpty ? "none" : memory.group)
            .truncationMode(.tail)
            .lineLimit(1)   // This is critical
            .clipped()
            .help(memory.group.isEmpty ? "none" : memory.group)
          
          Text(memory.owner)
        }
        .frame(width: 80, alignment: .leading)
        
        Group {
          
          Text("\(memory.frequency)")
          Text(memory.mode)
          Text("\(memory.step)")
          Text("\(memory.rfPower)")
          Text("\(memory.filterLow)")
          Text("\(memory.filterHigh)")
          //              Text(memory.squelchEnabled ? "Y" : "N")
          //                .foregroundStyle(memory.squelchEnabled ? .green : .primary)
          //              Text("\(memory.squelchLevel)")
          //              Text(memory.offsetDirection)
          //              Text("\(memory.offset)")
          //              Text(memory.toneMode)
          //              Text("\(String(format: "%3.0f", memory.toneValue))")
          //              Text("\(memory.rttyMark)")
          //              Text("\(memory.rttyShift)")
          //              Text("\(memory.digitalLowerOffset)")
          //              Text("\(memory.digitalUpperOffset)")
        }
        .frame(width: 100, alignment: .trailing)
        .monospaced()
      }
      .textSelection(.enabled)
    }
  }
}

// MARK: - Preview

#Preview {
  MemorySubView(labelWidth: 80)
    .environment(ViewModel(PreferencesStore()))
  
    .frame(width: 1250)
}

