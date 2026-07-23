import SwiftUI

struct ContentToolbar: ToolbarContent {
    let canAddLocation: Bool
    let hasSelection: Bool
    let onAddLocation: () -> Void
    let onDuplicate: () -> Void
    let onDelete: () -> Void
    let onImport: () -> Void
    let onExport: () -> Void

    var body: some ToolbarContent {
        ToolbarItemGroup {
            Button(action: onAddLocation) {
                Label("Добавить ПВЗ", systemImage: "plus")
            }
            .keyboardShortcut("n", modifiers: .command)
            .disabled(!canAddLocation)

            Button(action: onDuplicate) {
                Label("Дублировать", systemImage: "plus.square.on.square")
            }
            .disabled(!hasSelection)

            Button(role: .destructive, action: onDelete) {
                Label("Удалить", systemImage: "trash")
            }
            .disabled(!hasSelection)
        }

        ToolbarSpacer(.fixed)

        ToolbarItemGroup {
            Button(action: onImport) {
                Label("Импорт JSON", systemImage: "square.and.arrow.down")
            }
            .keyboardShortcut("i", modifiers: [.command, .shift])

            Button(action: onExport) {
                Label("Экспорт JSON", systemImage: "square.and.arrow.up")
            }
            .keyboardShortcut("e", modifiers: [.command, .shift])
        }
    }
}
