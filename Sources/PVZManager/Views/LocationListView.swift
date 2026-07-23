import SwiftUI

struct LocationListView: View {
    let locations: [PVZLocation]
    @Binding var selection: UUID?
    let searchText: String

    var body: some View {
        List(selection: $selection) {
            ForEach(locations) { location in
                VStack(alignment: .leading, spacing: 3) {
                    Text(location.name)
                        .fontWeight(.medium)
                        .lineLimit(1)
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
        .navigationTitle("Пункты выдачи")
    }
}
