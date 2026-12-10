//
//  ObjectsMessagesSplitView.swift
//  ApiExplorer
//
//  Created by Douglas Adams on 5/14/25.
//

import SwiftUI

public struct ObjectsMessagesSplitView: View {
  let viewMode: ViewMode

  @AppStorage(SettingsKey.allRadioPaneFraction.rawValue) private var storedRadioFraction = Preferences.allRadioPaneFraction
  @AppStorage(SettingsKey.allStationPaneFraction.rawValue) private var storedStationFraction = Preferences.allStationPaneFraction
  @AppStorage(SettingsKey.objectsRadioPaneFraction.rawValue) private var storedObjectsRadioFraction = Preferences.objectsRadioPaneFraction

  private var radioFraction: CGFloat {
    get { CGFloat(storedRadioFraction) }
    nonmutating set { storedRadioFraction = Double(newValue) }
  }

  private var stationFraction: CGFloat {
    get { CGFloat(storedStationFraction) }
    nonmutating set { storedStationFraction = Double(newValue) }
  }

  private var objectsRadioFraction: CGFloat {
    get { CGFloat(storedObjectsRadioFraction) }
    nonmutating set { storedObjectsRadioFraction = Double(newValue) }
  }
  @State private var dragStart: CGFloat?

  private let dividerHeight: CGFloat = 10
  private let minimumFraction: CGFloat = 0.2

  public var body: some View {
    VStack(spacing: 10) {
      switch viewMode {
      case .all:
        GeometryReader { geometry in
          let available = max(0, geometry.size.height - 2 * dividerHeight)
          VStack(spacing: 0) {
            ObjectsView(viewMode: viewMode, section: .radio)
              .frame(maxWidth: .infinity)
              .frame(height: available * radioFraction, alignment: .top)
              .clipped()

            divider("Radio and station", value: radioFraction, available: available) { value in
              let total = radioFraction + stationFraction
              radioFraction = min(max(value, minimumFraction), total - minimumFraction)
              stationFraction = total - radioFraction
            }

            ObjectsView(viewMode: viewMode, section: .station)
              .frame(maxWidth: .infinity)
              .frame(height: available * stationFraction, alignment: .top)
              .clipped()

            divider("Station and messages", value: radioFraction + stationFraction, available: available) { value in
              stationFraction = min(max(value, radioFraction + minimumFraction), 1 - minimumFraction) - radioFraction
            }

            MessagesView()
              .frame(maxWidth: .infinity)
              .frame(height: available * (1 - radioFraction - stationFraction), alignment: .top)
              .clipped()
          }
        }
        Divider().background(Color.gray)
        MessagesButtonsView()

      case .objects:
        GeometryReader { geometry in
          let available = max(0, geometry.size.height - dividerHeight)
          VStack(spacing: 0) {
            ObjectsView(viewMode: viewMode, section: .radio)
              .frame(maxWidth: .infinity)
              .frame(height: available * objectsRadioFraction, alignment: .top)
              .clipped()
            divider("Radio and station", value: objectsRadioFraction, available: available) { value in
              objectsRadioFraction = min(max(value, minimumFraction), 1 - minimumFraction)
            }
            ObjectsView(viewMode: viewMode, section: .station)
              .frame(maxWidth: .infinity)
              .frame(height: available * (1 - objectsRadioFraction), alignment: .top)
              .clipped()
          }
        }

      case .messages:
        ObjectsView(viewMode: viewMode)
          .frame(maxWidth: .infinity)
        Divider().frame(height: 2).background(Color.gray)
        MessagesView()
          .frame(maxWidth: .infinity)
        Divider().frame(height: 2).background(Color.gray)
        MessagesButtonsView()
      }
    }
    .frame(maxHeight: .infinity)
  }

  private func divider(
    _ label: String,
    value: CGFloat,
    available: CGFloat,
    update: @escaping (CGFloat) -> Void
  ) -> some View {
    Color.clear
      .frame(height: dividerHeight)
      .overlay {
        Rectangle()
          .fill(Color.blue)
          .frame(height: 2)
      }
      .contentShape(Rectangle())
      .pointerStyle(.rowResize)
      .gesture(
        DragGesture(minimumDistance: 0)
          .onChanged { gesture in
            guard available > 0 else { return }
            if dragStart == nil {
              dragStart = value
            }
            update((dragStart ?? value) + gesture.translation.height / available)
          }
          .onEnded { _ in dragStart = nil }
      )
      .accessibilityLabel("\(label) divider")
      .accessibilityAdjustableAction { direction in
        switch direction {
        case .increment: update(value + 0.05)
        case .decrement: update(value - 0.05)
        @unknown default: break
        }
      }
  }
}
