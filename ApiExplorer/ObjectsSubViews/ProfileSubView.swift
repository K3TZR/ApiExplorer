//
//  ProfileSubView.swift
//  ApiExplorer/ObjectsSubViews
//
//  Created by Douglas Adams on 4/12/25.
//

import SwiftUI

import ApiPackage

// MARK: - View

struct ProfileSubView: View {
  let labelWidth: CGFloat
  
  @Environment(ViewModel.self) private var viewModel
  
  private func name(_ id: String) -> String {
    id.components(separatedBy: " ").first ?? "???"
  }
  
  var body: some View {
    Grid(alignment: .topLeading, horizontalSpacing: 20, verticalSpacing: 5) {
      if viewModel.api.profiles.count > 0 {
        HeadingView
        DetailView
        
      } else {
        NoProfilesView
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
  
  @ViewBuilder
  private var NoProfilesView: some View {
    HStack(spacing: 0) {
      Text("Profiles")
        .frame(width: labelWidth, alignment: .leading)
        .accessibilityLabel("Profiles column")
        .foregroundStyle(.yellow)
      
      Text("----- NONE -----")
        .foregroundStyle(.red)
        .accessibilityLabel("None")
    }
  }

  @ViewBuilder
  private var HeadingView: some View {
    HStack(spacing: 0) {
      Text("Profiles")
        .objectProperties(viewModel.api.profiles)
        .frame(width: labelWidth, alignment: .leading)
        .accessibilityLabel("Profiles")
      
      Group {
        Text("ID")
          .accessibilityLabel("ID")
        Text("Current")
          .accessibilityLabel("Current")
      }
      .frame(width: 80, alignment: .leading)

      Text("List")
        .accessibilityLabel("List")
    }
    .foregroundStyle(.yellow)
  }
  
  @ViewBuilder
  private var DetailView: some View {
    ForEach(viewModel.api.profiles.sorted(by: { $0.id < $1.id }), id: \.id) { profile in
      HStack(spacing: 0) {
        Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
          .frame(width: labelWidth)
        
        Group {
          Text(name(profile.id).uppercased())
            .objectProperties(profile)
            .accessibilityLabel("ID: \(name(profile.id).uppercased())")
          Text(profile.current.isEmpty ? "-none-" : profile.current)
            .foregroundStyle(profile.current.isEmpty ? .red : .secondary)
            .accessibilityLabel("Current: \(profile.current.isEmpty ? "None" : profile.current)")
        }
        .frame(width: 80, alignment: .leading)

        Text(profile.list.joined(separator: ", "))
          .foregroundStyle(.secondary)
          .accessibilityLabel("List: \(profile.list.joined(separator: ", "))")
      }
    }
  }
}

// MARK: - Preview

#Preview {
  ProfileSubView(labelWidth: 80)
    .environment(ViewModel(PreferencesStore()))
  
    .frame(minWidth: 1000)
}
