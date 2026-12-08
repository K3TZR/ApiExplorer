//
//  CwxSubView.swift
//  SDRApi/ObjectsSubViews
//
//  Created by Douglas Adams on 8/10/22.
//

import SwiftUI

import ApiPackage

// ----------------------------------------------------------------------------
// MARK: - View

struct CwxSubView: View {
  let labelWidth: CGFloat

  @Environment(ViewModel.self) var viewModel
  
  // Consistent label widths for alignment
  private let dataWidth: CGFloat = 80

  var body: some View {
    let cwx = viewModel.api.cwx
    
    Grid(alignment: .leading, horizontalSpacing: 0) {
      GridRow {
        Text("CWX")
          .frame(width: labelWidth, alignment: .leading)
          .foregroundStyle(.yellow)
        
        Group {
          LabeledView(label: "Delay", value: cwx.breakInDelay.formatted(), valueColor: .secondary)
          ToggleView(label: "QSK", isOn: cwx.qskEnabled, onText: "ON", offText: "OFF")
          LabeledView(label: "Speed", value: cwx.wpm.formatted(), valueColor: .secondary)
        }
        .frame(width: dataWidth, alignment: .leading)
      }
    }
  }
}

// MARK: - Helper Views

private struct ToggleView: View {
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
    .accessibilityValue(Text(isOn ? "On" : "Off"))
  }
}

private struct LabeledView: View {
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
  CwxSubView(labelWidth: 80)
    .environment(ViewModel(SettingsModel()))
    .frame(width: 1250)
}
