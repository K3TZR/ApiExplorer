import ApiPackage
import Foundation
import Testing

@Suite(.serialized)
@MainActor
struct RadioIntegrationTests {
    @Test func discoversAndConnectsToLocalRadio() async throws {
        try await verifyConnection(isGui: false)
    }

    @Test func connectsAsGuiClient() async throws {
        try await verifyConnection(isGui: true)
    }

    private func verifyConnection(isGui: Bool) async throws {
        let api = ApiModel()
        let listener = ListenerLocal(api, port: 4992)
        api.listenerLocal = listener

        do {
            try await listener.start(port: 4992)
            for _ in 0..<100 {
                if api.radios.contains(where: { $0.packet.source == .local }) { break }
                try await Task.sleep(for: .milliseconds(100))
            }

            let radio = try #require(
                api.radios.first(where: { $0.packet.source == .local }),
                "No local radio was discovered within 10 seconds on UDP port 4992."
            )
            let selection = PickerSelection(radio.id, "ApiExplorer Tests")
            let clientID = UUID()
            api.activeSelection = selection
            try await api.connect(
                selection: selection,
                isGui: isGui,
                programName: "ApiExplorer Tests",
                mtuValue: 1250,
                guiClientId: clientID
            )
            #expect(api.connectionHandle != nil, "The radio did not provide a connection handle.")

            if isGui {
                for _ in 0..<100 {
                    if radio.guiClients.contains(where: { $0.clientId == clientID }) { break }
                    try await Task.sleep(for: .milliseconds(100))
                }
                #expect(
                    radio.guiClients.contains(where: { $0.clientId == clientID }),
                    "The radio did not report the test client as a GUI client within 10 seconds."
                )
            }
        } catch {
            await api.disconnect()
            await listener.stop()
            throw error
        }

        await api.disconnect()
        await listener.stop()
    }
}
