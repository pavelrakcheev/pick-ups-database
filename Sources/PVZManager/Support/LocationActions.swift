import Foundation

enum LocationActions {
    static func nextLegacyID(in locations: [PVZLocation]) -> Int {
        let used = Set(locations.map(\.legacyID))
        return (1...).first(where: { !used.contains($0) }) ?? 1
    }

    static func makeDuplicate(
        of source: PVZLocation,
        allLocations: [PVZLocation]
    ) -> PVZLocation {
        PVZLocation(
            legacyID: nextLegacyID(in: allLocations),
            city: source.city,
            name: "\(source.name) — копия",
            address: source.address,
            district: source.district,
            marketplaces: source.marketplaces,
            openingTime: source.openingTime,
            closingTime: source.closingTime,
            employeeCount: source.employeeCount
        )
    }
}
