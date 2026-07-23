import Foundation

enum AppLocalization {
    static var displayName: String {
        Locale.preferredLanguages.first?.hasPrefix("ru") == true
            ? "База данных ПВЗ"
            : "Pick-ups database"
    }
}
