import SwiftUI

struct ContentToolbarConfiguration {
    let canAddLocation: Bool
    let hasSelection: Bool
    let sortOption: Binding<PVZSortOption>
    let selectedDistrict: Binding<String>
    let selectedMarketplaces: Binding<Set<String>>
    let districts: [String]
    let marketplaces: [String]
    let onAddLocation: () -> Void
    let onDelete: () -> Void
    let onResetFilters: () -> Void
    let onImport: () -> Void
    let onExportJSON: () -> Void
    let onExportExcel: () -> Void
}

private struct ContentToolbarModifier: ViewModifier {
    let configuration: ContentToolbarConfiguration

    func body(content: Content) -> some View {
        content.toolbar {
            ContentToolbar(configuration: configuration)
        }
    }
}

extension View {
    func contentToolbar(_ configuration: ContentToolbarConfiguration) -> some View {
        modifier(ContentToolbarModifier(configuration: configuration))
    }
}

struct ContentToolbar: ToolbarContent {
    let configuration: ContentToolbarConfiguration

    private var hasActiveFilters: Bool {
        !configuration.selectedDistrict.wrappedValue.isEmpty
            || !configuration.selectedMarketplaces.wrappedValue.isEmpty
    }

    var body: some ToolbarContent {
        ToolbarItem {
            Button(action: configuration.onAddLocation) {
                Label("Добавить ПВЗ", systemImage: "plus")
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .keyboardShortcut("n", modifiers: .command)
            .disabled(!configuration.canAddLocation)
        }
        .sharedBackgroundVisibility(.hidden)

        ToolbarSpacer(.fixed)

        ToolbarItem {
            Button(role: .destructive, action: configuration.onDelete) {
                Label("Удалить", systemImage: "trash")
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .disabled(!configuration.hasSelection)
        }
        .sharedBackgroundVisibility(.hidden)

        ToolbarSpacer(.fixed)

        ToolbarItem {
            Menu {
                Menu("Сортировка", systemImage: "arrow.up.arrow.down") {
                    Picker("Сортировка", selection: configuration.sortOption) {
                        ForEach(PVZSortOption.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                }

                Menu("Район", systemImage: "map") {
                    Picker("Район", selection: configuration.selectedDistrict) {
                        Text("Все районы").tag("")
                        Divider()
                        ForEach(configuration.districts, id: \.self) { district in
                            Text(district).tag(district)
                        }
                    }
                }
                .disabled(configuration.districts.isEmpty)

                Menu("Маркетплейсы", systemImage: "storefront") {
                    Button("Выбрать все", systemImage: "checkmark.circle") {
                        configuration.selectedMarketplaces.wrappedValue = Set(configuration.marketplaces)
                    }
                    .disabled(
                        configuration.marketplaces.isEmpty
                            || configuration.selectedMarketplaces.wrappedValue == Set(configuration.marketplaces)
                    )

                    Button("Снять выбор", systemImage: "circle") {
                        configuration.selectedMarketplaces.wrappedValue.removeAll()
                    }
                    .disabled(configuration.selectedMarketplaces.wrappedValue.isEmpty)

                    Divider()

                    ForEach(configuration.marketplaces, id: \.self) { marketplace in
                        Toggle(marketplace, isOn: marketplaceBinding(marketplace))
                    }
                }
                .disabled(configuration.marketplaces.isEmpty)

                Divider()

                Button(
                    "Сбросить фильтры",
                    systemImage: "arrow.counterclockwise",
                    action: configuration.onResetFilters
                )
                .disabled(
                    !hasActiveFilters
                        && configuration.sortOption.wrappedValue == .alphabetical
                )
            } label: {
                Label(
                    "Сортировка и фильтры",
                    systemImage: hasActiveFilters
                        ? "line.3.horizontal.decrease.circle.fill"
                        : "line.3.horizontal.decrease.circle"
                )
            }
            .buttonBorderShape(.circle)
        }

        ToolbarSpacer(.flexible)

        ToolbarItem {
            Button(action: configuration.onImport) {
                Label("Импорт JSON", systemImage: "square.and.arrow.down")
            }
            .buttonBorderShape(.circle)
            .keyboardShortcut("i", modifiers: [.command, .shift])
        }

        ToolbarSpacer(.fixed)

        ToolbarItem {
            Menu {
                Button(action: configuration.onExportJSON) {
                    Label("JSON", systemImage: "curlybraces")
                }
                .keyboardShortcut("e", modifiers: [.command, .shift])

                Button(action: configuration.onExportExcel) {
                    Label("Excel", systemImage: "tablecells")
                }
                .keyboardShortcut("x", modifiers: [.command, .shift])
            } label: {
                Label("Экспорт", systemImage: "square.and.arrow.up")
            }
            .buttonBorderShape(.circle)
        }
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
}
