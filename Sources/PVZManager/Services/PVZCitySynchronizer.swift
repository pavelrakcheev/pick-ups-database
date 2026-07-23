import SwiftData

enum PVZCitySynchronizer {
    @MainActor
    static func ensureCities(
        for locations: [PVZLocation],
        existingCities: [PVZCity],
        context: ModelContext
    ) throws {
        var knownNames = Set(existingCities.map(\.normalizedName))
        for cityName in Set(locations.map(\.city)).sorted() {
            let normalizedName = PVZCity.normalize(cityName)
            guard !normalizedName.isEmpty, knownNames.insert(normalizedName).inserted else { continue }
            context.insert(PVZCity(name: cityName))
        }
        if context.hasChanges {
            try context.save()
        }
    }
}
