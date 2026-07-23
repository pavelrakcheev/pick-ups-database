import SwiftUI

struct ContentToolbarConfiguration {
    let canAddLocation: Bool
    let hasSelection: Bool
    let sortOption: Binding<PVZSortOption>
    let selectedDistrict: Binding<String>
    let selectedMarketplaces: Binding<Set<String>>
    let isFilterPopoverPresented: Binding<Bool>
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
            Button {
                configuration.isFilterPopoverPresented.wrappedValue.toggle()
            } label: {
                Label(
                    "Сортировка и фильтры",
                    systemImage: "line.3.horizontal.decrease.circle"
                )
            }
            .buttonBorderShape(.circle)
            .popover(
                isPresented: configuration.isFilterPopoverPresented,
                arrowEdge: .top
            ) {
                PVZFilterPopover(configuration: configuration)
            }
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

}
