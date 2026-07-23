import SwiftUI

struct ContentToolbar: ToolbarContent {
    let canAddLocation: Bool
    let hasSelection: Bool
    @Binding var sortOption: PVZSortOption
    let onAddLocation: () -> Void
    let onDelete: () -> Void
    let onImport: () -> Void
    let onExportJSON: () -> Void
    let onExportExcel: () -> Void

    var body: some ToolbarContent {
        ToolbarItemGroup {
            Button(action: onAddLocation) {
                Label("Добавить ПВЗ", systemImage: "plus")
            }
            .keyboardShortcut("n", modifiers: .command)
            .disabled(!canAddLocation)

            Button(role: .destructive, action: onDelete) {
                Label("Удалить", systemImage: "trash")
            }
            .disabled(!hasSelection)

            Menu {
                Picker("Сортировка", selection: $sortOption) {
                    ForEach(PVZSortOption.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }
            } label: {
                Label("Сортировка", systemImage: "arrow.up.arrow.down")
            }
        }

        ToolbarSpacer(.fixed)

        ToolbarItemGroup {
            Button(action: onImport) {
                Label("Импорт JSON", systemImage: "square.and.arrow.down")
            }
            .keyboardShortcut("i", modifiers: [.command, .shift])

            Menu {
                Button(action: onExportJSON) {
                    Label("JSON", systemImage: "curlybraces")
                }
                .keyboardShortcut("e", modifiers: [.command, .shift])

                Button(action: onExportExcel) {
                    Label("Excel", systemImage: "tablecells")
                }
                .keyboardShortcut("x", modifiers: [.command, .shift])
            } label: {
                Label("Экспорт", systemImage: "square.and.arrow.up")
            }
        }
    }
}
