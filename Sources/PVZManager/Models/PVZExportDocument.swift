import Foundation

struct PVZExportDocument: Codable, Sendable {
    let schemaVersion: Int
    let exportedAt: Date
    let cities: [String: [PVZExportLocation]]
}

struct PVZExportLocation: Codable, Sendable {
    let legacyID: Int
    let name: String
    let address: String
    let district: String
    let marketplaces: [String]
    let openingTime: String
    let closingTime: String
    let employeeCount: Int

    init(
        legacyID: Int,
        name: String,
        address: String,
        district: String,
        marketplaces: [String],
        openingTime: String,
        closingTime: String,
        employeeCount: Int
    ) {
        self.legacyID = legacyID
        self.name = name
        self.address = address
        self.district = district
        self.marketplaces = marketplaces
        self.openingTime = openingTime
        self.closingTime = closingTime
        self.employeeCount = employeeCount
    }

    init(location: PVZLocation) {
        legacyID = location.legacyID
        name = location.name
        address = location.address
        district = location.district
        marketplaces = location.marketplaces.sorted()
        openingTime = location.openingTime
        closingTime = location.closingTime
        employeeCount = location.employeeCount
    }

    func makeLocation(city: String) -> PVZLocation {
        PVZLocation(
            legacyID: legacyID,
            city: city,
            name: name,
            address: address,
            district: district,
            marketplaces: marketplaces,
            openingTime: openingTime,
            closingTime: closingTime,
            employeeCount: employeeCount
        )
    }
}
