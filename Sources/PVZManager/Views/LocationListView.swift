import SwiftUI

struct LocationListView: View {
    let locations: [PVZLocation]
    @Binding var selection: UUID?
    @Binding var searchText: String

    var body: some View {
        List(selection: $selection) {
            ForEach(locations) { location in
                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text(location.name)
                            .fontWeight(.medium)
                            .lineLimit(1)
                        Spacer()
                        Text("№\(location.legacyID)")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    Text(location.address)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .padding(.vertical, 3)
                .tag(location.id)
            }
        }
        .overlay {
            if locations.isEmpty {
                if searchText.isEmpty {
                    ContentUnavailableView(
                        "Пунктов пока нет",
                        systemImage: "shippingbox",
                        description: Text("Создайте первый ПВЗ или импортируйте JSON-файл")
                    )
                } else {
                    ContentUnavailableView.search(text: searchText)
                }
            }
        }
        .searchable(text: $searchText, placement: .toolbar, prompt: "Название, адрес или район")
        .navigationTitle("Пункты выдачи")
    }
}
