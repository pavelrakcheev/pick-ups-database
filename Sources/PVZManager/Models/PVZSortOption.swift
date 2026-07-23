import Foundation

enum PVZSortOption: String, CaseIterable, Identifiable {
    case alphabetical
    case district
    case marketplace

    var id: Self { self }

    var title: String {
        switch self {
        case .alphabetical: "По алфавиту"
        case .district: "По району"
        case .marketplace: "По маркетплейсу"
        }
    }
}
