import Foundation
import SwiftData

@Model
final class PVZCity {
    @Attribute(.unique) var id: UUID
    @Attribute(.unique) var normalizedName: String
    var name: String
    var createdAt: Date

    init(id: UUID = UUID(), name: String, createdAt: Date = .now) {
        let cleanedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.id = id
        self.name = cleanedName
        normalizedName = Self.normalize(cleanedName)
        self.createdAt = createdAt
    }

    static func normalize(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
    }
}
