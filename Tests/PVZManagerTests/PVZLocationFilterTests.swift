import Testing
@testable import PVZManager

struct PVZLocationFilterTests {
    @Test func emptyFilterShowsEveryLocation() {
        let filter = PVZLocationFilter()

        #expect(filter.matches(makeLocation(district: "Центральный", marketplaces: [])))
        #expect(filter.matches(makeLocation(district: "Южный", marketplaces: ["Ozon"])))
        #expect(!filter.isActive)
    }

    @Test func districtAndMarketplaceFiltersWorkTogether() {
        let filter = PVZLocationFilter(
            district: "Центральный",
            marketplaces: ["Ozon", "Wildberries"]
        )

        #expect(filter.matches(makeLocation(district: "Центральный", marketplaces: ["Ozon"])))
        #expect(filter.matches(makeLocation(district: "Центральный", marketplaces: ["Wildberries"])))
        #expect(!filter.matches(makeLocation(district: "Южный", marketplaces: ["Ozon"])))
        #expect(!filter.matches(makeLocation(district: "Центральный", marketplaces: ["Яндекс Маркет"])))
        #expect(filter.isActive)
    }

    @Test func marketplaceSelectionCanBeSelectedAndCleared() {
        var filter = PVZLocationFilter()

        filter.selectAllMarketplaces(from: ["Ozon", "Wildberries", "Яндекс Маркет"])
        #expect(filter.marketplaces == ["Ozon", "Wildberries", "Яндекс Маркет"])

        filter.clearMarketplaces()
        #expect(filter.marketplaces.isEmpty)
    }

    @Test func resetRestoresTheDefaultFilterState() {
        var filter = PVZLocationFilter(
            district: "Центральный",
            marketplaces: ["Ozon"]
        )

        filter.reset()

        #expect(filter.district.isEmpty)
        #expect(filter.marketplaces.isEmpty)
        #expect(!filter.isActive)
    }

    private func makeLocation(district: String, marketplaces: [String]) -> PVZLocation {
        PVZLocation(
            legacyID: 1,
            city: "Тестовый город",
            name: "Тестовый пункт",
            address: "Тестовая улица, 1",
            district: district,
            marketplaces: marketplaces,
            openingTime: "10:00",
            closingTime: "22:00",
            employeeCount: 1
        )
    }
}
