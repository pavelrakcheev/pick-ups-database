import AppKit
import UniformTypeIdentifiers

@MainActor
enum OpenPanel {
    static func chooseJSONSource() -> URL? {
        let panel = NSOpenPanel()
        panel.title = "Импортировать базу ПВЗ"
        panel.message = "Выберите JSON-файл, ранее экспортированный из приложения."
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        return panel.runModal() == .OK ? panel.url : nil
    }
}
