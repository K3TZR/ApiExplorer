#if os(macOS)
import AppKit
import SwiftUI

// Place this view in the background of the scroll content.
struct AlwaysVisibleScroller: NSViewRepresentable {
    func makeNSView(context: Context) -> ConfigurationView {
        ConfigurationView()
    }

    func updateNSView(_ nsView: ConfigurationView, context: Context) {
        nsView.configureScroller()
    }

    final class ConfigurationView: NSView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            configureScroller()
        }

        func configureScroller() {
            guard let scrollView = enclosingScrollView else { return }

            // Legacy scrollers are always visible.
            scrollView.scrollerStyle = .legacy
            scrollView.autohidesScrollers = false
            scrollView.hasVerticalScroller = true
        }
    }
}
#endif
