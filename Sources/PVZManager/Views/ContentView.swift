import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: [SortDescriptor(\PVZLocation.city), SortDescriptor(\PVZLocation.name)])
    private var locations: [PVZLocation]
    @Query(sort: \PVZCity.name)
    private var cities: [PVZCity]

    @SceneStorage("selectedCity") private var selectedCity = CityFilter.all
    @SceneStorage("sortOption") private var sortOptionRawValue = PVZSortOption.alphabetical.rawValue
    @State private var selectedID: UUID?
    @State private var searchText = ""
    @State private var selectedDistrict = ""
    @State private var selectedMarketplaces: Set<String> = []
    @State private var pendingDeletion: PVZLocation?
    @State private var pendingImport: PendingImport?
    @State private var isAddingCity = false
    @State private var notice: ActionNotice?

    private var cityNames: [String] {
        cities.map(\.name)
    }

    private var filteredLocations: [PVZLocation] {
        let filtered = locations.filter { location in
            let matchesCity = selectedCity == CityFilter.all || location.city == selectedCity
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = query.isEmpty
                || location.name.localizedCaseInsensitiveContains(query)
                || location.address.localizedCaseInsensitiveContains(query)
                || location.district.localizedCaseInsensitiveContains(query)
            return matchesCity && matchesSearch && locationFilter.matches(location)
        }
        return filtered.sorted(by: locationSort)
    }

    private var locationFilter: PVZLocationFilter {
        PVZLocationFilter(
            district: selectedDistrict,
            marketplaces: selectedMarketplaces
        )
    }

    private var sortOption: PVZSortOption {
        PVZSortOption(rawValue: sortOptionRawValue) ?? .alphabetical
    }

    private var sortOptionBinding: Binding<PVZSortOption> {
        Binding(
            get: { sortOption },
            set: { sortOptionRawValue = $0.rawValue }
        )
    }

    private var availableDistricts: [String] {
        let relevantLocations = locations.filter {
            selectedCity == CityFilter.all || $0.city == selectedCity
        }
        return Set(
            relevantLocations
                .map(\.district)
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
        ).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    private var availableMarketplaces: [String] {
        Set(locations.flatMap(\.marketplaces))
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    private var selectedLocation: PVZLocation? {
        guard let selectedID else { return nil }
        return locations.first { $0.id == selectedID }
    }

    private var isDeleteConfirmationPresented: Binding<Bool> {
        Binding(
            get: { pendingDeletion != nil },
            set: { isPresented in
                if !isPresented { pendingDeletion = nil }
            }
        )
    }

    private var isImportConfirmationPresented: Binding<Bool> {
        Binding(
            get: { pendingImport != nil },
            set: { isPresented in
                if !isPresented { pendingImport = nil }
            }
        )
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
                searchText: searchText,
                hasActiveFilters: locationFilter.isActive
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
        .searchable(text: $searchText, placement: .toolbar, prompt: "Название, адрес или район")
        .searchToolbarBehavior(.automatic)
        .contentToolbar(toolbarConfiguration)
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
            if !selectedDistrict.isEmpty, !availableDistricts.contains(selectedDistrict) {
                selectedDistrict = ""
            }
            selectFirstVisibleIfNeeded(force: true)
        }
        .onChange(of: availableDistricts) {
            if !selectedDistrict.isEmpty, !availableDistricts.contains(selectedDistrict) {
                selectedDistrict = ""
            }
        }
        .onChange(of: availableMarketplaces) {
            selectedMarketplaces.formIntersection(availableMarketplaces)
        }
        .onChange(of: filteredLocations.map(\.id)) {
            selectFirstVisibleIfNeeded()
        }
        .sheet(isPresented: $isAddingCity) {
            AddCitySheet(existingCities: cities, onAdd: addCity)
        }
        .confirmationDialog(
            "Удалить ПВЗ?",
            isPresented: isDeleteConfirmationPresented,
            titleVisibility: .visible,
            presenting: pendingDeletion
        ) { location in
            Button("Удалить «\(location.name)»", role: .destructive) {
                delete(location)
            }
            Button("Отмена", role: .cancel) {}
        } message: { location in
            Text("ПВЗ «\(location.name)» будет удалён из локальной базы.")
        }
        .confirmationDialog(
            "Заменить локальную базу?",
            isPresented: isImportConfirmationPresented,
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

    private var toolbarConfiguration: ContentToolbarConfiguration {
        ContentToolbarConfiguration(
            canAddLocation: !cities.isEmpty,
            hasSelection: selectedLocation != nil,
            sortOption: sortOptionBinding,
            selectedDistrict: $selectedDistrict,
            selectedMarketplaces: $selectedMarketplaces,
            districts: availableDistricts,
            marketplaces: availableMarketplaces,
            onAddLocation: addLocation,
            onDelete: requestDelete,
            onResetFilters: resetFilters,
            onImport: importJSON,
            onExportJSON: exportJSON,
            onExportExcel: exportExcel
        )
    }

    private func repairSelection() {
        if selectedCity != CityFilter.all, !cityNames.contains(selectedCity) {
            selectedCity = CityFilter.all
        }
        selectFirstVisibleIfNeeded()
    }

    private func resetFilters() {
        selectedDistrict = ""
        selectedMarketplaces.removeAll()
        sortOptionRawValue = PVZSortOption.alphabetical.rawValue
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
            resetFilters()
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
        guard validateForExport() else { return }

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

    @MainActor
    private func exportExcel() {
        guard validateForExport() else { return }

        let filename = "pick-ups-database-\(exportDateText()).xlsx"
        guard let url = SavePanel.chooseExcelDestination(defaultName: filename) else { return }

        do {
            let data = try PVZExcelExportService.makeData(locations: locations)
            try data.write(to: url, options: .atomic)
            notice = ActionNotice(
                title: "Экспорт завершён",
                message: "Сохранено \(locations.count) ПВЗ в Excel-файл \(url.lastPathComponent)."
            )
        } catch {
            showError(title: "Ошибка экспорта", error: error)
        }
    }

    private func validateForExport() -> Bool {
        let invalid = locations.filter {
            !PVZValidator.validate($0, allLocations: locations).isEmpty
        }
        guard invalid.isEmpty else {
            notice = ActionNotice(
                title: "Экспорт невозможен",
                message: "Исправьте данные: \(invalid.map(\.name).joined(separator: ", "))."
            )
            return false
        }
        return true
    }

    private func exportDateText() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: .now)
    }

    private func locationSort(_ lhs: PVZLocation, _ rhs: PVZLocation) -> Bool {
        let primaryComparison: ComparisonResult
        switch sortOption {
        case .alphabetical:
            primaryComparison = lhs.name.localizedStandardCompare(rhs.name)
        case .district:
            primaryComparison = compareOptionalText(lhs.district, rhs.district)
        case .marketplace:
            primaryComparison = compareOptionalText(
                lhs.marketplaces.sorted().joined(separator: ", "),
                rhs.marketplaces.sorted().joined(separator: ", ")
            )
        }

        if primaryComparison == .orderedSame {
            return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
        }
        return primaryComparison == .orderedAscending
    }

    private func compareOptionalText(_ lhs: String, _ rhs: String) -> ComparisonResult {
        let left = lhs.trimmingCharacters(in: .whitespacesAndNewlines)
        let right = rhs.trimmingCharacters(in: .whitespacesAndNewlines)
        if left.isEmpty != right.isEmpty {
            return left.isEmpty ? .orderedDescending : .orderedAscending
        }
        return left.localizedStandardCompare(right)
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
