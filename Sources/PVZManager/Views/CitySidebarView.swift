import SwiftUI

struct CitySidebarView: View {
    @Binding var selection: String
    let locations: [PVZLocation]
    let cities: [PVZCity]
    let onAddCity: () -> Void

    var body: some View {
        List(selection: $selection) {
            sidebarRow(
                title: CityFilter.all,
                count: locations.count
            )
            .tag(CityFilter.all)

            Section("Города") {
                ForEach(cities) { city in
                    sidebarRow(
                        title: city.name,
                        count: locations.filter { $0.city == city.name }.count
                    )
                    .tag(city.name)
                }
            }
        }
        .listStyle(.sidebar)
        .safeAreaInset(edge: .bottom) {
            VStack(alignment: .leading, spacing: 8) {
                Button(action: onAddCity) {
                    Label("Добавить город", systemImage: "plus")
                }
                .buttonStyle(.plain)

                Text("Локальная база • \(locations.count) ПВЗ")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func sidebarRow(title: String, count: Int) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(count, format: .number)
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
        }
    }
}
