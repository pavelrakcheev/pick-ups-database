import AppKit
import SwiftData
import SwiftUI

@main
struct PVZManagerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    private let modelContainer: ModelContainer

    init() {
        do {
            let schema = Schema([PVZLocation.self, PVZCity.self])
            let applicationSupport = try FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )
            let databaseDirectory = applicationSupport.appending(
                path: "Pick-ups database",
                directoryHint: .isDirectory
            )
            try FileManager.default.createDirectory(
                at: databaseDirectory,
                withIntermediateDirectories: true
            )
            let configuration = ModelConfiguration(
                "PickUpsDatabase",
                schema: schema,
                url: databaseDirectory.appending(path: "catalog.store")
            )
            modelContainer = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Не удалось открыть локальную базу: \(error.localizedDescription)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 900, minHeight: 600)
        }
        .modelContainer(modelContainer)
        .defaultSize(width: 1180, height: 760)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }
}
