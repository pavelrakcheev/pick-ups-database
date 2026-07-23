import AppKit
import UniformTypeIdentifiers

@MainActor
enum SavePanel {
    static func chooseJSONDestination(defaultName: String) -> URL? {
        let panel = NSSavePanel()
        panel.title = "Экспортировать базу ПВЗ"
        panel.nameFieldStringValue = defaultName
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true
        return panel.runModal() == .OK ? panel.url : nil
    }

    static func chooseExcelDestination(defaultName: String) -> URL? {
        let panel = NSSavePanel()
        panel.title = "Экспортировать базу ПВЗ в Excel"
        panel.nameFieldStringValue = defaultName
        panel.allowedContentTypes = [UTType(filenameExtension: "xlsx") ?? .data]
        panel.canCreateDirectories = true
        return panel.runModal() == .OK ? panel.url : nil
    }
}
