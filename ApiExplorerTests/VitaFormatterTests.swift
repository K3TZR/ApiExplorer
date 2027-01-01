import Foundation
import Testing
@testable import ApiExplorer

struct VitaFormatterTests {
    @Test func shortDiscoveryPacketsPreserveAvailableBytes() {
        for length in 0...33 {
            let data = Data(repeating: 0x41, count: length)
            let header = VitaFormatter.header(data).joined(separator: " ").split(separator: " ")
            let payload = VitaFormatter.payload(data, utf8: false).joined(separator: " ").split(separator: " ")
            #expect(header.count == min(length, 28))
            #expect(payload.count == max(0, length - 28))
            #expect(VitaFormatter.payload(data, utf8: true).joined() == String(repeating: "A", count: payload.count))
            if length <= 28 {
                #expect(VitaFormatter.payloadProperties(data).isEmpty)
            }
        }

        let packet = Data(repeating: 0, count: 28) + Data("name=Radio".utf8)
        #expect(VitaFormatter.payloadProperties(packet).first?.value == "Radio")
    }

    @Test func hexRowsAlignWithPacketOffsets() {
        let packet = Data(0...48)
        #expect(VitaFormatter.header(packet) == [
            "00 01 02 03 04 05 06 07 08 09 0A 0B 0C 0D 0E 0F",
            "10 11 12 13 14 15 16 17 18 19 1A 1B"
        ])
        #expect(VitaFormatter.payload(packet, utf8: false) == [
            String(repeating: " ", count: 36) + "1C 1D 1E 1F",
            "20 21 22 23 24 25 26 27 28 29 2A 2B 2C 2D 2E 2F",
            "30"
        ])
    }

    @Test func textRowsPreserveUnicodeAndRejectInvalidUTF8() {
        let header = Data(repeating: 0, count: 28)
        let packet = header + Data("abc📻0123456789abcdefé".utf8)
        #expect(VitaFormatter.payload(packet, utf8: true) == ["abc📻", "0123456789abcdef", "é"])
        #expect(VitaFormatter.payload(header + Data([0xFF]), utf8: true).isEmpty)
    }

    @Test func propertiesStopAtFirstNullByte() {
        let packet = Data(repeating: 0, count: 28) + Data("name=Radio id=42\0 extra=ignored".utf8)
        let properties = VitaFormatter.payloadProperties(packet)
        #expect(properties.map(\.key) == ["name", "id"])
        #expect(properties.map(\.value) == ["Radio", "42"])
    }

    @Test func exportPreservesSectionSpacingAndEncoding() {
        let packet = Data(repeating: 0, count: 28) + Data("hello".utf8)
        let prefix = "--- Header ---\n" + VitaFormatter.header(packet).joined(separator: "\n") + "\n\n --- Payload ---\n"
        #expect(VitaFormatter.export(packet, utf8: true) == prefix + "hell\no")
        #expect(VitaFormatter.export(packet, utf8: false) == prefix + String(repeating: " ", count: 36) + "68 65 6C 6C\n6F")
    }
}
