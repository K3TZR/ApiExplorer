//
//  ApiExplorerApp.swift
//  ApiExplorer
//
//  Created by Douglas Adams on 2/21/25.
//

import SwiftUI
import os

import ApiPackage

@main
struct ApiExplorerApp: App {
#if os(macOS)
  @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
#else
  @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
#endif
  
  let testedVersion: String = "4.3.19"
  @AppStorage(SettingsKey.fontSize.rawValue) private var fontSize = Preferences.fontSize
  @State var viewModel = ViewModel(PreferencesStore())
  
  var body: some Scene {
    WindowGroup() {
      ApiView()
        .environment(viewModel)
    }
#if os(macOS)
    .commands {
      CommandGroup(replacing: .newItem) {
        Button("Font") {
          var currentSize = fontSize
          currentSize += 1
          fontSize = currentSize.bracket(8, 14)
        }
        .keyboardShortcut("+", modifiers: .command)
      }
      CommandGroup(replacing: .appInfo) {
        Button("About ApiExplorer") {
#if os(macOS)
  let credits = NSAttributedString(string:
"""

Tested with Version \(testedVersion) Radio firmware

""",
  attributes: [.font: NSFont.systemFont(ofSize: NSFont.systemFontSize)])
  NSApplication.shared.orderFrontStandardAboutPanel(options: [NSApplication.AboutPanelOptionKey.credits: credits])
#endif
        }
      }
    }
#endif
    
#if os(macOS)
    Settings {
      SettingsView()
        .environment(viewModel)
    }
#endif
  }
}

// ----------------------------------------------------------------------------
// MARK: - App Delegate

#if os(macOS)
import AppKit
final class AppDelegate: NSObject, NSApplicationDelegate {
  func applicationDidFinishLaunching(_ notification: Notification) {
    NSApplication.shared.windows.forEach { $0.tabbingMode = .disallowed }
    UserDefaults.standard.register(defaults: ["NSQuitAlwaysKeepsWindows": false])
  }
  
  func applicationWillFinishLaunching(_ notification: Notification) {
    
  }
  
  func applicationWillTerminate(_ notification: Notification) {
    appLog(.info, "ApiExplorerApp (macOS): application terminated")
  }
  
  func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    true
  }
}

#else
import UIKit
final class AppDelegate: NSObject, UIApplicationDelegate {
  func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
  ) -> Bool {
    return true
  }
  
  func applicationWillTerminate(_ application: UIApplication) {
    appLog(.info, "ApiExplorerApp (iOS): application terminated")
  }
}
#endif

