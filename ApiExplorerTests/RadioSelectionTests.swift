import ApiPackage
import Foundation
import Testing
@testable import ApiExplorer

@MainActor
struct RadioSelectionTests {
    @Test func unavailableDefaultOpensRadioPicker() throws {
        let suiteName = "RadioSelectionTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let settings = SettingsModel(defaults)
        settings.isGui = true
        settings.useDefaultEnabled = true
        settings.defaultGui = PickerSelection("saved-radio|old-address", "Test")
        let viewModel = ViewModel(settings)
        var packet = Packet(.local, [])
        packet.serial = "saved-radio"
        packet.publicIp = "192.0.2.1"
        viewModel.api.radios = [Radio(packet, [], nil)]

        viewModel.startButtonTapped()

        #expect(viewModel.activeSheet == .alert)
        #expect(viewModel.alertInfo?.title == "Radio Not Found")
        viewModel.activeSheet = nil
        viewModel.sheetDidDismiss()
        #expect(viewModel.activeSheet == .picker)
        #expect(viewModel.api.activeSelection == nil)
    }

    @Test func warningAppearsBeforeReturningToPicker() throws {
        let suiteName = "RadioSelectionTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let viewModel = ViewModel(SettingsModel(defaults))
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
