//
//  MemorySubView.swift
//  Api6000/SubViews
//
//  Created by Douglas Adams on 1/23/22.
//

import SwiftUI

import ApiPackage

// MARK: - View

struct MemorySubView: View {
  let labelWidth: CGFloat
  
  @Environment(ViewModel.self) var viewModel
  
  var body: some View {
    
    let memories = viewModel.api.memories
    
    if memories.isEmpty {
      HStack(spacing: 0) {
        Color.clear
          .frame(width: labelWidth)
        
        Text("----- NONE -----")
          .foregroundStyle(.red)
          .frame(width: 250, alignment: .leading)
      }
      
    } else {
      VStack(alignment: .trailing, spacing: 0) {
        HeadingView(labelWidth: labelWidth)
        DetailView(labelWidth: labelWidth, memories: memories)
      }
    }
  }
}

private struct HeadingView: View {
  let labelWidth: CGFloat
  
  var body: some View {
    HStack(spacing: 0) {
      
      Group {
        Text("MEMORIES")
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
}

private struct DetailView: View {
  let labelWidth: CGFloat
  let memories: [Memory]
  
  var body: some View {
    ForEach(memories.sorted(by: { $0.id < $1.id })) { memory in
      HStack(spacing: 0) {
        Group {
          Color.clear
          Text("\(memory.id)")
        }
        .frame(width: 80, alignment: .leading)
        .monospacedDigit()
        
        Group {
          Text(memory.name)
            .truncationMode(.tail)
            .lineLimit(1)   // This is critical
            .clipped()
            .help(memory.name)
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
    .environment(ViewModel(SettingsModel()))
  
    .frame(width: 1250)
}

