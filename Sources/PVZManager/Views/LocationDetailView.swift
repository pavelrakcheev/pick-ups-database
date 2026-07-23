import SwiftUI

struct LocationDetailView: View {
    @Bindable var location: PVZLocation
    let allLocations: [PVZLocation]
    let cityNames: [String]

    private let marketplaceOptions = ["Wildberries", "Ozon", "Яндекс Маркет"]

    private var issues: [PVZValidationIssue] {
        PVZValidator.validate(location, allLocations: allLocations)
    }

    var body: some View {
        Form {
            Section("Основное") {
                LabeledContent("Номер") {
                    TextField("Номер", value: $location.legacyID, format: .number)
                        .frame(width: 100)
                        .multilineTextAlignment(.trailing)
                }
                issue(.legacyID)

                TextField("Название", text: $location.name)
                issue(.name)

                Picker("Город", selection: $location.city) {
                    ForEach(cityNames, id: \.self) { Text($0).tag($0) }
                }
                issue(.city)
            }

            Section("Адрес") {
                TextField("Адрес", text: $location.address)
                issue(.address)
                TextField("Район", text: $location.district)
            }

            Section("Маркетплейсы") {
                ForEach(marketplaceOptions, id: \.self) { marketplace in
                    Toggle(marketplace, isOn: marketplaceBinding(marketplace))
                }
            }

            Section("Режим работы") {
                HStack {
                    TextField("Открытие", text: $location.openingTime)
                    Text("—").foregroundStyle(.secondary)
                    TextField("Закрытие", text: $location.closingTime)
                }
                issue(.openingTime)
                issue(.closingTime)
            }

            Section("Штат") {
                Stepper(value: $location.employeeCount, in: 1...20) {
                    LabeledContent("Сотрудников в смене") {
                        Text(location.employeeCount, format: .number)
                            .monospacedDigit()
                    }
                }
                issue(.employeeCount)
            }

            if issues.isEmpty {
                Label("Данные заполнены корректно", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }
        }
        .formStyle(.grouped)
        .navigationTitle(location.name)
        .onChange(of: changeFingerprint) {
            location.touch()
        }
    }

    private var changeFingerprint: String {
        [
            String(location.legacyID), location.city, location.name, location.address,
            location.district, location.marketplaces.joined(separator: ","),
            location.openingTime, location.closingTime, String(location.employeeCount)
        ].joined(separator: "|")
    }

    @ViewBuilder
    private func issue(_ field: PVZField) -> some View {
        if let issue = issues.first(where: { $0.field == field }) {
            Text(issue.message)
                .font(.caption)
                .foregroundStyle(.red)
        }
    }

    private func marketplaceBinding(_ marketplace: String) -> Binding<Bool> {
        Binding(
            get: { location.marketplaces.contains(marketplace) },
            set: { enabled in
                if enabled {
                    if !location.marketplaces.contains(marketplace) {
                        location.marketplaces.append(marketplace)
                    }
                } else {
                    location.marketplaces.removeAll { $0 == marketplace }
                }
            }
        )
    }
}
