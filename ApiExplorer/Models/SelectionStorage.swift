import Foundation
import ApiPackage

/// Encodes filter sets and saved radio selections as data suitable for AppStorage.
enum SelectionStorage {
    static func encodeFilters<Filter: RawRepresentable>(_ filters: Set<Filter>) -> Data where Filter.RawValue == String {
        // Encoding an array of strings cannot fail.
        (try? JSONEncoder().encode(filters.map(\.rawValue).sorted())) ?? Data()
    }

    static func decodeFilters<Filter: RawRepresentable & Hashable>(
        _ type: Filter.Type, from data: Data
    ) -> Set<Filter>? where Filter.RawValue == String {
        guard let strings = try? JSONDecoder().decode([String].self, from: data) else { return nil }
        return Set(strings.compactMap(Filter.init(rawValue:)))
    }

    static func readFilters<Filter: RawRepresentable & Hashable>(
        _ type: Filter.Type, from defaults: UserDefaults, key: String
    ) -> Set<Filter> where Filter.RawValue == String {
        if let data = defaults.data(forKey: key) {
            return decodeFilters(type, from: data) ?? []
        }
        var values = defaults.stringArray(forKey: key) ?? []
        if type == StationObjectFilter.self, values.contains("slicesMeters") {
            values.removeAll { $0 == "slicesMeters" }
            values.append(contentsOf: [StationObjectFilter.slices.rawValue, StationObjectFilter.meters.rawValue])
        }
        let filters = Set(values.compactMap(Filter.init(rawValue:)))
        defaults.set(encodeFilters(filters), forKey: key)
        return filters
    }

    static func encodeSelection(_ selection: PickerSelection) throws -> Data {
        try JSONEncoder().encode(selection)
    }

    static func decodeSelection(from data: Data) -> PickerSelection? {
        try? JSONDecoder().decode(PickerSelection.self, from: data)
    }

    static func readSelection(from defaults: UserDefaults, key: String) -> PickerSelection? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return decodeSelection(from: data)
    }

    static func writeSelection(_ selection: PickerSelection?, to defaults: UserDefaults, key: String) {
        guard let selection else {
            defaults.removeObject(forKey: key)
            return
        }
        if let data = try? encodeSelection(selection) {
            defaults.set(data, forKey: key)
        }
    }
}
