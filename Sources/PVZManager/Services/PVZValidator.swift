import Foundation

enum PVZField: String, Hashable, Sendable {
    case legacyID
    case city
    case name
    case address
    case openingTime
    case closingTime
    case employeeCount
}

struct PVZValidationIssue: Identifiable, Hashable, Sendable {
    let field: PVZField
    let message: String
    var id: String { "\(field.rawValue):\(message)" }
}

enum PVZValidator {
    static func validate(
        _ location: PVZLocation,
        allLocations: [PVZLocation]
    ) -> [PVZValidationIssue] {
        var issues: [PVZValidationIssue] = []

        if location.legacyID < 1 {
            issues.append(.init(field: .legacyID, message: "Номер должен быть больше нуля."))
        }
        if allLocations.contains(where: { $0.id != location.id && $0.legacyID == location.legacyID }) {
            issues.append(.init(field: .legacyID, message: "Этот номер уже используется."))
        }
        if location.city.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            issues.append(.init(field: .city, message: "Укажите город."))
        }
        if location.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            issues.append(.init(field: .name, message: "Укажите название."))
        }
        if location.address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            issues.append(.init(field: .address, message: "Укажите адрес."))
        }
        if location.employeeCount < 1 {
            issues.append(.init(field: .employeeCount, message: "Нужен хотя бы один сотрудник."))
        }

        let opening = minutes(from: location.openingTime)
        let closing = minutes(from: location.closingTime)
        if opening == nil {
            issues.append(.init(field: .openingTime, message: "Используйте формат ЧЧ:ММ."))
        }
        if closing == nil {
            issues.append(.init(field: .closingTime, message: "Используйте формат ЧЧ:ММ."))
        } else if let opening, let closing, closing <= opening {
            issues.append(.init(field: .closingTime, message: "Закрытие должно быть позже открытия."))
        }

        return issues
    }

    private static func minutes(from value: String) -> Int? {
        let parts = value.split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count == 2,
              parts[0].count == 2,
              parts[1].count == 2,
              let hours = Int(parts[0]),
              let minutes = Int(parts[1]),
              (0...23).contains(hours),
              (0...59).contains(minutes)
        else { return nil }
        return hours * 60 + minutes
    }
}
