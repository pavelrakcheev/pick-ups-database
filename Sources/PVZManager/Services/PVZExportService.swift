import Foundation

enum PVZExportService {
    static func makeData(
        cities: [String],
        locations: [PVZLocation],
        exportedAt: Date = .now
    ) throws -> Data {
        var grouped = Dictionary(grouping: locations, by: \.city)
            .mapValues { cityLocations in
                cityLocations
                    .sorted {
                        if $0.legacyID == $1.legacyID { return $0.name < $1.name }
                        return $0.legacyID < $1.legacyID
                    }
                    .map(PVZExportLocation.init)
            }

        for city in cities {
            if grouped[city] == nil {
                grouped[city] = []
            }
        }

        let document = PVZExportDocument(
            schemaVersion: 2,
            exportedAt: exportedAt,
            cities: grouped
        )
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return try encoder.encode(document)
    }
}
