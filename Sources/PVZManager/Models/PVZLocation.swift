import Foundation
import SwiftData

@Model
final class PVZLocation {
    @Attribute(.unique) var id: UUID
    // Retained internally so databases created by version 1.0 migrate without data loss.
    var legacyID: Int
    var city: String
    var name: String
    var address: String
    var district: String
    var marketplaces: [String]
    var openingTime: String
    var closingTime: String
    var employeeCount: Int
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        legacyID: Int,
        city: String,
        name: String,
        address: String,
        district: String,
        marketplaces: [String],
        openingTime: String,
        closingTime: String,
        employeeCount: Int,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.legacyID = legacyID
        self.city = city
        self.name = name
        self.address = address
        self.district = district
        self.marketplaces = marketplaces
        self.openingTime = openingTime
        self.closingTime = closingTime
        self.employeeCount = employeeCount
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

extension PVZLocation {
    var scheduleText: String { "\(openingTime)–\(closingTime)" }

    func touch() {
        updatedAt = .now
    }
}
