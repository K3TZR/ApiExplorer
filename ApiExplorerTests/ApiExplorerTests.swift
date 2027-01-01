//
//  ApiExplorerTests.swift
//  ApiExplorerTests
//
//  Created by Douglas Adams on 2/21/25.
//

import Foundation
import Testing
@testable import ApiExplorer

@MainActor
struct ApiExplorerTests {
    @Test func pingSummaryDistinguishesMissingRepliesFromZeroLatency() {
        let timeout = PingService.summary("host", minimum: nil, maximum: nil, average: nil)
        #expect(timeout == "Ping host: No replies")
        let measured = PingService.summary("host", minimum: 0, maximum: 0.003, average: 0.0015)
        #expect(measured == "Ping host:  Min = 0.000, Max = 3.000, Avg = 1.500 (ms)")
    }

    @Test func disconnectedAudioChangesOnlyUpdatePreferences() throws {
        let suite = "AudioSettings.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let settings = PreferencesStore(defaults)
        let model = ViewModel(settings)
        model.daxSelectionChanged(.none, .rx1)
        model.remoteRxAudioEnabledButtonChanged(true)
        #expect(settings.daxSelection == .rx1)
        #expect(settings.remoteRxAudioEnabled)
        #expect(model.failedDaxChannel == nil)
        #expect(model.api.streamModel?.rxAudioOutput == nil)
        #expect(model.api.streamModel?.daxRxPlayback == nil)
    }

    private func expectMessages(_ model: MessagesModel, _ expected: [String]) async throws {
        let deadline = ContinuousClock.now + .seconds(2)
        while model.filteredMessages.map(\.text) != expected && ContinuousClock.now < deadline {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(model.filteredMessages.map(\.text) == expected)
    }

    @Test func filtersRestoreHistoryAndExportOnlyVisibleMessages() async throws {
        let suite = "FilterTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let settings = PreferencesStore(defaults)
        settings.ignoreGps = true
        let model = MessagesModel(settings)
        model.start(false)
        model.tcpProcessor("C1|ping", isInput: false)
        model.tcpProcessor("R1|0|", isInput: true)
        model.tcpProcessor("S0|gps fix", isInput: true)
        model.tcpProcessor("C2|mapping", isInput: false)
        try await expectMessages(model, ["C2|mapping"])
        #expect(model.formattedMessagesText().hasSuffix(" C2|mapping"))
        #expect(!model.formattedMessagesText().contains("C1|ping"))

        settings.showPings = true
        settings.showReplies = true
        settings.ignoreGps = false
        try await expectMessages(model, ["C1|ping", "R1|0|", "S0|gps fix", "C2|mapping"])
        settings.messageFilter = .includes
        settings.messageFilterText = "GPS"
        try await expectMessages(model, ["S0|gps fix"])
        model.clear()
        settings.messageFilter = .all
        model.tcpProcessor("C3|new", isInput: false)
        try await expectMessages(model, ["C3|new"])
    }

    @Test func historyLimitIncludesHiddenLinesAndPreservesOrder() async throws {
        let suite = "HistoryTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let settings = PreferencesStore(defaults)
        let model = MessagesModel(settings, historyLimit: 3)
        model.start(false)
        for index in 1...100 {
            model.tcpProcessor("S0|\(index)", isInput: true)
        }
        try await expectMessages(model, ["S0|98", "S0|99", "S0|100"])
        model.tcpProcessor("C1|ping", isInput: false)
        try await expectMessages(model, ["S0|99", "S0|100"])
        model.stop(false)
        model.tcpProcessor("ignored", isInput: true)
        settings.showPings = true
        try await expectMessages(model, ["S0|99", "S0|100", "C1|ping"])
        model.start(true)
        model.tcpProcessor("pending", isInput: true)
        model.stop(true)
        model.start(false)
        model.tcpProcessor("fresh", isInput: true)
        try await expectMessages(model, ["fresh"])
    }


    @Test func initializationRepairsInvalidClientID() async throws {
        let suite = "ClientIDTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let settings = PreferencesStore(defaults)
        settings.localEnabled = false
        settings.smartlinkEnabled = false
        settings.guiClientId = "invalid"
        await ViewModel(settings).initialize()
        #expect(UUID(uuidString: settings.guiClientId) != nil)
        #expect(PreferencesStore(defaults).guiClientId == settings.guiClientId)
    }
}
