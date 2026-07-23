import Foundation

enum PVZExcelExportService {
    static func makeData(locations: [PVZLocation]) throws -> Data {
        let sortedLocations = locations.sorted {
            let cityComparison = $0.city.localizedStandardCompare($1.city)
            if cityComparison == .orderedSame {
                return $0.name.localizedStandardCompare($1.name) == .orderedAscending
            }
            return cityComparison == .orderedAscending
        }

        let entries = [
            archiveEntry("[Content_Types].xml", contentTypesXML),
            archiveEntry("_rels/.rels", rootRelationshipsXML),
            archiveEntry("xl/workbook.xml", workbookXML),
            archiveEntry("xl/_rels/workbook.xml.rels", workbookRelationshipsXML),
            archiveEntry("xl/styles.xml", stylesXML),
            archiveEntry("xl/worksheets/sheet1.xml", worksheetXML(locations: sortedLocations))
        ]
        return try ZIPArchiveWriter.makeArchive(entries: entries)
    }

    private static func archiveEntry(_ path: String, _ contents: String) -> ZIPArchiveWriter.Entry {
        ZIPArchiveWriter.Entry(path: path, data: Data(contents.utf8))
    }

    private static func worksheetXML(locations: [PVZLocation]) -> String {
        let headers = [
            "Город", "Название", "Адрес", "Район", "Маркетплейсы",
            "Начало работы", "Окончание работы", "Сотрудников в смене"
        ]
        let headerCells = headers.enumerated().map { index, value in
            textCell(column: index, row: 1, value: value, style: 1)
        }.joined()

        let bodyRows = locations.enumerated().map { index, location in
            let row = index + 2
            let values = [
                location.city,
                location.name,
                location.address,
                location.district,
                location.marketplaces.sorted().joined(separator: ", "),
                location.openingTime,
                location.closingTime
            ]
            let textCells = values.enumerated().map { column, value in
                textCell(column: column, row: row, value: value, style: 0)
            }.joined()
            return "<row r=\"\(row)\">\(textCells)<c r=\"H\(row)\" s=\"2\"><v>\(location.employeeCount)</v></c></row>"
        }.joined()

        let lastRow = max(1, locations.count + 1)
        return xmlHeader + """
        <worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
          <dimension ref="A1:H\(lastRow)"/>
          <sheetViews><sheetView workbookViewId="0"><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews>
          <sheetFormatPr defaultRowHeight="15"/>
          <cols>
            <col min="1" max="1" width="18" customWidth="1"/>
            <col min="2" max="2" width="28" customWidth="1"/>
            <col min="3" max="3" width="34" customWidth="1"/>
            <col min="4" max="4" width="22" customWidth="1"/>
            <col min="5" max="5" width="34" customWidth="1"/>
            <col min="6" max="7" width="18" customWidth="1"/>
            <col min="8" max="8" width="22" customWidth="1"/>
          </cols>
          <sheetData><row r="1" ht="22" customHeight="1">\(headerCells)</row>\(bodyRows)</sheetData>
          <autoFilter ref="A1:H\(lastRow)"/>
        </worksheet>
        """
    }

    private static func textCell(column: Int, row: Int, value: String, style: Int) -> String {
        let reference = "\(columnName(column))\(row)"
        return "<c r=\"\(reference)\" s=\"\(style)\" t=\"inlineStr\"><is><t xml:space=\"preserve\">\(escapeXML(value))</t></is></c>"
    }

    private static func columnName(_ zeroBasedIndex: Int) -> String {
        String(UnicodeScalar(65 + zeroBasedIndex)!)
    }

    private static func escapeXML(_ value: String) -> String {
        value
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "'", with: "&apos;")
    }

    private static let xmlHeader = "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"

    private static let contentTypesXML = xmlHeader + """
    <Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
      <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
      <Default Extension="xml" ContentType="application/xml"/>
      <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
      <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
      <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
    </Types>
    """

    private static let rootRelationshipsXML = xmlHeader + """
    <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
      <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
    </Relationships>
    """

    private static let workbookXML = xmlHeader + """
    <workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
      <sheets><sheet name="ПВЗ" sheetId="1" r:id="rId1"/></sheets>
    </workbook>
    """

    private static let workbookRelationshipsXML = xmlHeader + """
    <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
      <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
      <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
    </Relationships>
    """

    private static let stylesXML = xmlHeader + """
    <styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
      <fonts count="2">
        <font><sz val="11"/><name val="Aptos"/><family val="2"/></font>
        <font><b/><color rgb="FFFFFFFF"/><sz val="11"/><name val="Aptos Display"/><family val="2"/></font>
      </fonts>
      <fills count="3">
        <fill><patternFill patternType="none"/></fill>
        <fill><patternFill patternType="gray125"/></fill>
        <fill><patternFill patternType="solid"><fgColor rgb="FF1F4E78"/><bgColor indexed="64"/></patternFill></fill>
      </fills>
      <borders count="2">
        <border><left/><right/><top/><bottom/><diagonal/></border>
        <border><left style="thin"><color rgb="FFD9E2F3"/></left><right style="thin"><color rgb="FFD9E2F3"/></right><top style="thin"><color rgb="FFD9E2F3"/></top><bottom style="thin"><color rgb="FFD9E2F3"/></bottom><diagonal/></border>
      </borders>
      <cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>
      <cellXfs count="3">
        <xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0" applyAlignment="1"><alignment vertical="center"/></xf>
        <xf numFmtId="0" fontId="1" fillId="2" borderId="1" xfId="0" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
        <xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
      </cellXfs>
      <cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>
    </styleSheet>
    """
}
