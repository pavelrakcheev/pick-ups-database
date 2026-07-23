import Foundation

enum LocationActions {
    static func nextLegacyID(in locations: [PVZLocation]) -> Int {
        let used = Set(locations.map(\.legacyID))
        return (1...).first(where: { !used.contains($0) }) ?? 1
    }
}
