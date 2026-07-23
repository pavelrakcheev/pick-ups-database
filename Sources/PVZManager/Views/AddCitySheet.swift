import SwiftUI

struct AddCitySheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""

    let existingCities: [PVZCity]
    let onAdd: (String) -> Void

    private var cleanedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var isDuplicate: Bool {
        let normalizedName = PVZCity.normalize(cleanedName)
        return existingCities.contains { $0.normalizedName == normalizedName }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Новый город")
                .font(.title2.bold())

            TextField("Название города", text: $name)
                .textFieldStyle(.roundedBorder)
                .onSubmit(addCity)

            if isDuplicate {
                Label("Такой город уже есть в списке", systemImage: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(.orange)
            }

            HStack {
                Spacer()
                Button("Отмена", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Добавить", action: addCity)
                    .buttonStyle(.glassProminent)
                    .keyboardShortcut(.defaultAction)
                    .disabled(cleanedName.isEmpty || isDuplicate)
            }
        }
        .padding(24)
        .frame(width: 380)
    }

    private func addCity() {
        guard !cleanedName.isEmpty, !isDuplicate else { return }
        onAdd(cleanedName)
        dismiss()
    }
}
