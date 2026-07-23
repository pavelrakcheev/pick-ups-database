import Foundation
import Testing
@testable import PVZManager

struct PVZExcelExportTests {
    @Test func exportCreatesAValidWorkbookPackage() throws {
        let data = try PVZExcelExportService.makeData(locations: [makeLocation()])
        let entries = try storedZIPEntries(in: data)

        #expect(data.starts(with: [0x50, 0x4b, 0x03, 0x04]))
        #expect(entries.keys.contains("[Content_Types].xml"))
        #expect(entries.keys.contains("xl/workbook.xml"))
        #expect(entries.keys.contains("xl/worksheets/sheet1.xml"))
        #expect(entries.keys.contains("xl/styles.xml"))
    }

    @Test func worksheetContainsAllBusinessFieldsAndSpreadsheetFeatures() throws {
        let data = try PVZExcelExportService.makeData(locations: [makeLocation()])
        let entries = try storedZIPEntries(in: data)
        let worksheetData = try #require(entries["xl/worksheets/sheet1.xml"])
        let worksheet = try #require(String(data: worksheetData, encoding: .utf8))

        #expect(worksheet.contains("Город"))
        #expect(worksheet.contains("Пункт &amp; тест"))
        #expect(worksheet.contains("Wildberries, Яндекс Маркет"))
        #expect(worksheet.contains("<v>2</v>"))
        #expect(worksheet.contains("state=\"frozen\""))
        #expect(worksheet.contains("<autoFilter ref=\"A1:H2\"/>"))
        #expect(!worksheet.contains("legacyID"))
    }

    private func makeLocation() -> PVZLocation {
        PVZLocation(
            legacyID: 17,
            city: "Тестовый город",
            name: "Пункт & тест",
            address: "Тестовая улица, 1",
            district: "Центральный",
            marketplaces: ["Яндекс Маркет", "Wildberries"],
            openingTime: "10:00",
            closingTime: "22:00",
            employeeCount: 2
        )
    }

    private func storedZIPEntries(in data: Data) throws -> [String: Data] {
        var entries: [String: Data] = [:]
        var offset = 0
        while offset + 30 <= data.count, try data.uint32(at: offset) == 0x04034b50 {
            let compressedSize = Int(try data.uint32(at: offset + 18))
            let nameLength = Int(try data.uint16(at: offset + 26))
            let extraLength = Int(try data.uint16(at: offset + 28))
            let nameStart = offset + 30
            let dataStart = nameStart + nameLength + extraLength
            let dataEnd = dataStart + compressedSize
            guard dataEnd <= data.count else { throw ZIPTestError.invalidArchive }

            let nameData = data[nameStart..<(nameStart + nameLength)]
            guard let name = String(data: nameData, encoding: .utf8) else {
                throw ZIPTestError.invalidArchive
            }
            entries[name] = Data(data[dataStart..<dataEnd])
            offset = dataEnd
        }
        return entries
    }
}

private enum ZIPTestError: Error {
    case invalidArchive
}

private extension Data {
    func uint16(at offset: Int) throws -> UInt16 {
        guard offset + 2 <= count else { throw ZIPTestError.invalidArchive }
        return UInt16(self[offset]) | UInt16(self[offset + 1]) << 8
    }

    func uint32(at offset: Int) throws -> UInt32 {
        guard offset + 4 <= count else { throw ZIPTestError.invalidArchive }
        return UInt32(self[offset])
            | UInt32(self[offset + 1]) << 8
            | UInt32(self[offset + 2]) << 16
            | UInt32(self[offset + 3]) << 24
    }
}
