import Foundation
import Testing
@testable import ApiExplorer

@MainActor
private final class TestTokenStore: SmartlinkTokenStore {
    var token: String?
    var failWrites = false
    var failReads = false

    func read() throws -> String? {
        if failReads { throw TestError.readFailed }
        return token
    }
    func write(_ token: String?) throws {
        if failWrites { throw TestError.writeFailed }
        self.token = token
    }

    enum TestError: Error { case writeFailed, readFailed }
}

@MainActor
struct PreferencesStoreTests {
    @Test func clearDiscardsPendingRowsAndRefilterKeepsThemCleared() async throws {
        let name = "PreferencesStoreTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let settings = PreferencesStore(defaults, tokenStore: TestTokenStore())
        let messages = MessagesModel(settings)
        messages.start(false)
        messages.tcpProcessor("C|before", isInput: false)
        messages.clear()
        for index in 0..<100 {
            messages.tcpProcessor("C|\(index)", isInput: false)
        }
        messages.stop(false)
        messages.tcpProcessor("C|ignored", isInput: false)
        for _ in 0..<100 where messages.filteredMessages.count < 100 {
            try await Task.sleep(for: .milliseconds(10))
        }
        let expected = (0..<100).map { "C|\($0)" }
        #expect(messages.filteredMessages.map(\.text) == expected)
        messages.reFilter()
        settings.messageFilter = .includes
        settings.messageFilterText = "C|99"
        for _ in 0..<100 where messages.filteredMessages.count != 1 {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(messages.filteredMessages.map(\.text) == ["C|99"])
        settings.messageFilter = .all
        for _ in 0..<100 where messages.filteredMessages.count != 100 {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(messages.filteredMessages.map(\.text) == expected)
    }

    @Test func externalPreferencesChangesUpdateMessageFilteringRepeatedly() async throws {
        let suiteName = "PreferencesStoreTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let settings = PreferencesStore(defaults, tokenStore: TestTokenStore())
        let messages = MessagesModel(settings)
        messages.start(false)
        messages.tcpProcessor("C|alpha", isInput: false)
        messages.tcpProcessor("C|beta", isInput: false)
        for _ in 0..<100 {
            if messages.filteredMessages.count == 2 { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(messages.filteredMessages.count == 2)

        defaults.set("includes", forKey: SettingsKey.messageFilter.rawValue)
        defaults.set("alpha", forKey: SettingsKey.messageFilterText.rawValue)
        for _ in 0..<100 {
            if settings.messageFilterText == "alpha", messages.filteredMessages.count == 1 { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(messages.filteredMessages.map(\.text) == ["C|alpha"])

        defaults.set("beta", forKey: SettingsKey.messageFilterText.rawValue)
        for _ in 0..<100 {
            if messages.filteredMessages.map(\.text) == ["C|beta"] { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(messages.filteredMessages.map(\.text) == ["C|beta"])
    }

    @Test func tokenIsReadUpdatedAndDeletedThroughStore() async throws {
        let suiteName = "PreferencesStoreTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = TestTokenStore()
        store.token = "initial"

        let settings = PreferencesStore(defaults, tokenStore: store)
        #expect(await settings.loadSmartlinkRefreshToken() == "initial")
        await settings.saveSmartlinkRefreshToken("rotated")
        #expect(store.token == "rotated")
        #expect(defaults.object(forKey: "smartlinkRefreshToken") == nil)
        #expect(await PreferencesStore(defaults, tokenStore: store).loadSmartlinkRefreshToken() == "rotated")
        await settings.saveSmartlinkRefreshToken(nil)
        #expect(store.token == nil)
    }

    @Test func resetRestoresLiveAndPersistedDefaults() async throws {
        let suiteName = "PreferencesStoreTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = TestTokenStore()
        let settings = PreferencesStore(defaults, tokenStore: store)
        defaults.set(24, forKey: SettingsKey.fontSize.rawValue)
        settings.alertOnError = false
        settings.stationObjectFilters = []
        settings.stationName = "Changed"
        await settings.saveSmartlinkRefreshToken("secret")
        defaults.set("keep", forKey: "unrelatedPreference")
        defaults.set(0.6, forKey: SettingsKey.allRadioPaneFraction.rawValue)
        defaults.set(0.7, forKey: SettingsKey.objectsRadioPaneFraction.rawValue)

        try await settings.reset()

        #expect(defaults.integer(forKey: SettingsKey.fontSize.rawValue) == Preferences.fontSize)
        #expect(settings.alertOnError)
        #expect(settings.stationName == "ApiExplorer")
        #expect(settings.stationObjectFilters == Set([.panadapters, .waterfalls, .slices, .meters]))
        #expect(settings.smartlinkRefreshToken == nil)
        #expect(store.token == nil)
        #expect(defaults.string(forKey: "unrelatedPreference") == "keep")
        #expect(defaults.double(forKey: SettingsKey.allRadioPaneFraction.rawValue) == Preferences.allRadioPaneFraction)
        #expect(defaults.double(forKey: SettingsKey.objectsRadioPaneFraction.rawValue) == Preferences.objectsRadioPaneFraction)
        let restored = PreferencesStore(defaults, tokenStore: store)
        #expect(defaults.integer(forKey: SettingsKey.fontSize.rawValue) == Preferences.fontSize)
        #expect(restored.alertOnError)
        #expect(restored.stationName == "ApiExplorer")
        #expect(restored.stationObjectFilters == settings.stationObjectFilters)
        #expect(await restored.loadSmartlinkRefreshToken() == nil)
    }

    @Test func resetLeavesSettingsIntactWhenTokenDeletionFails() async throws {
        let suiteName = "PreferencesStoreTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = TestTokenStore()
        let settings = PreferencesStore(defaults, tokenStore: store)
        defaults.set(24, forKey: SettingsKey.fontSize.rawValue)
        await settings.saveSmartlinkRefreshToken("secret")
        store.failWrites = true

        await #expect(throws: (any Error).self) { try await settings.reset() }
        #expect(defaults.integer(forKey: SettingsKey.fontSize.rawValue) == 24)
        #expect(defaults.integer(forKey: "fontSize") == 24)
        #expect(settings.smartlinkRefreshToken == "secret")
        #expect(store.token == "secret")
    }

    @Test func typedFiltersRoundTripUsingExistingStringValues() throws {
        let suiteName = "PreferencesStoreTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = TestTokenStore()
        defaults.set(["amplifiers", "band settings", "unknown"], forKey: "radioObjectFilters")
        defaults.set(["slices", "streams", "unknown"], forKey: "stationObjectFilters")
        let settings = PreferencesStore(defaults, tokenStore: store)

        #expect(settings.radioObjectFilters == Set([.amplifiers, .bandSettings]))
        #expect(settings.stationObjectFilters == Set([.slices, .streams]))
        settings.radioObjectFilters.insert(.gps)
        settings.stationObjectFilters.insert(.meters)
        #expect(SelectionStorage.decodeFilters(RadioObjectFilter.self, from: defaults.data(forKey: "radioObjectFilters") ?? Data()) == Set([.amplifiers, .bandSettings, .gps]))
        #expect(SelectionStorage.decodeFilters(StationObjectFilter.self, from: defaults.data(forKey: "stationObjectFilters") ?? Data()) == Set([.slices, .streams, .meters]))
        let restored = PreferencesStore(defaults, tokenStore: store)
        #expect(restored.radioObjectFilters == settings.radioObjectFilters)
        #expect(restored.stationObjectFilters == settings.stationObjectFilters)
    }

    @Test func freshDefaultsAndScalarValuesRoundTrip() throws {
        let suiteName = "PreferencesStoreTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = TestTokenStore()
        let settings = PreferencesStore(defaults, tokenStore: store)

        #expect(settings.alertOnError && settings.alertOnWarning)
        #expect(settings.isGui && settings.localEnabled)
        #expect(!settings.clearOnSend && !defaults.bool(forKey: SettingsKey.showTimes.rawValue))
        #expect(settings.discoveryPort == 4992)
        #expect(defaults.integer(forKey: SettingsKey.fontSize.rawValue) == Preferences.fontSize)
        #expect(settings.mtuValue == 1250)
        #expect(settings.commandsArray.isEmpty)
        #expect(settings.stationName == "ApiExplorer")
        #expect(settings.viewMode == .all)
        #expect(settings.defaultGui == nil)

        settings.alertOnError = false
        defaults.set(18, forKey: SettingsKey.fontSize.rawValue)
        settings.commandsArray = ["one", "two"]
        settings.stationName = "Station"
        settings.viewMode = .objects
        let restored = PreferencesStore(defaults, tokenStore: store)
        #expect(!restored.alertOnError)
        #expect(defaults.integer(forKey: SettingsKey.fontSize.rawValue) == 18)
        #expect(restored.commandsArray == ["one", "two"])
        #expect(restored.stationName == "Station")
        #expect(restored.viewMode == .objects)
    }

    @Test func reloadAppliesExternalChangesWithoutRewritingStoredValues() throws {
        let name = "PreferencesStoreTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let settings = PreferencesStore(defaults, tokenStore: TestTokenStore())
        settings.viewMode = .objects
        settings.stationName = "Previous"
        defaults.set("unknown", forKey: SettingsKey.viewMode.rawValue)
        defaults.removeObject(forKey: SettingsKey.stationName.rawValue)
        defaults.set(["one", "two"], forKey: SettingsKey.commandsArray.rawValue)

        settings.reloadChangedPreferences()

        #expect(settings.viewMode == .all)
        #expect(settings.stationName == "ApiExplorer")
        #expect(settings.commandsArray == ["one", "two"])
        let persisted = defaults.persistentDomain(forName: name)
        #expect(persisted?[SettingsKey.viewMode.rawValue] as? String == "unknown")
        #expect(persisted?[SettingsKey.stationName.rawValue] == nil)
    }

    @Test func invalidEnumsAndCorruptSelectionsFallBackSafely() throws {
        let suiteName = "PreferencesStoreTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        for key in ["daxSelection", "discoveryDisplayType", "messageFilter", "viewMode"] {
            defaults.set("invalid", forKey: key)
        }
        defaults.set(Data("invalid json".utf8), forKey: "defaultGui")
        let settings = PreferencesStore(defaults, tokenStore: TestTokenStore())

        #expect(settings.daxSelection == .none)
        #expect(settings.discoveryDisplayType == .vitaHeaderView)
        #expect(settings.messageFilter == .all)
        #expect(settings.viewMode == .all)
        #expect(settings.defaultGui == nil)
        #expect(defaults.data(forKey: "defaultGui") == Data("invalid json".utf8))
    }

    @Test func tokenReadFailureDoesNotModifyStore() async throws {
        let suiteName = "PreferencesStoreTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = TestTokenStore()
        store.token = "saved"
        store.failReads = true

        #expect(await PreferencesStore(defaults, tokenStore: store).loadSmartlinkRefreshToken() == nil)
        #expect(store.token == "saved")
        store.failReads = false
        #expect(await PreferencesStore(defaults, tokenStore: store).loadSmartlinkRefreshToken() == "saved")
    }

    @Test func failedCodableEncodingLeavesStoredValueUnchanged() throws {
        struct BrokenValue: Codable {
            init() {}
            init(from decoder: Decoder) throws {}
            func encode(to encoder: Encoder) throws { throw Failure.encoding }
            enum Failure: Error { case encoding }
        }
        let suiteName = "PreferencesStoreTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let original = Data("existing".utf8)
        defaults.set(original, forKey: "value")

        defaults.setStruct(BrokenValue(), forKey: "value")

        #expect(defaults.data(forKey: "value") == original)
        #expect(defaults.getStruct(forKey: "missing", as: BrokenValue.self) == nil)
    }

    @Test func stationFilterDefaultsIncludeSlicesAndMeters() throws {
        let suiteName = "PreferencesStoreTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let settings = PreferencesStore(defaults, tokenStore: TestTokenStore())

        #expect(settings.stationObjectFilters == Set([
            StationObjectFilter.panadapters,
            StationObjectFilter.waterfalls,
            StationObjectFilter.slices,
            StationObjectFilter.meters,
        ]))
    }

    @Test func legacyStationFilterIsMigratedWithoutChangingOtherSelections() throws {
        let suiteName = "PreferencesStoreTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        defaults.set(["slicesMeters", "streams"], forKey: "stationObjectFilters")

        let settings = PreferencesStore(defaults, tokenStore: TestTokenStore())
        let expected: Set<StationObjectFilter> = [.slices, .meters, .streams]

        #expect(settings.stationObjectFilters == expected)
        #expect(SelectionStorage.decodeFilters(StationObjectFilter.self, from: defaults.data(forKey: "stationObjectFilters") ?? Data()) == expected)
        #expect(PreferencesStore(defaults, tokenStore: TestTokenStore()).stationObjectFilters == expected)
    }

    @Test func emptyStationFilterSelectionIsPreserved() throws {
        let suiteName = "PreferencesStoreTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        defaults.set([String](), forKey: "stationObjectFilters")

        #expect(PreferencesStore(defaults, tokenStore: TestTokenStore()).stationObjectFilters.isEmpty)
    }
}
