import ApiPackage
import Foundation
import Testing
@testable import ApiExplorer

@MainActor
struct RadioSelectionTests {
    @Test func connectionLifecycleRejectsOverlapAndRecovers() async throws {
        let suite = "LifecycleTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let settings = PreferencesStore(defaults)
        settings.remoteRxAudioEnabled = false
        settings.daxSelection = .none
        let model = ViewModel(settings)
        let selection = PickerSelection("radio", "station")

        model.runConnection(selection) {
            // Simulate a transport that returns success despite cancellation.
            model.startButtonTapped()
            #expect(model.connectionState == .disconnecting)
            model.startButtonTapped()
        }
        #expect(model.connectionState == .connecting)
        model.runConnection(PickerSelection("other", "")) {
            Issue.record("Overlapping connection started")
        }
        #expect(model.api.activeSelection == selection)
        await model.connectionTask?.value
        #expect(model.connectionState == .disconnected)
        #expect(model.api.activeSelection == nil)
        #expect(model.activeSheet == nil)

        model.runConnection(selection) { throw ApiError.connection }
        await model.connectionTask?.value
        #expect(model.connectionState == .disconnected)
        #expect(model.api.activeSelection == nil)

        model.runConnection(selection) {}
        await model.connectionTask?.value
        #expect(model.isConnected)
        model.startButtonTapped()
        model.startButtonTapped()
        #expect(model.connectionState == .disconnecting)
        await model.connectionTask?.value
        #expect(model.connectionState == .disconnected)
        #expect(model.api.activeSelection == nil)
        #expect(model.connectionTask == nil)
    }

    @Test func clearingLocalGuiDefaultOpensPickerWithoutAlert() throws {
        let suiteName = "RadioSelectionTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let settings = PreferencesStore(defaults)
        settings.isGui = true
        settings.useDefaultEnabled = true
        settings.localEnabled = true
        settings.smartlinkEnabled = false
        let viewModel = ViewModel(settings)
        var packet = Packet(.local, [])
        packet.serial = "radio"
        packet.publicIp = "192.0.2.1"
        viewModel.api.radios = [Radio(packet, [], nil)]
        settings.defaultGui = PickerSelection(packet.id, "Old station")

        viewModel.pickerDefaultButtonTapped(PickerSelection(packet.id, "New station"))

        #expect(settings.defaultGui == nil)
        #expect(PreferencesStore(defaults).defaultGui == nil)
        viewModel.startButtonTapped()
        #expect(viewModel.activeSheet == .picker)
        #expect(viewModel.alertInfo == nil)
        #expect(viewModel.api.activeSelection == nil)
    }

    @Test func unavailableDefaultOpensRadioPicker() throws {
        let suiteName = "RadioSelectionTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let settings = PreferencesStore(defaults)
        settings.isGui = true
        settings.useDefaultEnabled = true
        settings.localEnabled = true
        settings.defaultGui = PickerSelection("saved-radio|old-address", "Test")
        let viewModel = ViewModel(settings)
        var packet = Packet(.local, [])
        packet.serial = "saved-radio"
        packet.publicIp = "192.0.2.1"
        viewModel.api.radios = [Radio(packet, [], nil)]

        viewModel.startButtonTapped()

        #expect(viewModel.activeSheet == .picker)
        #expect(viewModel.alertInfo == nil)
        #expect(settings.defaultGui?.radioId == "saved-radio|old-address")
        #expect(viewModel.api.activeSelection == nil)
    }

    @Test func smartlinkOnlyDoesNotUseLocalDefault() throws {
        let suiteName = "RadioSelectionTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let settings = PreferencesStore(defaults)
        settings.isGui = true
        settings.useDefaultEnabled = true
        settings.smartlinkEnabled = true
        settings.localEnabled = false
        settings.directEnabled = false
        settings.defaultGui = PickerSelection("local|192.0.2.1", "Test")
        let viewModel = ViewModel(settings)

        viewModel.startButtonTapped()

        #expect(viewModel.alertInfo?.title == "No SmartLink Default")
        viewModel.activeSheet = nil
        viewModel.sheetDidDismiss()
        #expect(viewModel.activeSheet == .picker)
        #expect(viewModel.api.activeSelection == nil)
    }

    @Test func smartlinkOnlyUsesSmartlinkDefault() throws {
        let suiteName = "RadioSelectionTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let settings = PreferencesStore(defaults)
        settings.isGui = true
        settings.useDefaultEnabled = true
        settings.localEnabled = false
        settings.directEnabled = false
        settings.smartlinkEnabled = true
        settings.defaultGui = PickerSelection("local|192.0.2.1", "Test")
        settings.defaultSmartlinkGui = PickerSelection("remote|198.51.100.1", "Test")
        let viewModel = ViewModel(settings)

        viewModel.startButtonTapped()

        #expect(viewModel.alertInfo?.title == "Radio Not Found")
        #expect(viewModel.alertInfo?.message.contains("remote|198.51.100.1") == true)
    }

    @Test func defaultsAreSavedSeparatelyForEachDiscoverySource() throws {
        let suiteName = "RadioSelectionTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let settings = PreferencesStore(defaults)
        settings.isGui = true
        let viewModel = ViewModel(settings)
        var local = Packet(.local, [])
        local.serial = "radio"
        local.publicIp = "192.0.2.1"
        var smartlink = Packet(.smartlink, [])
        smartlink.serial = "radio"
        smartlink.publicIp = "198.51.100.1"
        viewModel.api.radios = [Radio(local, [], nil), Radio(smartlink, [], nil)]
        let localSelection = PickerSelection(local.id, "Test")
        let smartlinkSelection = PickerSelection(smartlink.id, "Test")

        viewModel.pickerDefaultButtonTapped(localSelection)
        viewModel.pickerDefaultButtonTapped(smartlinkSelection)

        let restored = PreferencesStore(defaults)
        #expect(restored.defaultGui == localSelection)
        #expect(restored.defaultSmartlinkGui == smartlinkSelection)
    }

    @Test func selectingSmartlinkDisablesLocal() throws {
        let suiteName = "RadioSelectionTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let settings = PreferencesStore(defaults)
        settings.localEnabled = true
        settings.smartlinkLoginRequired = true
        let viewModel = ViewModel(settings)
        var packet = Packet(.local, [])
        packet.serial = "local"
        viewModel.api.radios = [Radio(packet, [], nil)]

        viewModel.smartlinkButtonChanged(true)

        #expect(settings.smartlinkEnabled)
        #expect(!settings.localEnabled)
        #expect(viewModel.api.radios.isEmpty)
    }

    @Test func selectingLocalDisablesSmartlink() throws {
        let suiteName = "RadioSelectionTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let settings = PreferencesStore(defaults)
        settings.smartlinkEnabled = true
        settings.localEnabled = false
        let viewModel = ViewModel(settings)
        var packet = Packet(.smartlink, [])
        packet.serial = "remote"
        viewModel.api.radios = [Radio(packet, [], nil)]

        viewModel.localButtonChanged(true)

        #expect(settings.localEnabled)
        #expect(!settings.smartlinkEnabled)
        #expect(viewModel.api.radios.isEmpty)
    }

    @Test func warningAppearsBeforeReturningToPicker() throws {
        let suiteName = "RadioSelectionTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let viewModel = ViewModel(PreferencesStore(defaults))
        viewModel.activeSheet = .picker

        viewModel.showLogAlert(AlertInfo("Warning", "Unknown property"))
        #expect(viewModel.activeSheet == nil)
        viewModel.sheetDidDismiss()
        #expect(viewModel.activeSheet == .alert)
        #expect(viewModel.alertInfo?.message == "Unknown property")
        viewModel.activeSheet = nil
        viewModel.sheetDidDismiss()
        #expect(viewModel.activeSheet == .picker)
    }
}
