//
//  GuiClientSubView.swift
//  ApiExplorer/ObjectsSubViews
//
//  Created by Douglas Adams on 1/23/22.
//

import SwiftUI

import ApiPackage

// MARK: - View

struct GuiClientSubView: View {
  let radio: Radio?
  let viewMode: ViewMode
  
  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      HeadingView
    }
  }
  
  @ViewBuilder
  private var HeadingView: some View {
    if let radio {
      ForEach(radio.guiClients, id: \.id) { guiClient in
        HStack(spacing: 0) {
          Text(guiClient.station)
            .bold()
            .frame(width: 200, alignment: .leading)
            .foregroundStyle(.green)
            .truncationMode(.tail)
            .lineLimit(1)   // This is critical
            .clipped()
            .help(guiClient.station)
          
          Group {
            LabeledView(label: "Handle", value: guiClient.handle)
            LabeledView(label: "Program", value: guiClient.program)
          }
          .frame(width: 200, alignment: .leading)
          .foregroundColor(.secondary)
          
          ToggleView(label: "LocalPtt", isOn: guiClient.pttEnabled)
            .frame(width: 80, alignment: .leading)
            .foregroundColor(.secondary)
          
          LabeledView(label: "ClientId", value: guiClient.clientId == nil ? "Unknown" : guiClient.clientId!.uuidString)
            .frame(alignment: .leading)
            .foregroundColor(.secondary)
        }
        if radio.guiClients.last != guiClient {
          Divider()
            .frame(height: 2)
            .background(Color.gray)
        }
        if viewMode != .messages {
          DetailView(handle: guiClient.handle.handle!)
        }
      }
    }
  }
  
  private struct DetailView: View {
    let handle: UInt32
    
    @Environment(ViewModel.self) private var viewModel
    @AppStorage(SettingsKey.fontSize.rawValue) private var fontSize = Preferences.fontSize
    @AppStorage(SettingsKey.stationObjectFilters.rawValue) private var stationFiltersData = SelectionStorage.encodeFilters(Set([StationObjectFilter.panadapters, .waterfalls, .slices, .meters]))
    
    var body: some View {
      ScrollView([.vertical]) {
        VStack(alignment: .leading) {
          PanadapterSubView(handle: handle, filters: SelectionStorage.decodeFilters(StationObjectFilter.self, from: stationFiltersData) ?? [])
#if os(macOS)
            .background(AlwaysVisibleScroller())
#endif
        }
      }
      .scrollIndicators(.visible, axes: .vertical)
      .frame(maxWidth: .infinity, alignment: .leading) // Ensure left alignment
      .textSelection(.enabled)
      .font(.system(size: CGFloat(fontSize), weight: .regular, design: .monospaced))
    }
  }
}

#if os(macOS)
private struct AlwaysVisibleScroller: NSViewRepresentable {
  func makeNSView(context: Context) -> ScrollerConfigurationView {
    ScrollerConfigurationView()
  }
  
  func updateNSView(_ view: ScrollerConfigurationView, context: Context) {
    view.configureScroller()
  }
  
  final class ScrollerConfigurationView: NSView {
    override func viewDidMoveToWindow() {
      super.viewDidMoveToWindow()
      configureScroller()
    }
    
    func configureScroller() {
      guard let scrollView = enclosingScrollView else { return }
      scrollView.scrollerStyle = .legacy
      scrollView.autohidesScrollers = false
      scrollView.hasVerticalScroller = true
    }
  }
}
#endif

// MARK: - Preview

#Preview {
  GuiClientSubView(radio: nil, viewMode: .messages)
    .environment(ViewModel(PreferencesStore()))

    .frame(width: 1250)
}
