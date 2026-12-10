import Foundation
import Testing
@testable import ApiExplorer

@MainActor
struct SmartlinkRecoveryTests {
    @Test func missingListenerDoesNotCrashLogin() async throws {
        let suiteName = "SmartlinkRecoveryTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let settings = PreferencesStore(defaults)
        settings.smartlinkEnabled = true
        let viewModel = ViewModel(settings)

        viewModel.smartlinkLoginButtonTapped("test", "test")
        for _ in 0..<100 {
            if viewModel.alertInfo != nil { break }
            try await Task.sleep(for: .milliseconds(10))
        }

        #expect(!settings.smartlinkEnabled)
        #expect(viewModel.alertInfo?.title == "SmartLink Login Failed")
    }
}
