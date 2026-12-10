//
//  CwxSubView.swift
//  ApiExplorer/ObjectsSubViews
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
  
  var body: some View {
    let cwx = viewModel.api.cwx
    
    VStack(alignment: .leading, spacing: 0) {
      HStack(spacing: 0) {
        Text("CWX")
          .frame(width: labelWidth, alignment: .leading)
          .foregroundStyle(.yellow)
        
        Group {
          LabeledView(label: "Delay", value: cwx.breakInDelay.formatted(), valueColor: .secondary)
          ToggleView(label: "QSK", isOn: cwx.qskEnabled, onText: "ON", offText: "OFF")
          LabeledView(label: "Speed", value: cwx.wpm.formatted(), valueColor: .secondary)
        }
        .frame(width: 80, alignment: .leading)
      }
    }
  }
}

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  CwxSubView(labelWidth: 80)
    .environment(ViewModel(SettingsModel()))
    .frame(width: 1250)
}
