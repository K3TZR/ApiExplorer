import ApiPackage
import Foundation

/// Formats discovery packets with a 28-byte VITA header.
nonisolated enum VitaFormatter {
    private static let headerSize = 28
    private static let rowWidth = 16
    private static let headerRemainder = headerSize % rowWidth

    static func header(_ data: Data) -> [String] {
        hexRows(data.prefix(headerSize))
    }

    static func payload(_ data: Data, utf8: Bool) -> [String] {
        let bytes = data.dropFirst(headerSize)
        guard utf8 else { return hexRows(bytes, startingColumn: headerRemainder) }
        guard let text = String(data: bytes, encoding: .utf8) else { return [] }

        // Preserve complete characters when wrapping the text representation.
        var remaining = text[...]
        var width = rowWidth - headerRemainder
        var rows = [String]()
        while !remaining.isEmpty {
            let row = remaining.prefix(width)
            rows.append(String(row))
            remaining = remaining[row.endIndex...]
            width = rowWidth
        }
        return rows
    }

    static func export(_ data: Data, utf8: Bool) -> String {
        let headerText = header(data).joined(separator: "\n")
        let payloadText = payload(data, utf8: utf8).joined(separator: "\n")
        return "--- Header ---\n\(headerText)\n\n --- Payload ---\n\(payloadText)"
    }

    static func payloadProperties(_ data: Data) -> KeyValuesArrayIndexed {
        let bytes = data.dropFirst(headerSize).prefix { $0 != 0 }
        guard !bytes.isEmpty else { return [] }
        return String(decoding: bytes, as: UTF8.self).keyValuesArrayIndexed()
    }

    private static func hexRows(_ bytes: Data, startingColumn: Int = 0) -> [String] {
        var remaining = bytes
        var column = startingColumn
        var rows = [String]()
        while !remaining.isEmpty {
            let row = remaining.prefix(rowWidth - column)
            let padding = String(repeating: " ", count: column * 3)
            rows.append(padding + row.map { String(format: "%02X", $0) }.joined(separator: " "))
            remaining = remaining.dropFirst(row.count)
            column = 0
        }
        return rows
    }
}
