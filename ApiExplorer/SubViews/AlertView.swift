//
//  AlertView.swift
//  ApiExplorer
//
//  Created by Douglas Adams on 6/12/25.
//

import SwiftUI

// ----------------------------------------------------------------------------
// MARK: - View

public struct AlertView: View {
  let simpleAlert: Bool
  
  @Environment(ViewModel.self) private var viewModel
  @Environment(\.dismiss) var dismiss
  @AppStorage(SettingsKey.alertOnError.rawValue) private var alertOnError = true
  @AppStorage(SettingsKey.alertOnWarning.rawValue) private var alertOnWarning = true
  
  public var body: some View {
    
    VStack(alignment: .center, spacing: 20) {
      Text(viewModel.alertInfo?.title ?? "An Unknown event has been logged")
        .font(.headline)
      
      Divider()
        .frame(height: 2)
        .background(Color.gray)

      Spacer()
      
      Text(viewModel.alertInfo?.message ?? "Something BAD happened")
        .font(.body)
      
      Spacer()

      Divider()
        .frame(height: 2)
        .background(Color.gray)

      
      // Checkboxes
      HStack(spacing: 40) {
        if !simpleAlert {
          HStack(spacing: 5) {
            Text("Show:    Errors")
            Toggle("", isOn: $alertOnError)
              .labelsHidden()
          }

          HStack(spacing: 5) {
            Text("Warnings")
            Toggle("Warnings", isOn: $alertOnWarning)
              .labelsHidden()
          }
        }
        
        Spacer()
          
        Button("OK") { dismiss() }
          .keyboardShortcut(.defaultAction)
        }
      }
    .padding()
//    .frame(minWidth: 300)
  }
}

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview("Normal)") {
  AlertView(simpleAlert: false)
    .environment(ViewModel(PreferencesStore()))
}

#Preview("Simple") {
  AlertView(simpleAlert: true)
    .environment(ViewModel(PreferencesStore()))
}
