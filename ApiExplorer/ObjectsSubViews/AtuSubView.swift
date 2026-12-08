//
//  AtuSubView.swift
//  SDRApi/ObjectsSubViews
//
//  Created by Douglas Adams on 1/23/22.
//

import SwiftUI

import ApiPackage

// ----------------------------------------------------------------------------
// MARK: - View

struct AtuSubView: View {
  let labelWidth: CGFloat
  let radio: Radio?
  
  @Environment(ViewModel.self) private var viewModel
  
  // Consistent label width for alignment across states
//  private let labelWidth: CGFloat = 80
  private let valueWidth: CGFloat = 160
  private let statusWidth: CGFloat = 240

  var body: some View {
    Group {
//      if let radio {
        if radio?.atuPresent != nil {
          atuContent
        } else {
          noAtuContent
        }
//      } else {
//        noRadioContent
//      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
  
  // MARK: - Sections
  
  private var atuContent: some View {
    let atu = viewModel.api.atu
    return Grid(alignment: .leading, horizontalSpacing: 0, verticalSpacing: 0) {
      GridRow {
        Text("ATU")
          .frame(width: labelWidth, alignment: .leading)
          .foregroundStyle(.yellow)
        
        Group {
          ToggleRow(label: "ATU Enabled", isOn: atu.enabled)
          ToggleRow(label: "Memories Enabled", isOn: atu.memoriesEnabled)
          ToggleRow(label: "Using Memories", isOn: atu.usingMemory)
        }
        .frame(width: valueWidth, alignment: .leading)
        
        LabeledValue(label: "Tune Status", value: atu.status.rawValue, valueColor: .secondary)
          .frame(width: statusWidth, alignment: .leading)
      }
    }
  }
  
  private var noAtuContent: some View {
    HStack(spacing:0) {
      Text("ATU")
        .frame(width: labelWidth, alignment: .leading)
        .foregroundStyle(.yellow)
      
      Text("----- NONE -----")
        .foregroundStyle(.red)
    }
  }
  
  private var noRadioContent: some View {
    HStack(spacing:0) {
      Text("ATU")
        .frame(width: labelWidth, alignment: .leading)
        .foregroundStyle(.yellow)
      
      Text("----- NO RADIO -----")
        .foregroundStyle(.red)
    }
  }
}

// MARK: - Helper Views

private struct ToggleRow: View {
  let label: String
  let isOn: Bool
  var onText: String = "Y"
  var offText: String = "N"
  
  var body: some View {
    HStack(spacing: 5) {
      Text(label)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
      Text(isOn ? onText : offText)
        .foregroundStyle(isOn ? .green : .red)
        .monospacedDigit()
    }
    .accessibilityElement(children: .combine)
    .accessibilityLabel(Text(label))
    .accessibilityValue(Text(isOn ? "Yes" : "No"))
  }
}

private struct LabeledValue: View {
  let label: String
  let value: String
  var valueColor: Color = .primary
  
  var body: some View {
    HStack(spacing: 5) {
      Text(label)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
      Text(value)
        .foregroundStyle(valueColor)
        .monospacedDigit()
    }
    .accessibilityElement(children: .combine)
    .accessibilityLabel(Text(label))
    .accessibilityValue(Text(value))
  }
}
// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  AtuSubView(labelWidth: 80, radio: nil)
    .environment(ViewModel(SettingsModel()))
    .frame(width: 1000)
}
