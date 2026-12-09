//
//  WanSubView.swift
//  Api6000/SubViews
//
//  Created by Douglas Adams on 1/23/22.
//

import SwiftUI

import ApiPackage

// ----------------------------------------------------------------------------
// MARK: - View

struct WanSubView: View {
  let labelWidth: CGFloat
  
  @Environment(ViewModel.self) private var viewModel
  
  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      Line1View
      Line2View
    }
  }
  
  @ViewBuilder
  private var Line1View: some View {
    HStack(spacing: 0) {
      Text("WAN")
        .frame(width: labelWidth, alignment: .leading)
        .foregroundStyle(.yellow)
      Group {
        ToggleView(label: "Authenticated", isOn: viewModel.api.wan.radioAuthenticated)
        ToggleView(label: "Server Connected", isOn: viewModel.api.wan.serverConnected)
        LabeledView(label: "Public TLS Port", value: String(viewModel.api.wan.publicTlsPort))
        LabeledView(label: "Public UDP Port", value: String(viewModel.api.wan.publicUdpPort))
      }
      .frame(width: 200, alignment: .leading)
    }
  }

  @ViewBuilder
  private var Line2View: some View {
    HStack(spacing: 0) {
      Color.clear
        .frame(width: labelWidth)
        .gridCellUnsizedAxes([.horizontal, .vertical])
      Group {
        LabeledView(label: "Public Upnp TLS Port", value: String(viewModel.api.wan.publicUpnpTlsPort))
        LabeledView(label: "Public Upnp UDP Port", value: String(viewModel.api.wan.publicUpnpUdpPort))
        ToggleView(label: "UPNP Supported", isOn: viewModel.api.wan.upnpSupported)
      }
      .frame(width: 200, alignment: .leading)
    }
  }
}

// ----------------------------------------------------------------------------
// MARK: - Preview

#Preview {
  WanSubView(labelWidth: 80)
    .environment(ViewModel(SettingsModel()))
  
    .frame(minWidth: 1000)
}

