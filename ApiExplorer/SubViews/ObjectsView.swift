//
//  ObjectsView.swift
//  ApiExplorer/Subviews
//
//  Created by Douglas Adams on 10/07/24.
//

import SwiftUI

import ApiPackage

// ----------------------------------------------------------------------------
// MARK: - View

public struct ObjectsView: View {
  let viewMode: ViewMode
  var section: Section = .both

  enum Section {
    case radio, station, both
  }
  
  @Environment(ViewModel.self) private var viewModel
  @AppStorage(SettingsKey.radioObjectFilters.rawValue) private var radioFiltersData = SelectionStorage.encodeFilters(Set<RadioObjectFilter>())
  private var radioObjectFilters: Set<RadioObjectFilter> {
    get { SelectionStorage.decodeFilters(RadioObjectFilter.self, from: radioFiltersData) ?? [] }
    nonmutating set { radioFiltersData = SelectionStorage.encodeFilters(newValue) }
  }
  @AppStorage(SettingsKey.stationObjectFilters.rawValue) private var stationFiltersData = SelectionStorage.encodeFilters(Set([StationObjectFilter.panadapters, .waterfalls, .slices, .meters]))
  private var stationObjectFilters: Set<StationObjectFilter> {
    get { SelectionStorage.decodeFilters(StationObjectFilter.self, from: stationFiltersData) ?? [] }
    nonmutating set { stationFiltersData = SelectionStorage.encodeFilters(newValue) }
  }
  
//  @State private var selectedFilters: Set<String> = []
  @State private var showObjectFilterSettings: Bool = false
  @State private var showStationFilterSettings: Bool = false

  var radio: Radio? {
    if let selection = viewModel.api.activeSelection {
      return viewModel.api.radios.first(where: {$0.id == selection.radioId})
    }
    return nil
  }
  
  public var body: some View {
    
    // Custom vertical split, works for macOS and iOS
    VStack(alignment: .leading, spacing: 10) {
      if section != .station {
      if viewMode != .messages {
        HStack {
          Button("RADIO Properties") {showObjectFilterSettings.toggle()}
            .popover(isPresented: $showObjectFilterSettings, arrowEdge: .trailing) {
              ObjectsFilterPopover()
                .padding(10)
            }

          Text(radioObjectFilters.map(\.rawValue).sorted().joined(separator: ", "))
        }
      }
      
      RadioSubView(radio: radio, viewMode: viewMode)
        .frame(maxWidth: .infinity)
      
      }

      if section == .both {
        Divider()
          .frame(height: 2)
          .background(Color.gray)
      }

      if section != .radio {
      if viewMode != .messages {
        HStack {
          Button("STATION Properties") {showStationFilterSettings.toggle()}
            .popover(isPresented: $showStationFilterSettings, arrowEdge: .trailing) {
              StationsFilterPopover()
                .padding(10)
            }

          Text(stationObjectFilters.map(\.rawValue).sorted().joined(separator: ", "))
        }
      }
      
      GuiClientSubView(radio: radio, viewMode: viewMode)
        .frame(maxWidth: .infinity)
      }
    }
  }
}

public struct ObjectsFilterPopover: View {

  @AppStorage(SettingsKey.radioObjectFilters.rawValue) private var radioFiltersData = SelectionStorage.encodeFilters(Set<RadioObjectFilter>())
  private var radioObjectFilters: Set<RadioObjectFilter> {
    get { SelectionStorage.decodeFilters(RadioObjectFilter.self, from: radioFiltersData) ?? [] }
    nonmutating set { radioFiltersData = SelectionStorage.encodeFilters(newValue) }
  }
  @Environment(\.dismiss) var dismiss

  public var body: some View {

    VStack(alignment: .leading) {
      Text("Choose ONE or MORE")

      Divider()
        .frame(height: 2)
        .background(Color.gray)

      HStack {
        Text("all")
        Spacer()
      }
      .contentShape(Rectangle())
      .onTapGesture {
        radioObjectFilters = Set(RadioObjectFilter.allCases)
      }
      
      HStack {
        Text("none")
        Spacer()
      }
      .contentShape(Rectangle())
      .onTapGesture {
        radioObjectFilters.removeAll()
      }

      Divider()
      
      ForEach(RadioObjectFilter.allCases, id: \.self) { item in
        HStack {
          Text(item.rawValue)
          
          Spacer()
          if radioObjectFilters.contains(item) {
            Image(systemName: "checkmark")
              .foregroundColor(.accentColor)
          }
        }
        .contentShape(Rectangle())
        .onTapGesture {
          if radioObjectFilters.contains(item) {
            radioObjectFilters.remove(item)
          } else {
            radioObjectFilters.insert(item)
          }
        }
        
      }
    }
  }
}

public struct StationsFilterPopover: View {

  @AppStorage(SettingsKey.stationObjectFilters.rawValue) private var stationFiltersData = SelectionStorage.encodeFilters(Set([StationObjectFilter.panadapters, .waterfalls, .slices, .meters]))
  private var stationObjectFilters: Set<StationObjectFilter> {
    get { SelectionStorage.decodeFilters(StationObjectFilter.self, from: stationFiltersData) ?? [] }
    nonmutating set { stationFiltersData = SelectionStorage.encodeFilters(newValue) }
  }
  @Environment(\.dismiss) var dismiss

  public var body: some View {

    VStack {
      Text("Choose ONE or MORE")
      
      Divider()
        .frame(height: 2)
        .background(Color.gray)

      HStack {
        Text("all")
        Spacer()
      }
      .contentShape(Rectangle())
      .onTapGesture {
        stationObjectFilters = Set(StationObjectFilter.allCases)
      }
      
      HStack {
        Text("none")
        Spacer()
      }
      .contentShape(Rectangle())
      .onTapGesture {
        stationObjectFilters.removeAll()
      }

      Divider()
      
      ForEach(StationObjectFilter.allCases, id: \.self) { item in
        HStack {
          Text(item.rawValue)
          
          Spacer()
          if stationObjectFilters.contains(item) {
            Image(systemName: "checkmark")
              .foregroundColor(.accentColor)
          }
        }
        .contentShape(Rectangle())
        .onTapGesture {
          if stationObjectFilters.contains(item) {
            stationObjectFilters.remove(item)
          } else {
            stationObjectFilters.insert(item)
          }
        }        
      }
    }
  }
}

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  ObjectsView(viewMode: .all)
    .environment(ViewModel(PreferencesStore()))
}

// ----------------------------------------------------------------------------
// MARK: - Structs & Enums

public enum RadioObjectFilter: String, CaseIterable, Sendable {
  case amplifiers
  case atu
  case bandSettings = "band settings"
  case cwx
  case equalizers
  case gps
  case interlocks
  case memories
  case meters
  case profiles
  case streams
  case tnfs
  case transmit
  case usbCables
  case wan
  case waveforms
  case xvtrs
}

public enum StationObjectFilter: String, CaseIterable, Sendable {
  case panadapters
  case waterfalls
  case slices
  case meters
  case streams
}
