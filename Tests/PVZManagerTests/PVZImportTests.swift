import Foundation
import Testing
@testable import PVZManager

struct PVZImportTests {
    @Test func exportedFileRoundTripsCitiesAndLocations() throws {
        let location = makeLocation()
        let data = try PVZExportService.makeData(
            cities: ["Тверь", "Калуга"],
            locations: [location],
            exportedAt: .distantPast
        )

        let payload = try PVZImportService.parse(data: data)

        #expect(payload.cityNames == ["Калуга", "Тверь"])
        #expect(payload.locations.count == 1)
        #expect(payload.locations.first?.city == "Тверь")
        #expect(payload.locations.first?.name == location.name)
    }

    @Test func schemaVersionOneRemainsImportable() throws {
        let json = """
        {
          "schemaVersion": 1,
          "exportedAt": "2026-07-23T10:00:00Z",
          "cities": {
            "Калуга": []
          }
        }
        """

        let payload = try PVZImportService.parse(data: Data(json.utf8))

        #expect(payload.cityNames == ["Калуга"])
        #expect(payload.locations.isEmpty)
    }

    @Test func duplicateLegacyIdentifiersAreReassignedInternally() throws {
        let json = """
        {
          "schemaVersion": 2,
          "exportedAt": "2026-07-23T10:00:00Z",
          "cities": {
            "Калуга": [{
              "legacyID": 7,
              "name": "Первый пункт",
              "address": "Тестовая улица, 1",
              "district": "",
              "marketplaces": [],
              "openingTime": "09:00",
              "closingTime": "21:00",
              "employeeCount": 1
            }],
            "Тверь": [{
              "legacyID": 7,
              "name": "Второй пункт",
              "address": "Тестовая улица, 2",
              "district": "",
              "marketplaces": [],
              "openingTime": "10:00",
              "closingTime": "22:00",
              "employeeCount": 1
            }]
          }
        }
        """

        let payload = try PVZImportService.parse(data: Data(json.utf8))
        let internalIdentifiers = Set(payload.locations.map(\.legacyID))

        #expect(payload.locations.count == 2)
        #expect(internalIdentifiers.count == 2)
    }

    private func makeLocation() -> PVZLocation {
        PVZLocation(
            legacyID: 7,
            city: "Тверь",
            name: "Центральный пункт",
            address: "Центральная улица, 1",
            district: "Центральный",
            marketplaces: ["Wildberries", "Ozon"],
            openingTime: "10:00",
            closingTime: "22:00",
            employeeCount: 2
        )
    }
}
