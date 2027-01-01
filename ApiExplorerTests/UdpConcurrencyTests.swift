import ApiPackage
import Foundation
import Testing

@MainActor
private final class PacketRecorder: StreamProcessor {
    var streamIDs: [UInt32] = []

    func streamProcessor(_ vita: Vita) async {
        streamIDs.append(vita.streamId)
    }
}

@MainActor
struct UdpConcurrencyTests {
    @Test func meterPacketKeepsFirstReadingAndScalesSignedValues() async {
        let api = ApiModel()
        let level = ApiPackage.Meter(257)
        level.units = "dbm"
        let voltage = ApiPackage.Meter(2)
        voltage.units = "volts"
        api.meters = [level, voltage]
        var packet = Vita(type: .txAudio, streamId: 1)
        packet.payloadData = [1, 1, 0xff, 0x80, 1, 1, 0, 0, 0, 2, 2, 0, 0]
        packet.payloadSize = packet.payloadData.count
        await MeterStream(1, apiModel: api).streamProcessor(packet)
        #expect(level.value == -1)
        #expect(voltage.value == 2)
    }

    @Test func loopbackDeliveryAndReconnect() async throws {
        let udp = Udp(receivePort: 23000)
        let recorder = PacketRecorder()
        udp.setDelegate(recorder)
        var packet = Packet(.local, [])
        packet.publicIp = "127.0.0.1"
        defer { udp.unbind() }

        func sendPacket(_ id: UInt32) throws {
            var vita = Vita(type: .txAudio, streamId: id)
            vita.packetSize = MemoryLayout<Vita.VitaHeader>.size
            let data = try #require(Vita.encodeAsData(vita, sequenceNumber: 0))
            udp.send(data)
        }

        func waitForPackets(_ count: Int) async throws {
            for _ in 0..<100 {
                if recorder.streamIDs.count >= count { return }
                try await Task.sleep(for: .milliseconds(10))
            }
        }

        _ = try udp.bind(packet)
        try sendPacket(1)
        try await waitForPackets(1)
        #expect(recorder.streamIDs == [1])

        udp.unbind()
        _ = try udp.bind(packet)
        udp.send(Data([0, 1, 2]))
        try sendPacket(2)
        try sendPacket(3)
        try await waitForPackets(3)
        #expect(recorder.streamIDs == [1, 2, 3])
    }
}
