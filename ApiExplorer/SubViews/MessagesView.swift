//
//  MessagesView.swift
//  SDRApi/Subviews
//
//  Created by Douglas Adams on 1/28/24.
//

import SwiftUI
import ApiPackage
#if os(macOS)
import AppKit
import UniformTypeIdentifiers
#endif

// ----------------------------------------------------------------------------
// MARK: - View

struct MessagesView: View {
  
  @Environment(ViewModel.self) private var viewModel
  @AppStorage(SettingsKey.newLineBetweenMessages.rawValue) private var newLineBetweenMessages = Preferences.newLineBetweenMessages
  @AppStorage(SettingsKey.showTimes.rawValue) private var showTimes = Preferences.showTimes
  @AppStorage(SettingsKey.fontSize.rawValue) private var fontSize = Preferences.fontSize
  @AppStorage(SettingsKey.messageFilterText.rawValue) private var messageFilterText = ""
  @AppStorage(SettingsKey.gotoBottom.rawValue) private var gotoBottom = false
  
  @State var id: UUID?
  
  var body: some View {
    
    VStack(alignment: .leading, spacing: 10) {
      FilterView()
      
      if viewModel.messages.filteredMessages.count == 0 {
        Spacer()
        
      } else {
        ScrollView([.vertical]) {
          LazyVStack(alignment: .leading) {
            ForEach(viewModel.messages.filteredMessages.reversed(), id: \.id) { tcpMessage in
              HStack(alignment: .top) {
                if showTimes { Text(tcpMessage.interval, format: .number.precision(.fractionLength(6))) }
                Text(textLine(tcpMessage.text + "\(newLineBetweenMessages ? "\n" : "")"))
              }
              .textSelection(.enabled)
              .font(.system(size: CGFloat(fontSize), weight: .regular, design: .monospaced))
            }
          }
        }
        .scrollPosition(id: $id)
        
        .onChange(of: gotoBottom) {
          if $1 {
            self.id = viewModel.messages.filteredMessages.first?.id
          } else {
            self.id = viewModel.messages.filteredMessages.last?.id
          }
        }
      }
    }
  }
}

private struct FilterView: View {
  
  @Environment(ViewModel.self) private var viewModel
  @AppStorage(SettingsKey.messageFilter.rawValue) private var messageFilter = MessagesModel.Filter.all
  @AppStorage(SettingsKey.messageFilterText.rawValue) private var messageFilterText = ""
  
  @State private var showMessageFilterSettings: Bool = false
  @State private var showIssues: Bool = false

  var body: some View {
    @Bindable var viewModelBinding = viewModel
    
    HStack {
      HStack {
        Button("MESSAGE Type") {showMessageFilterSettings.toggle()}
          .popover(isPresented: $showMessageFilterSettings, arrowEdge: .trailing) {
            MessagesFilterPopover()
              .padding(10)
          }

        Text(messageFilter.rawValue)
          .frame(width: 100, alignment: .leading)
      }
      .onChange(of: messageFilter) {
        viewModel.messages.reFilter()
      }
      
      ClearableTextField(placeholder: "filter text", text: $messageFilterText)
        .frame(width: 400)
        .onChange(of: messageFilterText) {
          viewModel.messages.reFilter()
        }
      Spacer()
      Button("Issues") {showIssues.toggle()}
        .popover(isPresented: $showIssues, arrowEdge: .bottom) {
          IssuesPopover()
            .padding(10)
        }
    }
  }
}

// ----------------------------------------------------------------------------
// MARK: - Extension

extension MessagesView {
  
  @MainActor func textLine( _ text: String) -> AttributedString {
    var attString = AttributedString(text)
    // color it appropriately
    if text.prefix(1) == "C" { attString.foregroundColor = .systemGreen }                        // Commands
    if text.prefix(1) == "R" && text.contains("|0|") { attString.foregroundColor = .systemGray } // Replies no error
    if text.prefix(1) == "R" && !text.contains("|0|") { attString.foregroundColor = .systemRed } // Replies w/error
    if text.prefix(2) == "S0" { attString.foregroundColor = .systemOrange }                      // S0
    
    // highlight any filterText value
    if !messageFilterText.isEmpty {
      if let range = attString.range(of: messageFilterText, options: [.caseInsensitive]) {
        attString[range].underlineStyle = .single
        attString[range].foregroundColor = .yellow
        //        attString[range].font = NSFont(name: "System", size: 16)
      }
    }
    return attString
  }
  
}

public struct MessagesFilterPopover: View {
  
  @AppStorage(SettingsKey.messageFilter.rawValue) private var messageFilter = MessagesModel.Filter.all
  @Environment(ViewModel.self) private var viewModel
  @Environment(\.dismiss) var dismiss
  
  public var body: some View {
    
    VStack {
      Text("Choose ONE")
      
      Divider()
        .frame(height: 2)
        .background(Color.gray)
      
      ForEach(MessagesModel.Filter.allCases, id: \.self) { item in
        HStack {
          Text(item.rawValue)
          
          Spacer()
          if messageFilter == item {
            Image(systemName: "checkmark")
              .foregroundColor(.accentColor)
          }
        }
        .contentShape(Rectangle())
        .onTapGesture {
          if messageFilter == item {
            messageFilter = MessagesModel.Filter.all
          } else {
            messageFilter = item
          }
        }
      }      
    }
  }
}

public struct IssuesPopover: View {
  @State private var issues: [String: String] = [:]
  
  public var body: some View {
    VStack(alignment: .leading) {
      if issues.isEmpty {
        Text("None")
      } else {
        ForEach(issues.sorted(by: { $0.key < $1.key }), id: \.key) { pair in
          Text(pair.value)
            .textSelection(.enabled)
            .fixedSize(horizontal: true, vertical: false)
        }
      }
#if os(macOS)
      Divider()
      HStack {
        Spacer()
        Button("Save") { saveIssues() }
      }
#endif
    }
    .frame(maxWidth: .infinity)
    .padding()
    .task {
      issues = await ApiLog.shared.fetchIssues()
    }
  }

#if os(macOS)
  private func saveIssues() {
    let contents = issues.isEmpty ? "None" : issues.sorted { $0.key < $1.key }.map(\.value).joined(separator: "\n")
    let panel = NSSavePanel()
    panel.nameFieldStringValue = "Issues.txt"
    panel.directoryURL = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first
    panel.allowedContentTypes = [.plainText]
    guard panel.runModal() == .OK, let url = panel.url else { return }
    defer { url.stopAccessingSecurityScopedResource() }

    do {
      try contents.write(to: url, atomically: false, encoding: .utf8)
    } catch {
      let alert = NSAlert(error: error)
      alert.messageText = "Unable to Save Issues"
      alert.runModal()
    }
  }
#endif
}


// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  MessagesView()
    .environment(ViewModel(PreferencesStore()))
}
