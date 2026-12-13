//
//  SendView.swift
//  ApiExplorer/Subviews
//
//  Created by Douglas Adams on 10/06/24.
//

import SwiftUI
import ApiPackage

#if os(iOS)
extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
#endif

// ----------------------------------------------------------------------------
// MARK: - View

public struct SendView: View {
  
  @Environment(ViewModel.self) private var viewModel
  @AppStorage(SettingsKey.commandToSend.rawValue) private var commandToSend = ""
  @AppStorage(SettingsKey.clearOnSend.rawValue) private var clearOnSend = false

  public var body: some View {

    HStack {
      Button("Send") {
        viewModel.settings.reloadChangedPreferences()
        viewModel.sendButtonTapped()
      }
        .keyboardShortcut(.defaultAction)
        .disabled(viewModel.isConnected == false)
      
      HStack {
        ClearableTextField(placeholder: "Command to send", text: $commandToSend)
#if os(macOS)
          .autocorrectionDisabled(true)
#endif
        Spacer()
        //        Button("Clear on Send") {viewModel.settings.clearOnSend.toggle()}
        Toggle("Clear on Send", isOn: $clearOnSend)
          .toggleStyle(CustomToggleStyle())
      }
    }
  }
}

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  SendView()
    .environment(ViewModel(PreferencesStore()))
  
    .frame(width: 1000)
}


public struct ClearableTextField: View {
  var placeholder: String = ""
  @Binding var text: String
  
  public var body: some View {
    ZStack(alignment: .trailing) {
      TextField(placeholder, text: $text)
        .textFieldStyle(.roundedBorder)
#if os(iOS)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled(true)
        .keyboardType(.asciiCapable)
        .onSubmit {
          hideKeyboard()
        }
#endif
      
      if !text.isEmpty {
        Button(action: { text = "" }) {
          Image(systemName: "xmark.circle.fill")
            .foregroundColor(.gray)
        }
        .buttonStyle(.plain)
        .padding(.trailing, 8)
      }
    }
  }
}
