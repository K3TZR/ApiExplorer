import Foundation
import Observation
import SwiftyPing

@MainActor
@Observable
final class PingService {
    private(set) var result = ""
    @ObservationIgnored private var current: SwiftyPing?
    private let queue = DispatchQueue(label: "ApiExplorer.Ping")

    func ping(_ address: String) {
        current?.stopPinging()
        current = nil
        result = ""
        do {
            let pinger = try SwiftyPing(host: address, configuration: PingConfiguration(interval: 0.5, with: 5), queue: queue)
            current = pinger
            pinger.targetCount = 5
            pinger.finished = { [weak self, weak pinger] response in
                let summary = Self.summary(address, minimum: response.roundtrip?.minimum,
                                           maximum: response.roundtrip?.maximum, average: response.roundtrip?.average)
                Task { @MainActor in
                    guard let self, let pinger, self.current === pinger else { return }
                    self.result = summary
                    self.current = nil
                }
            }
            try pinger.startPinging()
        } catch {
            current = nil
            result = "Ping \(address) failed: \(error.localizedDescription)"
        }
    }

    nonisolated static func summary(_ address: String, minimum: Double?, maximum: Double?, average: Double?) -> String {
        guard let minimum, let maximum, let average else { return "Ping \(address): No replies" }
        func milliseconds(_ seconds: Double) -> String {
            String(format: "%.3f", seconds * 1_000)
        }
        return "Ping \(address):  Min = \(milliseconds(minimum)), Max = \(milliseconds(maximum)), Avg = \(milliseconds(average)) (ms)"
    }
}
