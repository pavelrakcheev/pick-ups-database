import Foundation

struct PVZLocationFilter {
    var district = ""
    var marketplaces: Set<String> = []

    var isActive: Bool {
        !district.isEmpty || !marketplaces.isEmpty
    }

    func matches(_ location: PVZLocation) -> Bool {
        let matchesDistrict = district.isEmpty || location.district == district
        let matchesMarketplace = marketplaces.isEmpty
            || !marketplaces.isDisjoint(with: location.marketplaces)
        return matchesDistrict && matchesMarketplace
    }

    mutating func selectAllMarketplaces(from availableMarketplaces: [String]) {
        marketplaces = Set(availableMarketplaces)
    }

    mutating func clearMarketplaces() {
        marketplaces.removeAll()
    }

    mutating func reset() {
        district = ""
        marketplaces.removeAll()
    }
}
