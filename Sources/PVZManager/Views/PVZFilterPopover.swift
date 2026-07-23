import SwiftUI

struct PVZFilterPopover: View {
    let configuration: ContentToolbarConfiguration

    private var hasActiveFilters: Bool {
        !configuration.selectedDistrict.wrappedValue.isEmpty
            || !configuration.selectedMarketplaces.wrappedValue.isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Сортировка и фильтры")
                .font(.headline)

            Picker("Сортировка", selection: configuration.sortOption) {
                ForEach(PVZSortOption.allCases) { option in
                    Text(option.title).tag(option)
                }
            }

            Picker("Район", selection: configuration.selectedDistrict) {
                Text("Все районы").tag("")
                ForEach(configuration.districts, id: \.self) { district in
                    Text(district).tag(district)
                }
            }
            .disabled(configuration.districts.isEmpty)

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                Text("Маркетплейсы")
                    .font(.headline)

                ForEach(configuration.marketplaces, id: \.self) { marketplace in
                    Toggle(marketplace, isOn: marketplaceBinding(marketplace))
                }
            }

            HStack {
                Button("Выбрать все", action: selectAllMarketplaces)
                    .disabled(
                        configuration.marketplaces.isEmpty
                            || configuration.selectedMarketplaces.wrappedValue
                                == Set(configuration.marketplaces)
                    )

                Button("Снять выбор", action: clearMarketplaces)
                    .disabled(configuration.selectedMarketplaces.wrappedValue.isEmpty)
            }

            Divider()

            HStack {
                Button(
                    "Сбросить все",
                    systemImage: "arrow.counterclockwise",
                    action: configuration.onResetFilters
                )
                .disabled(
                    !hasActiveFilters
                        && configuration.sortOption.wrappedValue == .alphabetical
                )

                Spacer()

                Button("Готово") {
                    configuration.isFilterPopoverPresented.wrappedValue = false
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(16)
        .frame(width: 340)
    }

    private func marketplaceBinding(_ marketplace: String) -> Binding<Bool> {
        Binding(
            get: { configuration.selectedMarketplaces.wrappedValue.contains(marketplace) },
            set: { isSelected in
                if isSelected {
                    configuration.selectedMarketplaces.wrappedValue.insert(marketplace)
                } else {
                    configuration.selectedMarketplaces.wrappedValue.remove(marketplace)
                }
            }
        )
    }

    private func selectAllMarketplaces() {
        var filter = currentFilter
        filter.selectAllMarketplaces(from: configuration.marketplaces)
        apply(filter)
    }

    private func clearMarketplaces() {
        var filter = currentFilter
        filter.clearMarketplaces()
        apply(filter)
    }

    private var currentFilter: PVZLocationFilter {
        PVZLocationFilter(
            district: configuration.selectedDistrict.wrappedValue,
            marketplaces: configuration.selectedMarketplaces.wrappedValue
        )
    }

    private func apply(_ filter: PVZLocationFilter) {
        configuration.selectedDistrict.wrappedValue = filter.district
        configuration.selectedMarketplaces.wrappedValue = filter.marketplaces
    }
}
