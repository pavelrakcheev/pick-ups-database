import Testing
@testable import PVZManager

struct PVZValidationTests {
    @Test func validLocationHasNoIssues() {
        let location = makeLocation()

        #expect(PVZValidator.validate(location, allLocations: [location]).isEmpty)
    }

    @Test func requiredFieldsAndEmployeeCountAreValidated() {
        let location = makeLocation(
            city: " ",
            name: "",
            address: "  ",
            employeeCount: 0
        )

        let fields = Set(PVZValidator.validate(location, allLocations: [location]).map(\.field))

        #expect(fields.contains(.city))
        #expect(fields.contains(.name))
        #expect(fields.contains(.address))
        #expect(fields.contains(.employeeCount))
    }

    @Test func workHoursMustBeValidAndOrdered() {
        let malformed = makeLocation(openingTime: "25:00", closingTime: "22:00")
        let reversed = makeLocation(openingTime: "22:00", closingTime: "10:00")

        #expect(PVZValidator.validate(malformed, allLocations: [malformed]).contains { $0.field == .openingTime })
        #expect(PVZValidator.validate(reversed, allLocations: [reversed]).contains { $0.field == .closingTime })
    }

    @Test func duplicateLegacyIdentifierIsRejected() {
        let first = makeLocation(legacyID: 7)
        let second = makeLocation(legacyID: 7)

        let issues = PVZValidator.validate(first, allLocations: [first, second])

        #expect(issues.contains { $0.field == .legacyID })
    }

    private func makeLocation(
        legacyID: Int = 7,
        city: String = "Тестовый город",
        name: String = "Тестовый пункт",
        address: String = "Тестовая улица, 1",
        openingTime: String = "10:00",
        closingTime: String = "22:00",
        employeeCount: Int = 1
    ) -> PVZLocation {
        PVZLocation(
            legacyID: legacyID,
            city: city,
            name: name,
            address: address,
            district: "Центральный",
            marketplaces: ["Wildberries", "Яндекс Маркет"],
            openingTime: openingTime,
            closingTime: closingTime,
            employeeCount: employeeCount
        )
    }
}
