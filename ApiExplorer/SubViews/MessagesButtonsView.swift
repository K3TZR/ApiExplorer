//
//  BottomButtonsView.swift
//  Api/ViewerSubviews
//
//  Created by Douglas Adams on 10/06/24.
//

import SwiftUI
import UniformTypeIdentifiers

import ApiPackage

// ----------------------------------------------------------------------------
// MARK: - View

public struct MessagesButtonsView: View {
//  let viewMode: ViewMode

  @Environment(ViewModel.self) private var viewModel
  @AppStorage(SettingsKey.newLineBetweenMessages.rawValue) private var newLineBetweenMessages = Preferences.newLineBetweenMessages
  @AppStorage(SettingsKey.showTimes.rawValue) private var showTimes = Preferences.showTimes
  @AppStorage(SettingsKey.gotoBottom.rawValue) private var gotoBottom = false
  @AppStorage(SettingsKey.showPings.rawValue) private var showPings = false

  @State private var isSaving: Bool = false
  @State private var document: SaveDocument?

  public var body: some View {
    @Bindable var viewModel = viewModel

    VStack(alignment: .leading) {
      HStack( spacing: 10) {

        Spacer()
        
//        if viewMode == .messages || viewMode == .all {
          
          HStack(spacing: 5) {
            Toggle("Spacing", isOn: $newLineBetweenMessages)
            Toggle("Times", isOn: $showTimes)
            Toggle("Reverse", isOn: $gotoBottom)
            Toggle("Pings", isOn: $showPings)
              .onChange(of: showPings) {
                if $1 == false { viewModel.messages.removePings() }
              }
          }
          .toggleStyle(CustomToggleStyle())
          
          Spacer()
          
          Button("Save") {
            document = SaveDocument(text: String(describing: viewModel.messages))
            isSaving = true
          }
          
          Spacer()
          
          Button("Clear") { viewModel.messages.clear() }
//        }
      }
      .frame(maxWidth: .infinity)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    
    // Save Dialog
    .fileExporter(isPresented: $isSaving, document: document, contentType: .plainText, defaultFilename: "ApiExplorer.log") { result in
      switch result {
      case .success(let url):
        apiLog(.info, "ApiExplorer: Log Exported to \(url)")
      case .failure(let error):
        apiLog(.warning, "ApiExplorer: Log Export failed, \(error)") 
      }
    }
  }
}

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  MessagesButtonsView()
    .environment(ViewModel(PreferencesStore()))
  
    .frame(width: 1000)
}

// ----------------------------------------------------------------------------
// MARK: - Alternate controls (iOS vs macOS)

public struct ToggleX: View {
  let title: String
  let isOn: Binding<Bool>
  
  public var body: some View {

#if os(macOS)
    Toggle(title, isOn: isOn)
      .toggleStyle(ButtonToggleStyle())
#else
    Toggle(title, isOn: isOn)
      .toggleStyle(ButtonToggleStyle())
//      .border(Color.gray, width: 0.5)
//      .background(isOn.wrappedValue ? Color.blue.opacity(0.5) : Color.clear)
//      .foregroundColor(isOn.wrappedValue ? Color.white : Color.blue)
#endif
  }
}

//public struct ToggleY: View {
//  let title: String
//  let isOn: Binding<Bool>
//  
//  public var body: some View {
//
//#if os(macOS)
//    Toggle(title, isOn: Binding(
//      get: { !isOn.wrappedValue },
//      set: { isOn.wrappedValue = !$0 }
//  ))
//      .toggleStyle(ButtonToggleStyle())
//#else
//    Toggle(title, isOn: isOn)
//      .toggleStyle(ButtonToggleStyle())
//      .border(Color.gray, width: 0.5)
//      .background(isOn.wrappedValue ? Color.blue.opacity(0.5) : Color.clear)
//      .foregroundColor(isOn.wrappedValue ? Color.white : Color.blue)
//#endif
//  }
//}


public struct StepperX: View {
  let title: String
  let value: Binding<Int>
  let range: ClosedRange<Int>
  let width: CGFloat?
  
  public var body: some View {

#if os(macOS)
    HStack(spacing: 5) {
      Stepper("Font", value: value, in: 8...14)
      Text(value.wrappedValue, format: .number).frame(alignment: .leading)
    }
//      .frame(width: width)
#else
    VStack(spacing: 0) {
      Text(title)
        .frame(maxWidth: .infinity, alignment: .center)
      HStack(spacing: 5) {
        Stepper("", value: value, in: range)
          .labelsHidden()
        Text(value.wrappedValue, format: .number).frame(alignment: .leading)
      }
    }
    .frame(width: width)
#endif
  }
}

//public struct PickerX: View {
//  let title: String
//  let selection: Binding<DaxChoice>
//  let width: CGFloat?
//  let content: () -> some View
//  
//  public var body: some View {
//
//#if os(macOS)
//    Picker(title, selection: selection, content: content)
//#else
//    VStack(spacing: 0) {
//      Text(title)
//        .frame(maxWidth: .infinity, alignment: .center)
//      Toggle(title, isOn: isOn)
//        .labelsHidden()
//    }
//    .frame(width: width)
//#endif
//  }
//}

