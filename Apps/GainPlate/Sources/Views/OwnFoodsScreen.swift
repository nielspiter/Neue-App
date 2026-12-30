import SwiftUI
import SwiftData
import PhotoCore

// Navigationskarte Fassung 4.1, Teil F Schritt 8: Plan › Mein Essen › „Eigene Lebensmittel und Gerichte“ (`PL-EIG`).
// Hier wird gepflegt (anlegen, ändern, kopieren, löschen, ordnen, teilen, „Verträglich“); beim Eintragen
// (`EI#Meine`) wird nur ausgewählt. Beide öffnen dieselben Editoren `PL-LM` (`OwnFoodEditor`) und `PL-GER`
// (`OwnDishEditor`).

struct OwnFoodsScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \OwnFood.name) private var foods: [OwnFood]
    @Query(sort: \OwnDish.created, order: .reverse) private var dishes: [OwnDish]
    @Query(sort: \FavoriteMeal.created, order: .reverse) private var favorites: [FavoriteMeal]
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers

    @State private var filter: OwnLibrary.Filter
    @State private var query = ""
    @State private var favoritesEditMode: EditMode = .inactive
    @State private var editingFood: OwnFood?
    @State private var editingDish: OwnDish?
    @State private var creatingFood = false
    @State private var creatingDish = false
    /// Gericht aus Foto oder Text (80): erst prüfen, dann speichern.
    @State private var importingDish = false
    /// D112: auf der neuen Oberfläche bleibt ein gelöschtes Lebensmittel oder Gericht 5 Sekunden zurückholbar.
    @State private var pendingFood: OwnFood?
    @State private var pendingDish: OwnDish?

    init(filter: OwnLibrary.Filter = .foods) {
        _filter = State(initialValue: filter)
    }

    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
    }

    /// Werte in der Liste nur, wenn der Zustand Zahlen zeigt (V3 „Eintrag, Portion“).
    private var showsValues: Bool { ProtectionGate.showsNumbers(.entryValues, gate) }

    private var searching: Bool { !query.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        List {
            Section {
                PurposeHeader(text: T("own4.page.myFoods.d"))
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
            }
            Section {
                HStack {
                    Image(systemName: "magnifyingglass").foregroundStyle(Color.surfaceSecondary)
                        .accessibilityHidden(true)
                    TextField(T("lib7.search.placeholder"), text: $query).autocorrectionDisabled()
                }
                Picker(T("own4.eig.filter"), selection: $filter) {
                    ForEach(OwnLibrary.Filter.allCases) { item in Text(item.title).tag(item) }
                }
                .pickerStyle(.segmented)
            } footer: {
                Text(filter.purpose)
            }
            if pendingFood != nil || pendingDish != nil {
                Section {
                    HStack {
                        Text(T(pendingDish != nil ? "ns.own.dishRemoved" : "ns.own.foodRemoved"))
                        Spacer(minLength: 8)
                        Button(T("ns.saved.undo")) { Z2Motion.change { pendingFood = nil; pendingDish = nil } }
                            .font(.subheadline.weight(.semibold))
                            .buttonStyle(.borderless)
                    }
                }
            }
            switch filter {
            case .foods: foodsSection
            case .dishes: dishesSection
            case .favorites: favoritesSection
            }
            Section {
                Text(T("own4.eig.tolerable.d"))
                    .font(.footnote)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            } header: {
                Text(T("own4.eig.tolerable"))
            }
        }
        .tint(theme.accent)
        .navigationTitle(T("own4.page.myFoods"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                // Hauptaktion „Neu“ → `PL-LM` oder `PL-GER`.
                Menu {
                    Button { creatingFood = true } label: { Label(T("own4.eig.new.food"), systemImage: "carrot") }
                    Button { creatingDish = true } label: { Label(T("own4.eig.new.dish"), systemImage: "fork.knife") }
                    Button { importingDish = true } label: { Label(T("dec5.recipe.new"), systemImage: "camera.viewfinder") }
                } label: {
                    Label(T("own4.eig.new"), systemImage: "plus")
                        .labelStyle(.titleAndIcon)
                }
            }
        }
        .navigationDestination(item: $editingFood) { food in OwnFoodEditor(food: food) }
        .navigationDestination(item: $editingDish) { dish in OwnDishEditor(dish: dish) }
        .navigationDestination(isPresented: $creatingFood) { OwnFoodEditor(food: nil) }
        .navigationDestination(isPresented: $creatingDish) { OwnDishEditor() }
        .navigationDestination(isPresented: $importingDish) { RecipeImportView() }
        .onChange(of: filter) { _, _ in favoritesEditMode = .inactive }
        .onDisappear { commitPending() }
        .task {
            // Nur Bildschirmfotos: `-editDish YES` öffnet das erste Gericht (Bild 14g).
            if ScreenshotSupport.editsDish, editingDish == nil { editingDish = dishes.first }
            // Nur Bildschirmfotos: `-shotRecipe YES` öffnet „Gericht aus Foto oder Text“ mit Beispiel-Entwurf (Bild 15j).
            if ScreenshotSupport.showsRecipeDraft { importingDish = true }
        }
    }

    // MARK: Lebensmittel

    private var foodsSection: some View {
        let list: [OwnFood] = foods.filter { $0 !== pendingFood && !UndoBar.shared.hides($0) }.filter { !searching || LibrarySearch.matches($0.displayName, query: query) }
        return Section {
            if list.isEmpty {
                emptyRow(T(searching ? "lib7.search.none" : "lib7.foods.empty"), action: T("own4.eig.new.food")) {
                    creatingFood = true
                }
            }
            ForEach(list) { food in
                objectRow(symbol: "carrot", title: food.displayName,
                          detail: showsValues ? food.per100Text : food.sourceNote,
                          tolerable: food.tolerable) {
                    editingFood = food
                }
                .contextMenu {
                    Button { editingFood = food } label: { Label(T("lib7.edit"), systemImage: "pencil") }
                    Button { duplicate(food) } label: { Label(T("lib7.duplicate"), systemImage: "plus.square.on.square") }
                    tolerableButton(food.tolerable) { food.tolerable.toggle() }
                    Button(role: .destructive) { delete(food) } label: { Label(T("common.delete"), systemImage: "trash") }
                }
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) { delete(food) } label: { Label(T("common.delete"), systemImage: "trash") }
                }
                .swipeActions(edge: .leading) {
                    tolerableButton(food.tolerable) { food.tolerable.toggle() }
                        .tint(theme.accent)
                }
            }
        } header: {
            Text(T("own4.eig.filter.foods"))
        }
    }

    // MARK: Gerichte

    private var dishesSection: some View {
        let list: [OwnDish] = dishes.filter { $0 !== pendingDish && !UndoBar.shared.hides($0) }.filter { !searching || LibrarySearch.matches($0.name, query: query) }
        return Section {
            if list.isEmpty {
                emptyRow(T(searching ? "lib7.search.none" : "dish.empty"), action: T("own4.eig.new.dish")) {
                    creatingDish = true
                }
            }
            ForEach(list) { dish in
                objectRow(symbol: dish.displaySymbol, title: dish.name,
                          detail: showsValues ? dish.libraryDetail : dish.libraryNote,
                          tolerable: dish.tolerable) {
                    editingDish = dish
                }
                .contextMenu {
                    Button { editingDish = dish } label: { Label(T("lib7.edit"), systemImage: "pencil") }
                    Button { duplicate(dish) } label: { Label(T("lib7.duplicate"), systemImage: "plus.square.on.square") }
                    tolerableButton(dish.tolerable) { dish.tolerable.toggle() }
                    Button(role: .destructive) { delete(dish) } label: { Label(T("common.delete"), systemImage: "trash") }
                }
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) { delete(dish) } label: { Label(T("common.delete"), systemImage: "trash") }
                }
                .swipeActions(edge: .leading) {
                    tolerableButton(dish.tolerable) { dish.tolerable.toggle() }
                        .tint(theme.accent)
                }
            }
        } header: {
            Text(T("own4.eig.filter.dishes"))
        }
    }

    // MARK: Favoriten (Reihenfolge der Leiste beim Eintragen, 70)

    private var favoritesSection: some View {
        let ordered: [FavoriteMeal] = FavoriteOrder.sorted(favorites)
        let list: [FavoriteMeal] = ordered.filter { !searching || LibrarySearch.matches($0.name, query: query) }
        return Section {
            if list.isEmpty {
                Text(T(searching ? "lib7.search.none" : "log.lib.favorites.empty"))
                    .font(.footnote).foregroundStyle(Color.surfaceSecondary)
            }
            ForEach(list) { favorite in
                objectRow(symbol: "star", title: favorite.name,
                          detail: showsValues ? "\(favorite.kcalText) · \(favorite.proteinCompact) \(T("macro.proteinShort"))" : "",
                          tolerable: favorite.tolerable, action: nil)
                    .contextMenu {
                        tolerableButton(favorite.tolerable) { favorite.tolerable.toggle() }
                        Button(role: .destructive) { delete(favorite) } label: { Label(T("common.delete"), systemImage: "trash") }
                    }
                    .swipeActions(edge: .leading) {
                        tolerableButton(favorite.tolerable) { favorite.tolerable.toggle() }
                            .tint(theme.accent)
                    }
            }
            .onMove { from, to in
                // Ordnen nur ohne Suche: sonst wäre die Reihenfolge der Treffer nicht die gespeicherte.
                guard !searching else { return }
                FavoriteOrder.move(favorites, from: from, to: to)
                EntryService(context: context).save()
            }
            .onDelete { offsets in
                EntryService(context: context).removeAllAndSave(offsets.filter { $0 < list.count }.map { list[$0] })
            }
        } header: {
            HStack {
                Text(T("own4.eig.filter.favorites"))
                Spacer()
                if favorites.count > 1 && !searching { ReorderButton(editMode: $favoritesEditMode) }
            }
        } footer: {
            Text(T("own4.eig.favorites.d"))
        }
        .environment(\.editMode, $favoritesEditMode)
    }

    // MARK: Bausteine

    @ViewBuilder
    private func objectRow(symbol: String, title: String, detail: String, tolerable: Bool,
                           action: (() -> Void)?) -> some View {
        let label = HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.subheadline)
                .foregroundStyle(Color.surfaceSecondary)
                .frame(width: 24)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).foregroundStyle(.primary).lineLimit(2)
                if !detail.isEmpty {
                    Text(detail).font(.caption.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
                }
                if tolerable {
                    Label(T("own4.eig.tolerable.badge"), systemImage: "leaf")
                        .font(.caption2)
                        .foregroundStyle(Color.surfaceSecondary)
                }
            }
            Spacer(minLength: 4)
            if action != nil {
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
        }
        .contentShape(Rectangle())
        if let action {
            Button(action: action) { label }
                .buttonStyle(.plain)
        } else {
            label
        }
    }

    private func tolerableButton(_ on: Bool, toggle: @escaping () -> Void) -> some View {
        Button {
            toggle()
            EntryService(context: context).save()
            Haptics.tick()
        } label: {
            Label(on ? T("own4.eig.tolerable.off") : T("own4.eig.tolerable.on"), systemImage: on ? "leaf.fill" : "leaf")
        }
    }

    private func emptyRow(_ text: String, action: String, perform: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(text).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
            if !searching {
                Button(action: perform) { Label(action, systemImage: "plus") }
                    .font(.subheadline.weight(.semibold))
                    .buttonStyle(.borderless)
            }
        }
        .padding(.vertical, 2)
    }

    // MARK: Aktionen

    private func duplicate(_ food: OwnFood) {
        EntryService(context: context).duplicateOwnFood(food, copyName: T("lib7.copyName", food.name))
        Haptics.success()
    }

    private func duplicate(_ dish: OwnDish) {
        EntryService(context: context).duplicateOwnDish(dish, copyName: T("lib7.copyName", dish.name))
        Haptics.success()
    }

    private func delete(_ food: OwnFood) {
        guard NewSurface.isOn else { EntryService(context: context).removeAndSave(food); return }
        commitPending()
        // D199: Stufe 2 nutzt die eine Leiste unten (8 Sekunden) statt der Zeile in der Liste.
        if UndoBar.isActive() {
            Z2Motion.change { UndoBar.deleteLater([food], text: T("ns.own.foodRemoved"), in: context) }
            return
        }
        Z2Motion.change { pendingFood = food }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(5))
            if pendingFood === food { commitPending() }
        }
    }

    private func delete(_ dish: OwnDish) {
        guard NewSurface.isOn else { EntryService(context: context).removeAndSave(dish); return }
        commitPending()
        if UndoBar.isActive() {
            Z2Motion.change { UndoBar.deleteLater([dish], text: T("ns.own.dishRemoved"), in: context) }
            return
        }
        Z2Motion.change { pendingDish = dish }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(5))
            if pendingDish === dish { commitPending() }
        }
    }

    private func commitPending() {
        if let food = pendingFood { pendingFood = nil; EntryService(context: context).removeAndSave(food) }
        if let dish = pendingDish { pendingDish = nil; EntryService(context: context).removeAndSave(dish) }
    }

    private func delete(_ favorite: FavoriteMeal) {
        EntryService(context: context).removeAndSave(favorite)
    }
}

// MARK: - Als Datei teilen (76a, 76b)

extension ScreenshotSupport {
    /// `-shotShare YES`: im Gericht-Editor ist „Als Datei teilen“ gleich offen (Bild 14h).
    nonisolated static var opensShare: Bool { UserDefaults.standard.bool(forKey: "shotShare") }
}

/// Teilen-Menü mit Vorschau: zeigt genau, was in der Datei steht. Ohne Zahlen im Zustand (zahlenarm, Schutzfall) sind
/// Werte erst nach „Werte einschließen“ dabei (V3 „Teilen, Export“). Geteilt wird erst mit der Taste.
struct OwnShareSheet: View {
    enum Object {
        case food(OwnFood)
        case dish(OwnDish)
    }

    let object: Object
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @State private var includeValues = false
    @State private var loaded = false
    @State private var fileURL: URL?

    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
    }

    private var file: OwnShareFile {
        switch object {
        case .food(let food): return OwnShareFile.food(food, includeValues: includeValues)
        case .dish(let dish): return OwnShareFile.dish(dish, includeValues: includeValues)
        }
    }

    var body: some View {
        let current: OwnShareFile = file
        NavigationStack {
            Form {
                Section {
                    ForEach(Array(current.previewLines.enumerated()), id: \.offset) { _, line in
                        Text(line).font(.subheadline)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } header: {
                    Text(T("own4.share.preview"))
                } footer: {
                    Text(T("own4.share.preview.d"))
                }
                Section {
                    Toggle(T("own4.share.values"), isOn: $includeValues)
                } footer: {
                    Text(ProtectionGate.showsNumbers(.shareExport, gate) ? T("own4.share.values.d")
                                                                          : T("own4.share.values.calm"))
                }
                Section {
                    if let fileURL {
                        ShareLink(item: fileURL) {
                            Label(T("own4.share.action"), systemImage: "square.and.arrow.up")
                        }
                    }
                } footer: {
                    Text(T("own4.share.where"))
                }
            }
            .navigationTitle(T("own4.share.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
            .onAppear {
                if !loaded {
                    loaded = true
                    includeValues = OwnShareFile.includesValuesByDefault(gate)
                }
                write()
            }
            .onChange(of: includeValues) { _, _ in write() }
        }
    }

    /// Datei neu schreiben, damit „Teilen“ genau die Vorschau enthält.
    private func write() {
        let current: OwnShareFile = file
        let url: URL = FileManager.default.temporaryDirectory.appendingPathComponent(OwnShareFile.fileName(current.name))
        do {
            try current.encoded().write(to: url, options: [.atomic])
            fileURL = url
        } catch {
            fileURL = nil
        }
    }
}
