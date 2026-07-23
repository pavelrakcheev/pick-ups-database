import Foundation
import Testing
@testable import PVZManager

struct PVZExportTests {
    @Test func exportIsVersionedAndKeepsEmptyCities() throws {
        let location = makeLocation()
        let exportedAt = Date(timeIntervalSince1970: 1_800_000_000)

        let data = try PVZExportService.makeData(
            cities: ["Тверь", "Калуга"],
            locations: [location],
            exportedAt: exportedAt
        )
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let document = try decoder.decode(PVZExportDocument.self, from: data)

        #expect(document.schemaVersion == 3)
        #expect(document.exportedAt == exportedAt)
        #expect(document.cities["Тверь"]?.count == 1)
        #expect(document.cities["Калуга"]?.isEmpty == true)
    }

    @Test func exportContainsOnlyPortableBusinessFields() throws {
        let location = makeLocation()

        let data = try PVZExportService.makeData(
            cities: [location.city],
            locations: [location],
            exportedAt: .distantPast
        )
        let json = try #require(String(data: data, encoding: .utf8))

        #expect(json.contains("\n"))
        #expect(!json.contains("\"legacyID\""))
        #expect(json.contains("\"marketplaces\""))
        #expect(!json.contains("createdAt"))
        #expect(!json.contains(location.id.uuidString))
    }

    private func makeLocation() -> PVZLocation {
        PVZLocation(
            legacyID: 1,
            city: "Тверь",
            name: "Центральный пункт",
            address: "Центральная улица, 1",
            district: "Центральный",
            marketplaces: ["Wildberries"],
            openingTime: "10:00",
            closingTime: "22:00",
            employeeCount: 1
        )
    }
}
