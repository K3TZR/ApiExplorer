import SwiftUI
import ApiPackage

extension View {
    func objectProperties<Object: InspectableObject>(_ object: Object) -> some View {
        objectProperties([object])
    }

    func objectProperties<Object: InspectableObject>(_ objects: [Object]) -> some View {
        modifier(ObjectPropertiesModifier(objects: objects))
    }
}

private struct ObjectPropertiesModifier<Object: InspectableObject>: ViewModifier {
    let objects: [Object]
    @State private var isPresented = false

    func body(content: Content) -> some View {
        if objects.isEmpty {
            content
        } else {
            content
                #if os(macOS)
                .overlay {
                    ObjectRightClick { isPresented = true }
                }
                .help("Right-click to see all properties")
                #else
                .onLongPressGesture { isPresented = true }
                #endif
                .accessibilityAction(named: "Show properties") { isPresented = true }
                .popover(isPresented: $isPresented) {
                    ObjectPropertiesView(objects: objects)
                }
        }
    }
}

private struct ObjectPropertiesView<Object: InspectableObject>: View {
    let objects: [Object]
    private let panelColor = Color(white: 0.15)

    var body: some View {
        VStack(spacing: 0) {
            Text(verbatim: objects.count == 1 ? objects.first?.inspectorTitle ?? "" : "Properties")
                .font(.headline)
                .foregroundStyle(.white)
                .padding()
            Divider()
            ScrollView {
                LazyVStack(spacing: 0, pinnedViews: .sectionHeaders) {
                    ForEach(objects, id: \.inspectorID) { object in
                        Section {
                            if let meter = object as? Meter {
                                MeterProperties(meter: meter)
                            } else {
                                PropertyRows(objectID: object.inspectorID, properties: object.inspectorProperties)
                            }
                        } header: {
                            if objects.count > 1 {
                                Text(verbatim: object.inspectorTitle)
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.vertical, 8)
                                    .background(panelColor)
                            }
                        }
                    }
                }
                .padding(.horizontal)
                .textSelection(.enabled)
            }
        }
        .frame(idealWidth: 440, idealHeight: 480)
        #if os(macOS)
        .frame(width: 440, height: 480)
        #endif
        .background(panelColor.ignoresSafeArea())
        .presentationBackground(panelColor)
        .environment(\.colorScheme, .dark)
    }
}

// Meter publishes its readings independently of Swift Observation.
private struct MeterProperties: View {
    @ObservedObject var meter: Meter

    var body: some View {
        PropertyRows(objectID: meter.inspectorID, properties: meter.inspectorProperties)
    }
}

private struct PropertyRows: View {
    let objectID: String
    let properties: [ObjectProperty]

    private struct Row: Identifiable {
        struct ID: Hashable {
            let objectID: String
            let propertyName: String
        }

        let id: ID
        let value: String
    }

    var body: some View {
        let rows = properties.map {
            Row(id: .init(objectID: objectID, propertyName: $0.id), value: $0.value)
        }

        ForEach(rows) { property in
            HStack(alignment: .firstTextBaseline, spacing: 16) {
                Text(verbatim: property.id.propertyName)
                    .foregroundStyle(Color.secondary)
                Spacer(minLength: 0)
                Text(verbatim: property.value.isEmpty ? "—" : property.value)
                    .foregroundStyle(.white)
                    .monospacedDigit()
                    .multilineTextAlignment(.trailing)
            }
            .padding(.vertical, 6)
            Divider()
        }
    }
}

#if os(macOS)
private struct ObjectRightClick: NSViewRepresentable {
    let action: () -> Void

    func makeNSView(context: Context) -> ClickView {
        ClickView()
    }

    func updateNSView(_ nsView: ClickView, context: Context) {
        nsView.action = action
    }

    final class ClickView: NSView {
        var action: (() -> Void)?

        // Leave ordinary clicks and text selection to the underlying label.
        override func hitTest(_ point: NSPoint) -> NSView? {
            guard NSApp.currentEvent?.type == .rightMouseDown else { return nil }
            return super.hitTest(point)
        }

        override func rightMouseDown(with event: NSEvent) {
            action?()
        }
    }
}
#endif
