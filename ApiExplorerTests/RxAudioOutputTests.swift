import AudioPackage
import Foundation
import Testing

struct RxAudioOutputTests {
    @Test func startsAndStopsAudioEngine() async throws {
        let output = RxAudioOutput()
        try await output.start()
        #expect(await output.active)
        try await Task.sleep(for: .milliseconds(500))
        await output.stop()
        #expect(await !output.active)
    }
}
