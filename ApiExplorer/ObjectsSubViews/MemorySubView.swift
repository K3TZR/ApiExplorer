//
//  MemorySubView.swift
//  Api6000/SubViews
//
//  Created by Douglas Adams on 1/23/22.
//

import SwiftUI

import ApiPackage

// ----------------------------------------------------------------------------
// MARK: - View

struct MemorySubView: View {

  @Environment(ViewModel.self) var viewModel
  
  var body: some View {
    
    let memories = viewModel.api.memories
    
    HeadingView()
    
    Grid(alignment: .trailing, horizontalSpacing: 0, verticalSpacing: 0) {
      if memories.isEmpty {
        GridRow {
          Color.clear.frame(width: 80)
          Text("----- NONE -----")
            .foregroundStyle(.red)
            .frame(width: 250, alignment: .leading)
        }
        
      } else {
        ForEach(memories.sorted(by: { $0.id < $1.id })) { memory in
          GridRow {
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
        }
      }
    }
//    .frame(maxWidth: .infinity, alignment: .leading)
    .textSelection(.enabled)
  }
}

private struct HeadingView: View {
  var body: some View {
    Grid(alignment: .trailing, horizontalSpacing: 0, verticalSpacing: 0) {
      GridRow {
       
        Group {
          Text("MEMORIES")
          Text("ID")
        }
        .frame(width: 80, alignment: .leading)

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
}

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  MemorySubView()  
    .environment(ViewModel(SettingsModel()))
  
    .frame(width: 1250)
}

