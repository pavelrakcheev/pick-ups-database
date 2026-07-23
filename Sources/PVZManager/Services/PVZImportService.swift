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
        case duplicateLocationID(Int)
        case invalidLocation(String, String)

        var errorDescription: String? {
            switch self {
            case .unsupportedSchema(let version):
                "Версия файла \(version) не поддерживается."
            case .emptyCityName:
                "В файле найден город без названия."
            case .duplicateCity(let city):
                "Город «\(city)» встречается в файле несколько раз."
            case .duplicateLocationID(let identifier):
                "Номер ПВЗ №\(identifier) встречается в файле несколько раз."
            case .invalidLocation(let name, let message):
                "ПВЗ «\(name)»: \(message)"
            }
        }
    }

    static func parse(data: Data) throws -> PVZImportPayload {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let document = try decoder.decode(PVZExportDocument.self, from: data)

        guard (1...2).contains(document.schemaVersion) else {
            throw ImportError.unsupportedSchema(document.schemaVersion)
        }

        var normalizedCities = Set<String>()
        var usedIdentifiers = Set<Int>()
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
                guard usedIdentifiers.insert(record.legacyID).inserted else {
                    throw ImportError.duplicateLocationID(record.legacyID)
                }

                let location = record.makeLocation(city: city)
                if let issue = PVZValidator.validate(location, allLocations: locations + [location]).first {
                    throw ImportError.invalidLocation(location.name, issue.message)
                }
                locations.append(location)
            }
        }

        return PVZImportPayload(cityNames: cityNames, locations: locations)
    }
}
