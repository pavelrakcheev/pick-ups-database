import Testing
@testable import PVZManager

struct LocationActionsTests {
    @Test func nextLegacyIdentifierUsesFirstGap() {
        let locations = [makeLocation(legacyID: 1), makeLocation(legacyID: 3)]

        #expect(LocationActions.nextLegacyID(in: locations) == 2)
    }

    @Test func duplicateCopiesBusinessFieldsAndUsesFreshIdentity() {
        let original = makeLocation(legacyID: 7)

        let copy = LocationActions.makeDuplicate(of: original, allLocations: [original])

        #expect(copy.id != original.id)
        #expect(copy.legacyID == 1)
        #expect(copy.name == "Тестовый пункт — копия")
        #expect(copy.address == original.address)
        #expect(copy.marketplaces == original.marketplaces)
    }

    private func makeLocation(legacyID: Int) -> PVZLocation {
        PVZLocation(
            legacyID: legacyID,
            city: "Тестовый город",
            name: "Тестовый пункт",
            address: "Тестовая улица, 1",
            district: "Тестовый район",
            marketplaces: ["Wildberries"],
            openingTime: "10:00",
            closingTime: "22:00",
            employeeCount: 1
        )
    }
}
