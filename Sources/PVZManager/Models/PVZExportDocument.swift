import Foundation

struct PVZExportDocument: Codable, Sendable {
    let schemaVersion: Int
    let exportedAt: Date
    let cities: [String: [PVZExportLocation]]
}

struct PVZExportLocation: Codable, Sendable {
    let legacyID: Int?
    let name: String
    let address: String
    let district: String
    let marketplaces: [String]
    let openingTime: String
    let closingTime: String
    let employeeCount: Int

    init(
        legacyID: Int? = nil,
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
        legacyID = nil
        name = location.name
        address = location.address
        district = location.district
        marketplaces = location.marketplaces.sorted()
        openingTime = location.openingTime
        closingTime = location.closingTime
        employeeCount = location.employeeCount
    }

    func makeLocation(city: String, internalID: Int) -> PVZLocation {
        PVZLocation(
            legacyID: internalID,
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

    private enum CodingKeys: String, CodingKey {
        case legacyID
        case name
        case address
        case district
        case marketplaces
        case openingTime
        case closingTime
        case employeeCount
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        legacyID = try container.decodeIfPresent(Int.self, forKey: .legacyID)
        name = try container.decode(String.self, forKey: .name)
        address = try container.decode(String.self, forKey: .address)
        district = try container.decode(String.self, forKey: .district)
        marketplaces = try container.decode([String].self, forKey: .marketplaces)
        openingTime = try container.decode(String.self, forKey: .openingTime)
        closingTime = try container.decode(String.self, forKey: .closingTime)
        employeeCount = try container.decode(Int.self, forKey: .employeeCount)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(legacyID, forKey: .legacyID)
        try container.encode(name, forKey: .name)
        try container.encode(address, forKey: .address)
        try container.encode(district, forKey: .district)
        try container.encode(marketplaces, forKey: .marketplaces)
        try container.encode(openingTime, forKey: .openingTime)
        try container.encode(closingTime, forKey: .closingTime)
        try container.encode(employeeCount, forKey: .employeeCount)
    }
}
