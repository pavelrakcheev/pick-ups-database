import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: [SortDescriptor(\PVZLocation.city), SortDescriptor(\PVZLocation.name)])
    private var locations: [PVZLocation]
    @Query(sort: \PVZCity.name)
    private var cities: [PVZCity]

    @SceneStorage("selectedCity") private var selectedCity = CityFilter.all
    @State private var selectedID: UUID?
    @State private var searchText = ""
    @State private var pendingDeletion: PVZLocation?
    @State private var pendingImport: PendingImport?
    @State private var isAddingCity = false
    @State private var notice: ActionNotice?

    private var cityNames: [String] {
        cities.map(\.name)
    }

    private var filteredLocations: [PVZLocation] {
        locations.filter { location in
            let matchesCity = selectedCity == CityFilter.all || location.city == selectedCity
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = query.isEmpty
                || location.name.localizedCaseInsensitiveContains(query)
                || location.address.localizedCaseInsensitiveContains(query)
                || location.district.localizedCaseInsensitiveContains(query)
            return matchesCity && matchesSearch
        }
    }

    private var selectedLocation: PVZLocation? {
        guard let selectedID else { return nil }
        return locations.first { $0.id == selectedID }
    }

    var body: some View {
        NavigationSplitView {
            CitySidebarView(
                selection: $selectedCity,
                locations: locations,
                cities: cities,
                onAddCity: { isAddingCity = true }
            )
            .navigationSplitViewColumnWidth(min: 170, ideal: 210, max: 260)
        } content: {
            LocationListView(
                locations: filteredLocations,
                selection: $selectedID,
                searchText: $searchText
            )
            .navigationSplitViewColumnWidth(min: 260, ideal: 320, max: 420)
        } detail: {
            if let selectedLocation {
                LocationDetailView(
                    location: selectedLocation,
                    allLocations: locations,
                    cityNames: cityNames
                )
            } else if locations.isEmpty {
                WelcomeView(
                    hasCities: !cities.isEmpty,
                    onAddCity: { isAddingCity = true },
                    onAddLocation: addLocation,
                    onImport: importJSON
                )
            } else {
                EmptySelectionView()
            }
        }
        .navigationTitle(AppLocalization.displayName)
        .toolbar {
            ToolbarItemGroup {
                Button(action: addLocation) {
                    Label("Добавить ПВЗ", systemImage: "plus")
                }
                .keyboardShortcut("n", modifiers: .command)
                .disabled(cities.isEmpty)

                Button(action: duplicateSelected) {
                    Label("Дублировать", systemImage: "plus.square.on.square")
                }
                .disabled(selectedLocation == nil)

                Button(role: .destructive, action: requestDelete) {
                    Label("Удалить", systemImage: "trash")
                }
                .disabled(selectedLocation == nil)

                Divider()

                Button(action: importJSON) {
                    Label("Импорт JSON", systemImage: "square.and.arrow.down")
                }
                .keyboardShortcut("i", modifiers: [.command, .shift])

                Button(action: exportJSON) {
                    Label("Экспорт JSON", systemImage: "square.and.arrow.up")
                }
                .keyboardShortcut("e", modifiers: [.command, .shift])
            }
        }
        .task {
            do {
                try PVZCitySynchronizer.ensureCities(
                    for: locations,
                    existingCities: cities,
                    context: modelContext
                )
                repairSelection()
            } catch {
                showError(title: "Не удалось открыть данные", error: error)
            }
        }
        .onChange(of: selectedCity) {
            selectFirstVisibleIfNeeded(force: true)
        }
        .onChange(of: filteredLocations.map(\.id)) {
            selectFirstVisibleIfNeeded()
        }
        .sheet(isPresented: $isAddingCity) {
            AddCitySheet(existingCities: cities, onAdd: addCity)
        }
        .confirmationDialog(
            "Удалить ПВЗ?",
            isPresented: Binding(
                get: { pendingDeletion != nil },
                set: { if !$0 { pendingDeletion = nil } }
            ),
            titleVisibility: .visible,
            presenting: pendingDeletion
        ) { location in
            Button("Удалить «\(location.name)»", role: .destructive) {
                delete(location)
            }
            Button("Отмена", role: .cancel) {}
        } message: { location in
            Text("ПВЗ №\(location.legacyID) будет удалён из локальной базы.")
        }
        .confirmationDialog(
            "Заменить локальную базу?",
            isPresented: Binding(
                get: { pendingImport != nil },
                set: { if !$0 { pendingImport = nil } }
            ),
            titleVisibility: .visible,
            presenting: pendingImport
        ) { pending in
            Button("Заменить и импортировать", role: .destructive) {
                applyImport(pending.payload, filename: pending.filename)
            }
            Button("Отмена", role: .cancel) {}
        } message: { pending in
            Text("Текущие города и ПВЗ будут удалены. Из файла «\(pending.filename)» будет загружено \(pending.payload.cityNames.count) городов и \(pending.payload.locations.count) ПВЗ.")
        }
        .alert(item: $notice) { notice in
            Alert(
                title: Text(notice.title),
                message: Text(notice.message),
                dismissButton: .default(Text("OK"))
            )
        }
    }

    private func repairSelection() {
        if selectedCity != CityFilter.all, !cityNames.contains(selectedCity) {
            selectedCity = CityFilter.all
        }
        selectFirstVisibleIfNeeded()
    }

    private func selectFirstVisibleIfNeeded(force: Bool = false) {
        if force || selectedLocation == nil || !filteredLocations.contains(where: { $0.id == selectedID }) {
            selectedID = filteredLocations.first?.id
        }
    }

    private func addCity(_ name: String) {
        let city = PVZCity(name: name)
        modelContext.insert(city)
        do {
            try modelContext.save()
            selectedCity = city.name
        } catch {
            modelContext.delete(city)
            showError(title: "Не удалось добавить город", error: error)
        }
    }

    private func addLocation() {
        guard let city = selectedCity == CityFilter.all ? cityNames.first : selectedCity else {
            isAddingCity = true
            return
        }

        let location = PVZLocation(
            legacyID: LocationActions.nextLegacyID(in: locations),
            city: city,
            name: "Новый ПВЗ",
            address: "",
            district: "",
            marketplaces: [],
            openingTime: "10:00",
            closingTime: "22:00",
            employeeCount: 1
        )
        modelContext.insert(location)
        selectedCity = location.city
        selectedID = location.id
    }

    private func duplicateSelected() {
        guard let selectedLocation else { return }
        let copy = LocationActions.makeDuplicate(of: selectedLocation, allLocations: locations)
        modelContext.insert(copy)
        selectedCity = copy.city
        selectedID = copy.id
    }

    private func requestDelete() {
        pendingDeletion = selectedLocation
    }

    private func delete(_ location: PVZLocation) {
        modelContext.delete(location)
        pendingDeletion = nil
        selectedID = nil
        try? modelContext.save()
        selectFirstVisibleIfNeeded(force: true)
    }

    @MainActor
    private func importJSON() {
        guard let url = OpenPanel.chooseJSONSource() else { return }

        do {
            let payload = try PVZImportService.parse(data: Data(contentsOf: url))
            if locations.isEmpty && cities.isEmpty {
                applyImport(payload, filename: url.lastPathComponent)
            } else {
                pendingImport = PendingImport(payload: payload, filename: url.lastPathComponent)
            }
        } catch {
            showError(title: "Ошибка импорта", error: error)
        }
    }

    @MainActor
    private func applyImport(_ payload: PVZImportPayload, filename: String) {
        do {
            locations.forEach(modelContext.delete)
            cities.forEach(modelContext.delete)
            try modelContext.save()

            payload.cityNames.forEach { modelContext.insert(PVZCity(name: $0)) }
            payload.locations.forEach(modelContext.insert)
            try modelContext.save()

            pendingImport = nil
            selectedCity = CityFilter.all
            selectedID = payload.locations.first?.id
            notice = ActionNotice(
                title: "Импорт завершён",
                message: "Из файла «\(filename)» загружено \(payload.cityNames.count) городов и \(payload.locations.count) ПВЗ."
            )
        } catch {
            showError(title: "Ошибка импорта", error: error)
        }
    }

    @MainActor
    private func exportJSON() {
        let invalid = locations.filter {
            !PVZValidator.validate($0, allLocations: locations).isEmpty
        }
        guard invalid.isEmpty else {
            notice = ActionNotice(
                title: "Экспорт невозможен",
                message: "Исправьте данные: \(invalid.map(\.name).joined(separator: ", "))."
            )
            return
        }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        let filename = "pick-ups-database-\(formatter.string(from: .now)).json"
        guard let url = SavePanel.chooseJSONDestination(defaultName: filename) else { return }

        do {
            let data = try PVZExportService.makeData(cities: cityNames, locations: locations)
            try data.write(to: url, options: .atomic)
            notice = ActionNotice(
                title: "Экспорт завершён",
                message: "Сохранено \(cities.count) городов и \(locations.count) ПВЗ в \(url.lastPathComponent)."
            )
        } catch {
            showError(title: "Ошибка экспорта", error: error)
        }
    }

    private func showError(title: String, error: Error) {
        notice = ActionNotice(title: title, message: error.localizedDescription)
    }
}

private struct PendingImport {
    let payload: PVZImportPayload
    let filename: String
}

private struct ActionNotice: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}
