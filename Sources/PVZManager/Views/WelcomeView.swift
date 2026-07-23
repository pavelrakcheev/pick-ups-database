import SwiftUI

struct WelcomeView: View {
    let hasCities: Bool
    let onAddCity: () -> Void
    let onAddLocation: () -> Void
    let onImport: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("Пустая локальная база", systemImage: "shippingbox.and.arrow.backward")
        } description: {
            Text("Создайте города и пункты выдачи с нуля либо восстановите всю структуру из JSON-файла.")
        } actions: {
            HStack {
                Button(action: onImport) {
                    Label("Импортировать JSON", systemImage: "square.and.arrow.down")
                }
                .buttonStyle(.borderedProminent)

                if hasCities {
                    Button("Добавить ПВЗ", action: onAddLocation)
                } else {
                    Button("Создать город", action: onAddCity)
                }
            }
        }
    }
}
