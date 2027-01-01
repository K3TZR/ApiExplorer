import Foundation
import Observation
import ApiPackage
import AudioPackage

@MainActor
@Observable
final class AudioPlaybackController {
    private let api: ApiModel
    private let settings: PreferencesStore
    @ObservationIgnored private var daxPlaybackRequestId: UUID?
    private(set) var failedDaxChannel: Int?

    init(api: ApiModel, settings: PreferencesStore) {
        self.api = api
        self.settings = settings
    }

    func start() {
        updateDaxPlayback(settings.daxSelection)
        if settings.remoteRxAudioEnabled {
            setRemoteRxEnabled(true)
        }
    }

    func stop() async {
        updateDaxPlayback(.none)
        daxPlaybackRequestId = nil
        let output = api.streamModel?.rxAudioOutput
        api.streamModel?.rxAudioOutput = nil
        await output?.stop()
    }

    func updateDaxPlayback(_ selection: DaxChoice) {
        let requestId = UUID()
        daxPlaybackRequestId = requestId
        failedDaxChannel = nil
        guard let streamModel = api.streamModel else { return }

        if let playback = streamModel.daxRxPlayback {
            streamModel.daxRxPlayback = nil
            api.streamRemove(playback.streamId)
            Task { await playback.output.stop() }
        }

        let channel: Int? = switch selection {
        case .rx0: 1
        case .rx1: 2
        case .rx2: 3
        case .rx3: 4
        default: nil
        }
        guard let channel else { return }

        api.streamRequest(.daxRxAudioStream, daxChannel: channel) { [weak self, weak streamModel] _, reply in
            guard let self, let streamModel, api.streamModel === streamModel else { return }
            // The callback receives the full R<sequence>|<status>|<payload> reply.
            let fields = reply.split(separator: "|", omittingEmptySubsequences: false)
            guard fields.count >= 2, fields[1] == "0" else {
                if daxPlaybackRequestId == requestId { failedDaxChannel = channel }
                return
            }
            guard fields.count >= 3, let streamId = String(fields[2]).trimmed.streamId else {
                if daxPlaybackRequestId == requestId { failedDaxChannel = channel }
                appLog(.error, "Invalid stream ID for DAX channel \(channel): \(reply)")
                return
            }
            guard daxPlaybackRequestId == requestId else {
                api.streamRemove(streamId)
                return
            }

            let output = RxAudioOutput()
            streamModel.daxRxPlayback = (streamId, output)
            Task {
                do {
                    try await output.start()
                    if daxPlaybackRequestId != requestId || api.streamModel !== streamModel {
                        await output.stop()
                    }
                } catch {
                    if streamModel.daxRxPlayback?.output === output {
                        streamModel.daxRxPlayback = nil
                        if api.streamModel === streamModel {
                            api.streamRemove(streamId)
                        }
                        appLog(.error, "Unable to start DAX audio: \(error.localizedDescription)")
                    }
                }
            }
        }
    }

    func setRemoteRxEnabled(_ newValue: Bool) {
        if newValue {
            guard let streamModel = api.streamModel else {
                settings.remoteRxAudioEnabled = false
                appLog(.error, "Unable to start Rx audio: stream model is unavailable")
                return
            }
            let output = RxAudioOutput()
            streamModel.rxAudioOutput = output
            Task {
                do {
                    try await output.start()
                    guard settings.remoteRxAudioEnabled, streamModel.rxAudioOutput === output else {
                        await output.stop()
                        return
                    }
                    api.remoteRxAudioRequest(compressed: settings.remoteRxAudioCompressed)
                } catch {
                    if streamModel.rxAudioOutput === output {
                        streamModel.rxAudioOutput = nil
                        settings.remoteRxAudioEnabled = false
                        appLog(.error, "Unable to start Rx audio: \(error.localizedDescription)")
                    }
                }
            }
        } else {
            api.remoteRxAudioRemove()
            let output = api.streamModel?.rxAudioOutput
            api.streamModel?.rxAudioOutput = nil
            Task { await output?.stop() }
        }
    }
}
