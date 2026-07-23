import Foundation

struct PVZImportPayload {
    let cityNames: [String]
    let locations: [PVZLocation]
}

enum PVZImportService {
    enum ImportError: LocalizedError {
        case unsupportedSchema(Int)
        case emptyCityName
        case duplicateCity(String)
        case invalidLocation(String, String)

        var errorDescription: String? {
            switch self {
            case .unsupportedSchema(let version):
                "Версия файла \(version) не поддерживается."
            case .emptyCityName:
                "В файле найден город без названия."
            case .duplicateCity(let city):
                "Город «\(city)» встречается в файле несколько раз."
            case .invalidLocation(let name, let message):
                "ПВЗ «\(name)»: \(message)"
            }
        }
    }

    static func parse(data: Data) throws -> PVZImportPayload {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let document = try decoder.decode(PVZExportDocument.self, from: data)

        guard (1...3).contains(document.schemaVersion) else {
            throw ImportError.unsupportedSchema(document.schemaVersion)
        }

        var normalizedCities = Set<String>()
        var usedInternalIdentifiers = Set<Int>()
        var cityNames: [String] = []
        var locations: [PVZLocation] = []

        for rawCity in document.cities.keys.sorted() {
            let city = rawCity.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !city.isEmpty else { throw ImportError.emptyCityName }

            let normalized = PVZCity.normalize(city)
            guard normalizedCities.insert(normalized).inserted else {
                throw ImportError.duplicateCity(city)
            }
            cityNames.append(city)

            for record in document.cities[rawCity, default: []] {
                let internalID: Int
                if let legacyID = record.legacyID,
                   legacyID > 0,
                   usedInternalIdentifiers.insert(legacyID).inserted {
                    internalID = legacyID
                } else {
                    internalID = (1...).first { !usedInternalIdentifiers.contains($0) } ?? 1
                    usedInternalIdentifiers.insert(internalID)
                }

                let location = record.makeLocation(city: city, internalID: internalID)
                if let issue = PVZValidator.validate(location, allLocations: locations + [location]).first {
                    throw ImportError.invalidLocation(location.name, issue.message)
                }
                locations.append(location)
            }
        }

        return PVZImportPayload(cityNames: cityNames, locations: locations)
    }
}
