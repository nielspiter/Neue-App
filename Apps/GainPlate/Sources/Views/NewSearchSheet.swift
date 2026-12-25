import SwiftUI
import SwiftData
import PhotoCore

/// Paket P10: das Suchen-Blatt der neuen Oberfläche. Oben das Suchfeld; bei leerem Feld „Gespeichert“ (Lesezeichen),
/// „Zuletzt“ (zuletzt Eingetragenes) und „Mit Worten beschreiben“; beim Tippen Treffer aus eigenen Lebensmitteln,
/// Grundlebensmitteln und Open Food Facts. Ein Tipp öffnet die vorhandene Mengen-Auswahl, gebucht wird über
/// `Booking.commit` (derselbe Weg wie im Strichcode-Ablauf), gerechnet und sortiert über `NewSearchLogic`.
struct NewSearchSheet: View {
    /// Nach dem Eintragen: auch das Blatt „Eintragen“ darunter schließen.
    var onFinished: () -> Void = {}
    /// D78: Start-Reiter (Plus-Blatt „Gespeichert“).
    var initialTab: NewSearchTab = .all
    @State private var appliedInitialTab = false
    /// D79: eben entferntes Lesezeichen; erst nach einigen Sekunden oder beim Schließen wirklich gelöscht („Rückgängig“).
    @State private var pendingRemoval: FavoriteMeal?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    @Query(sort: \FavoriteMeal.created, order: .reverse) private var favorites: [FavoriteMeal]
    @Query(sort: \OwnFood.name) private var ownFoods: [OwnFood]
    @Query(sort: \OwnDish.name) private var ownDishes: [OwnDish]
    /// Reiter bei leerem Suchfeld (D25, Leitbild): Alle, Meine Mahlzeiten, Meine Lebensmittel, Gespeichert.
    @State private var tab: NewSearchTab = .all
    @State private var createFood = false
    /// D106: Suchwort, das beim Anlegen aus einem leeren Treffer als Name übernommen wird.
    @State private var createFoodName = ""
    @State private var createDish = false
    /// GP-0108 (D278): eigenes Lebensmittel aus der Karte „Gemerkt“ im vorhandenen Editor bearbeiten (nur Stufe 2).
    @State private var editingSavedFood: OwnFood?

    @State private var query = ""
    @State private var results: [FoodProduct] = []
    @State private var isLoading = false
    @State private var offline = false
    @State private var selected: FoodProduct?
    @State private var amountFood: OwnFood?
    @State private var portion: PortionDraft?
    @State private var showDescribe = false
    /// Gewählte Mahlzeit: gebucht wird erst, wenn das Mengen-Blatt ganz zu ist (sonst geht ein Rückfrage-Dialog verloren).
    @State private var queued: Meal?
    @State private var conflict: BookingConflict?
    @State private var pendingMeal: Meal?
    @State private var adjustSum: SheetDay?
    @FocusState private var searchFocused: Bool
    /// D257 (nur Stufe 2): gewählter Chip „Zuletzt“ oder „Gespeichert“ über der Liste; nil = beide Abschnitte wie bisher.
    @State private var chip: Z2SearchChip?

    private var style: SurfaceStyle { SurfaceStyle.current }
    private var language: String { Locale.current.language.languageCode?.identifier ?? "de" }

    // MARK: Daten

    private var loggedMeals: [Meal] { meals.filter { !$0.isDaySummary } }

    private var recentMeals: [Meal] {
        let logged: [Meal] = loggedMeals
        let indices: [Int] = NewSearchLogic.recentIndices(names: logged.map { $0.name }, dates: logged.map { $0.date })
        return indices.map { logged[$0] }
    }

    private var savedFavorites: [FavoriteMeal] {
        NewSearchLogic.limitedSaved(FavoriteOrder.sorted(favorites).filter { $0 !== pendingRemoval && !UndoBar.shared.hides($0) })
    }

    private var matchingOwnFoods: [OwnFood] {
        let indices: [Int] = NewSearchLogic.localMatches(names: ownFoods.map { $0.displayName }, query: query)
        return indices.map { ownFoods[$0] }
    }

    /// Grundlebensmittel ohne Netz (wie in der bisherigen Suche), nur wenn die Tabelle freigegeben ist.
    private var basicHits: [FoodProduct] {
        guard BasicFoods.isEnabled, NewSearchLogic.canSearchOnline(query) else { return [] }
        let hits: [BasicFood] = NewSearchLogic.basicSearch(query, limit: 10)
        return BasicFoods.dietOrdered(hits, diet: OnboardingStore.load()[NewQuestionnaire.dietID]).map { $0.product() }
    }

    /// „Mehr Treffer zeigen“ (D21): erst 20, auf Tipp alle geladenen.
    @State private var showsAllOnline = false
    private var onlineHits: [FoodProduct] {
        showsAllOnline ? results : Array(results.prefix(NewSearchLogic.onlineLimit))
    }

    private var hitCount: Int { matchingOwnFoods.count + basicHits.count + onlineHits.count }

    private var state: NewSearchLogic.ResultsState {
        NewSearchLogic.resultsState(query: query, isLoading: isLoading, offline: offline, hitCount: hitCount)
    }

    // MARK: Aufbau

    var body: some View {
        NavigationStack {
            ZStack {
                style.background.color.ignoresSafeArea()
                    .onDisappear { commitRemoval() }
                    .onAppear {
                        guard !appliedInitialTab else { return }
                        appliedInitialTab = true
                        tab = initialTab
                        // D129: nur Bildschirmfotos (`-shotSearchTab foods`): Reiter gleich gewählt.
                        if let shot = UserDefaults.standard.string(forKey: "shotSearchTab"),
                           let shotTab = NewSearchTab(rawValue: shot) { tab = shotTab }
                        // D136: nur Bildschirmfotos (`-shotNewPortion Banane`): Portionsblatt für ein Grundlebensmittel offen.
                        if let name = UserDefaults.standard.string(forKey: "shotNewPortion"),
                           let hit = BasicFoods.search(name, limit: 1).first {
                            // D161: erst nach dem Einblenden des Suchblatts, sonst verwirft SwiftUI das zweite Blatt.
                            Task { @MainActor in
                                try? await Task.sleep(for: .seconds(1))
                                selected = hit.product()
                            }
                        }
                    }
                ScrollView {
                    VStack(alignment: .leading, spacing: style.spacing.m) {
                        searchField
                        if NewSearchLogic.isTyping(query) {
                            typingContent
                        } else {
                            Picker(T("ns.search.tabs"), selection: $tab) {
                                ForEach(NewSearchTab.allCases) { item in Text(T(Stage2Wording.key(item.titleKey))).tag(item) }
                            }
                            .pickerStyle(.segmented)
                            switch tab {
                            case .all: idleContent
                            case .dishes: dishesContent
                            case .foods: foodsContent
                            case .saved: savedContent
                            }
                        }
                    }
                    .padding(style.spacing.m)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationDestination(isPresented: $createFood) { OwnFoodEditor(food: nil, draft: createFoodName.isEmpty ? nil : OwnFoodDraft(name: createFoodName)) }
            .navigationDestination(isPresented: $createDish) { OwnDishEditor() }
            .navigationDestination(item: $editingSavedFood) { food in OwnFoodEditor(food: food) }
            .navigationTitle(T("ns.search.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
            }
        }
        .sheet(item: $selected, onDismiss: flushQueued) { product in
            PortionSheet(product: product) { grams in
                queue(product.diaryMeal(amount: grams, date: BookingDraft().date))
            }
        }
        .sheet(item: $amountFood, onDismiss: flushQueued) { food in
            AmountSheet.food(food) { grams in
                queue(food.meal(grams: grams, date: BookingDraft().date))
            }
        }
        .sheet(item: $portion, onDismiss: flushQueued) { item in
            PortionConfirmSheet(draft: item) { meal in queue(meal) }
        }
        .sheet(isPresented: $showDescribe, onDismiss: flushQueued) {
            NewDescribeSheet(remainingKcal: remainingKcal, remainingProtein: remainingProtein) { analysis, text in
                queue(describedMeal(analysis, text: text))
            }
        }
        .sheet(item: $adjustSum) { target in
            DaySummarySheet(day: target.day)
        }
        .bookingConflictDialog($conflict, onBook: { resolution in
            guard let waiting = pendingMeal else { return }
            pendingMeal = nil
            book(waiting, resolution: resolution)
        }, onAdjustSum: { day in
            pendingMeal = nil
            adjustSum = SheetDay(day: day)
        })
        .task(id: query) { await runSearch() }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { searchFocused = true }
        }
        // D199: Stufe 2 zeigt die eine Rückgängig-Leiste auch über diesem Blatt.
        .undoBarInSheet()
    }

    private var searchField: some View {
        HStack(spacing: style.spacing.s) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(style.secondaryText.color)
                .accessibilityHidden(true)
            TextField(T("ns.search.placeholder"), text: $query)
                .focused($searchFocused)
                .submitLabel(.search)
                .autocorrectionDisabled()
                .foregroundColor(style.primaryText.color)
            if isLoading { ProgressView() }
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(style.secondaryText.color)
                }
                .accessibilityLabel(T("common.cancel"))
            }
        }
        .frame(minHeight: 44)
        .surfaceCard()
        .toolbar {
            // GP-0131 (Nr. 57, nur Stufe 2): über der Tastatur „Selbst anlegen“ und „Einsprechen“ (vorhandene Wege).
            if Z2SearchExtras.isOn() {
                ToolbarItemGroup(placement: .keyboard) {
                    Button {
                        searchFocused = false
                        createFoodName = NewSearchLogic.trimmed(query)
                        createFood = true
                    } label: {
                        Label(T("gp131.keyboard.manual"), systemImage: "square.and.pencil")
                            .labelStyle(.titleAndIcon)
                            .frame(minHeight: Z2SearchExtras.minTap)
                    }
                    Spacer()
                    Button {
                        searchFocused = false
                        showDescribe = true
                    } label: {
                        Label(T("gp131.keyboard.voice"), systemImage: "mic")
                            .labelStyle(.titleAndIcon)
                            .frame(minHeight: Z2SearchExtras.minTap)
                    }
                }
            }
        }
    }

    // MARK: Leeres Feld

    @ViewBuilder
    private var idleContent: some View {
        let saved: [FavoriteMeal] = savedFavorites
        let recent: [Meal] = recentMeals
        let chipsShown: Bool = Z2SearchChip.isShown()
        let selected: Z2SearchChip? = chipsShown ? chip : nil
        let sections: [NewSearchLogic.Section] = chipsShown
            ? Z2SearchChip.sections(selected: selected, savedCount: saved.count, recentCount: recent.count, describeOffered: true)
            : NewSearchLogic.idleSections(savedCount: saved.count, recentCount: recent.count, describeOffered: true)
        if chipsShown { chipRow }
        if pendingRemoval != nil { undoRow }
        if let empty = Z2SearchChip.emptyChip(selected: selected, savedCount: saved.count, recentCount: recent.count) {
            chipEmptyState(empty)
        }
        ForEach(sections, id: \.self) { section in
            switch section {
            case .saved: savedCard(saved)
            case .recent: recentCard(recent)
            case .describe: describeRow
            }
        }
        if selected == nil, NewSearchLogic.showsEmptyHint(savedCount: saved.count, recentCount: recent.count) {
            Text(T(Stage2Wording.key("ns.search.emptyIdle")))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        // GP-0131 (Nr. 57, nur Stufe 2): Vorschläge aus der Grundlebensmittel-Tabelle, nur lokal.
        if selected == nil, Z2SearchExtras.isOn() {
            suggestionsCard
        }
    }

    /// GP-0131 (Nr. 57): Vorschläge mit üblicher Portion und kcal; ein Tipp öffnet das Lebensmittel-Detail (gebucht
    /// wird dort, nie blind).
    @ViewBuilder
    private var suggestionsCard: some View {
        let foods: [BasicFood] = BasicFoods.isEnabled
            ? Z2SearchExtras.suggestions(from: BasicFoods.all, diet: OnboardingStore.load()[NewQuestionnaire.dietID])
            : []
        if !foods.isEmpty {
            VStack(alignment: .leading, spacing: style.spacing.s) {
                sectionTitle(T("gp131.suggest.title"))
                VStack(spacing: 0) {
                    ForEach(Array(foods.enumerated()), id: \.element.id) { offset, food in
                        if offset > 0 { Divider() }
                        suggestionRow(food.product())
                    }
                }
                .surfaceCard()
            }
        }
    }

    private func suggestionRow(_ product: FoodProduct) -> some View {
        let detail: String = Z2SearchExtras.suggestionDetail(product)
        return Button {
            searchFocused = false
            selected = product
        } label: {
            HStack(spacing: style.spacing.s) {
                VStack(alignment: .leading, spacing: style.spacing.xs) {
                    Text(product.name)
                        .font(.body.weight(.semibold))
                        .foregroundColor(style.primaryText.color)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(detail)
                        .font(.footnote.monospacedDigit())
                        .foregroundColor(style.secondaryText.color)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: style.spacing.s)
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                    .foregroundColor(style.kcalAccent.color)
                    .frame(minWidth: Z2SearchExtras.minTap, minHeight: Z2SearchExtras.minTap)
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: Z2SearchExtras.minTap, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, style.spacing.xs)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(product.name + ", " + detail)
        .accessibilityHint(T("gp131.suggest.a11y"))
        .accessibilityAddTraits(.isButton)
    }

    /// D257: die zwei Chips; Tippfläche mindestens 44 pt, wächst mit großer Schrift, Auswahl für VoiceOver.
    private var chipRow: some View {
        HStack(spacing: style.spacing.s) {
            ForEach(Z2SearchChip.allCases) { item in
                let on: Bool = chip == item
                Button {
                    Z2Motion.change { chip = Z2SearchChip.toggled(chip, tapped: item) }
                } label: {
                    Text(T(Stage2Wording.key(item.titleKey)))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(on ? style.background.color : style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, style.spacing.m)
                        .frame(minHeight: 44)
                        .background(Capsule().fill(on ? style.primaryText.color : style.secondaryText.color.opacity(0.15)))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
            Spacer(minLength: 0)
        }
    }

    /// D257: leerer Zustand eines Chips, gleiche Gestalt wie der leere Zustand der Liste „Gemerkt“ (D62/D248).
    private func chipEmptyState(_ item: Z2SearchChip) -> some View {
        VStack(spacing: style.spacing.s) {
            Image(systemName: item.emptySymbol)
                .font(.system(size: 36))
                .foregroundColor(style.secondaryText.color)
                .accessibilityHidden(true)
            Text(T(item.emptyKey))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, style.spacing.l)
    }

    // MARK: Reiter

    private func createRow(_ titleKey: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(T(titleKey), systemImage: symbol)
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .surfaceCard()
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var dishesContent: some View {
        createRow("ns.search.createDish", symbol: "plus") { searchFocused = false; createDish = true }
        if ownDishes.isEmpty {
            note(T("ns.search.dishes.empty"))
        } else {
            VStack(spacing: 0) {
                ForEach(Array(ownDishes.enumerated()), id: \.element.persistentModelID) { offset, dish in
                    if offset > 0 { Divider() }
                    let meal: Meal = dish.portionMeal(date: BookingDraft().date)
                    foodRow(title: dish.name,
                            detail: "\(meal.kcalText) · \(meal.proteinCompact) \(T("macro.proteinShort"))",
                            isSaved: nil,
                            onTap: { portion = PortionDraft(meal: dish.portionMeal(date: BookingDraft().date)) },
                            onBookmark: nil)
                }
            }
            .surfaceCard()
        }
    }

    @ViewBuilder
    private var foodsContent: some View {
        createRow("ns.search.createFood", symbol: "plus") { searchFocused = false; createFoodName = ""; createFood = true }
        if ownFoods.isEmpty {
            note(T("ns.search.foods.empty"))
        } else {
            VStack(spacing: 0) {
                ForEach(Array(ownFoods.enumerated()), id: \.element.persistentModelID) { offset, food in
                    if offset > 0 { Divider() }
                    foodRow(title: food.displayName, detail: food.per100Text, isSaved: nil,
                            onTap: { amountFood = food }, onBookmark: nil)
                }
            }
            .surfaceCard()
        }
    }

    @ViewBuilder
    private var savedContent: some View {
        let all: [FavoriteMeal] = FavoriteOrder.sorted(favorites).filter { $0 !== pendingRemoval && !UndoBar.shared.hides($0) }
        let savedFoods: [OwnFood] = ownFoods.filter { !UndoBar.shared.hides($0) }
        if pendingRemoval != nil { undoRow }
        if Z2SavedCards.isOn(), !all.isEmpty || !savedFoods.isEmpty {
            // GP-0108 (D278): Stufe 2 zeigt Karten mit Werten; Löschen über die eine Leiste (UndoBar).
            Z2SavedCardsView(meals: all, foods: savedFoods,
                             onChooseMeal: { portion = FavoriteTap.portion(for: $0, date: BookingDraft().date) },
                             onDeleteMeal: { removeLater($0) },
                             onChooseFood: { amountFood = $0 },
                             onEditFood: { editingSavedFood = $0 },
                             onDeleteFood: { food in
                                 Z2Motion.change { UndoBar.deleteLater([food], text: T("ns.own.foodRemoved"), in: context) }
                             })
        } else if all.isEmpty {
            // D62 (Leitbild Nr. 56): leerer Zustand mit Symbol, damit klar ist, wo man speichert.
            VStack(spacing: style.spacing.s) {
                Image(systemName: "bookmark")
                    .font(.system(size: 36))
                    .foregroundColor(style.secondaryText.color)
                    .accessibilityHidden(true)
                Text(T(Stage2Wording.key("ns.search.saved.empty")))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, style.spacing.l)
        } else {
            savedCard(all)
        }
    }

    private func savedCard(_ saved: [FavoriteMeal]) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            sectionTitle(T(Stage2Wording.key("ns.search.saved")))
            VStack(spacing: 0) {
                ForEach(Array(saved.enumerated()), id: \.element.persistentModelID) { offset, favorite in
                    if offset > 0 { Divider() }
                    foodRow(title: favorite.name,
                            detail: "\(favorite.kcalText) · \(favorite.proteinCompact) \(T("macro.proteinShort"))",
                            isSaved: true,
                            onTap: { portion = FavoriteTap.portion(for: favorite, date: BookingDraft().date) },
                            onBookmark: { removeLater(favorite) })
                }
            }
            .surfaceCard()
        }
    }

    /// D79: Zeile „Entfernt · Rückgängig“ über der Liste, solange das Löschen noch aussteht.
    private var undoRow: some View {
        HStack {
            Text(T(Stage2Wording.key("ns.saved.removed")))
                .font(.subheadline)
                .foregroundColor(style.primaryText.color)
            Spacer(minLength: style.spacing.s)
            Button(T("ns.saved.undo")) {
                Z2Motion.change { pendingRemoval = nil }
            }
            .font(.subheadline.weight(.semibold))
        }
        .surfaceCard()
    }

    private func removeLater(_ favorite: FavoriteMeal) {
        commitRemoval()
        // D199: Stufe 2 nutzt die eine Leiste unten (8 Sekunden) statt der Zeile über der Liste.
        if UndoBar.isActive() {
            Z2Motion.change { UndoBar.deleteLater([favorite], text: T("ns.saved.removed"), in: context) }
            return
        }
        Z2Motion.change { pendingRemoval = favorite }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(5))
            if pendingRemoval === favorite { commitRemoval() }
        }
    }

    private func commitRemoval() {
        guard let favorite = pendingRemoval else { return }
        pendingRemoval = nil
        EntryService(context: context).removeAndSave(favorite)
    }

    private func recentCard(_ recent: [Meal]) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            sectionTitle(T("ns.search.recent"))
            VStack(spacing: 0) {
                ForEach(Array(recent.enumerated()), id: \.element.persistentModelID) { offset, meal in
                    if offset > 0 { Divider() }
                    foodRow(title: meal.name,
                            detail: NewSearchLogic.recentDetail(
                                values: "\(meal.kcalText) · \(meal.proteinCompact) \(T("macro.proteinShort"))",
                                date: meal.date),
                            isSaved: isSaved(name: meal.name),
                            onTap: { portion = PortionDraft(meal: meal.repeated(at: BookingDraft().date)) },
                            onBookmark: { Favorites.toggle(meal, favorites: favorites, in: context) })
                }
            }
            .surfaceCard()
        }
    }

    private var describeRow: some View {
        Button {
            searchFocused = false
            showDescribe = true
        } label: {
            HStack(spacing: style.spacing.m) {
                Image(systemName: "text.bubble")
                    .font(.title3)
                    .foregroundColor(style.kcalAccent.color)
                    .frame(width: 32)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: style.spacing.xs) {
                    Text(T("ns.search.describe"))
                        .font(.headline)
                        .foregroundColor(style.primaryText.color)
                    Text(T("ns.search.describe.d"))
                        .font(.subheadline)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: style.spacing.s)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundColor(style.secondaryText.color)
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .surfaceCard()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Beim Tippen

    @ViewBuilder
    private var typingContent: some View {
        let current: NewSearchLogic.ResultsState = state
        switch current {
        case .hidden:
            EmptyView()
        case .tooShort:
            note(T("ns.search.tooShort"))
        case .loading:
            note(T("ns.search.loading"))
        case .results:
            if NewSearchLogic.showsOfflineNote(query: query, offline: offline, isLoading: isLoading, hitCount: hitCount) {
                note(T("ns.search.offlineNote"))
            }
            resultsCard
        case .empty:
            note(T("ns.search.empty", NewSearchLogic.trimmed(query)))
            createRow("ns.search.createNamed", symbol: "plus") {
                searchFocused = false
                createFoodName = NewSearchLogic.trimmed(query)
                createFood = true
            }
        case .offline:
            note(T(Stage2Wording.key("ns.search.offline")))
        }
        if NewSearchLogic.offersDescribeInResults(current) {
            describeRow
        }
    }

    private var resultsCard: some View {
        let own: [OwnFood] = matchingOwnFoods
        let basics: [FoodProduct] = basicHits
        let online: [FoodProduct] = onlineHits
        return VStack(alignment: .leading, spacing: style.spacing.s) {
            sectionTitle(own.isEmpty ? T("ns.search.hits") : T("ns.search.mine"))
            VStack(spacing: 0) {
                ForEach(Array(own.enumerated()), id: \.element.persistentModelID) { offset, food in
                    if offset > 0 { Divider() }
                    foodRow(title: food.displayName, detail: food.per100Text, isSaved: nil,
                            onTap: { amountFood = food }, onBookmark: nil, origin: .forOwn())
                }
                // Platz für die deutsche Lebensmittel-Suche (Paket P9): ihre Treffer kommen hier vor den Treffern
                // aus Open Food Facts hinein, in deutscher Reihenfolge.
                ForEach(Array(basics.enumerated()), id: \.element.id) { offset, product in
                    if offset > 0 || !own.isEmpty { Divider() }
                    productRow(product)
                }
                ForEach(Array(online.enumerated()), id: \.element.id) { offset, product in
                    if offset > 0 || !own.isEmpty || !basics.isEmpty { Divider() }
                    productRow(product)
                }
            }
            .surfaceCard()
            let more: Int = NewSearchLogic.moreOnlineCount(total: results.count, showsAll: showsAllOnline)
            if more > 0 {
                Button {
                    showsAllOnline = true
                } label: {
                    Text(T("ns.search.more", more))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(SurfaceSecondaryButtonStyle())
            }
            if !online.isEmpty {
                Text(T("food.footer"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private func productRow(_ product: FoodProduct) -> some View {
        if Z2SearchHit.isOn() {
            // GP-0124 (D286, nur Stufe 2): Zeile mit Portion und kcal, Plus trägt direkt ein.
            let meal: Meal = savedCandidate(product)
            Z2SearchHitRow(product: product, isSaved: isSaved(name: meal.name),
                           onOpen: { searchFocused = false; selected = product },
                           onAdd: { quickAdd(product) },
                           onBookmark: { Favorites.toggle(meal, favorites: favorites, in: context) })
        } else {
            stage1ProductRow(product)
        }
    }

    private func stage1ProductRow(_ product: FoodProduct) -> some View {
        let detail: String = product.unit == .milliliters
            ? T("food.per100ml", Int(product.kcal100), Int(product.protein100.rounded()))
            : T("food.per100", Int(product.kcal100), Int(product.protein100.rounded()))
        let subtitle: String = product.brand.isEmpty ? detail : "\(product.brand) · \(detail)"
        let meal: Meal = savedCandidate(product)
        return foodRow(title: product.name, detail: subtitle, isSaved: isSaved(name: meal.name),
                       onTap: { selected = product },
                       onBookmark: { Favorites.toggle(meal, favorites: favorites, in: context) },
                       origin: .forProduct(id: product.id))
    }

    // MARK: Bausteine

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.title3.weight(.bold))
            .foregroundColor(style.primaryText.color)
            .accessibilityAddTraits(.isHeader)
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(.subheadline)
            .foregroundColor(style.secondaryText.color)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Eine Zeile: Name, eine Zeile Werte, rechts das Lesezeichen (nil = ohne Lesezeichen).
    private func foodRow(title: String, detail: String, isSaved: Bool?, onTap: @escaping () -> Void,
                         onBookmark: (() -> Void)?, origin: Z2SearchOrigin? = nil) -> some View {
        HStack(spacing: style.spacing.s) {
            Button(action: onTap) {
                VStack(alignment: .leading, spacing: style.spacing.xs) {
                    Text(title)
                        .font(.body.weight(.semibold))
                        .foregroundColor(style.primaryText.color)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    Text(detail)
                        .font(.footnote.monospacedDigit())
                        .foregroundColor(style.secondaryText.color)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    // GP-0023: Herkunfts-Etikett, nur mit Schalter Stufe 2.
                    if let origin, Z2SearchOrigin.isShown() {
                        Text(T(origin.textKey))
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(style.secondaryText.color)
                            .padding(.horizontal, style.spacing.s)
                            .padding(.vertical, 2)
                            .overlay(Capsule().stroke(style.secondaryText.color.opacity(0.5), lineWidth: 1))
                            .accessibilityLabel(T("z2.origin.a11y", T(origin.textKey)))
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if let onBookmark, let isSaved {
                Button(action: onBookmark) {
                    Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                        .font(.title3)
                        .foregroundColor(isSaved ? style.kcalAccent.color : style.secondaryText.color)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isSaved ? T(Stage2Wording.key("ns.search.unsave")) : T(Stage2Wording.key("ns.search.save")))
            }
        }
        .padding(.vertical, style.spacing.xs)
    }

    // MARK: Lesezeichen

    private func isSaved(name: String) -> Bool {
        let k: String = NewSearchLogic.key(name)
        return favorites.contains { $0.key == k }
    }

    /// Mahlzeit, die als Lesezeichen gemerkt wird: die übliche Portion des Treffers.
    private func savedCandidate(_ product: FoodProduct) -> Meal {
        product.diaryMeal(amount: product.defaultGrams, date: .now)
    }

    // MARK: Suche

    private func runSearch() async {
        showsAllOnline = false
        let q: String = NewSearchLogic.trimmed(query)
        guard NewSearchLogic.canSearchOnline(q) else {
            results = []
            isLoading = false
            offline = false
            return
        }
        // Kurz warten: beim weiteren Tippen wird diese Aufgabe ersetzt und nichts gesendet.
        try? await Task.sleep(nanoseconds: 450_000_000)
        if Task.isCancelled { return }
        isLoading = true
        offline = false
        do {
            // Eine Strichcode-Nummer im Suchfeld wird direkt nachgeschlagen, wie in der bisherigen Suche.
            let found: [FoodProduct]
            if OpenFoodFacts.isValidBarcode(q) {
                found = [try await OpenFoodFacts.product(code: q, language: language)]
            } else {
                found = try await OpenFoodFacts.search(q, language: language, region: Locale.current.region?.identifier)
            }
            if Task.isCancelled { return }
            results = OpenFoodFacts.dietOrdered(found, diet: OnboardingStore.load()[NewQuestionnaire.dietID])
            isLoading = false
        } catch OpenFoodFacts.LookupError.notFound {
            if Task.isCancelled { return }
            results = []
            isLoading = false
        } catch {
            if Task.isCancelled { return }
            results = []
            offline = true
            isLoading = false
        }
    }

    // MARK: Beschreiben

    private var remainingKcal: Double {
        let today: Date = Calendar.current.startOfDay(for: .now)
        let target: Double = planStore.plan?.kcalTarget(on: today) ?? 2500
        return target - meals.on(today).totals.kcal
    }

    private var remainingProtein: Double {
        let today: Date = Calendar.current.startOfDay(for: .now)
        let target: Double = planStore.plan?.proteinTarget(on: today) ?? 120
        return target - meals.on(today).totals.protein
    }

    /// Text-Schätzung als Eintrag mit Spanne (angezeigt eine Zahl mit „ca.“), wie im Blatt „Hinzufügen“.
    private func describedMeal(_ analysis: MealAnalysis, text: String) -> Meal {
        let t = analysis.total
        let span: PlateSpan = MealEstimate.plateSpan(for: analysis)
        let name: String = analysis.mealName.isEmpty ? text : analysis.mealName
        let meal = Meal(date: BookingDraft().date, name: name, kcal: MealEstimate.rounded(t.kcal),
                        protein: t.protein, carbs: t.carbs, fat: t.fat, confidence: span.shown.rawValue, items: analysis.items,
                        origin: .text, kcalLow: span.low, kcalHigh: span.high, proteinLow: span.proteinLow,
                        proteinHigh: span.proteinHigh)
        meal.proteinConfidence = span.proteinShown.rawValue
        return meal
    }

    // MARK: Buchen

    private func queue(_ meal: Meal) {
        queued = meal
    }

    /// Wird aufgerufen, wenn ein Mengen-Blatt ganz geschlossen ist: erst jetzt buchen.
    private func flushQueued() {
        guard let meal = queued else { return }
        queued = nil
        requestBooking(meal)
    }

    /// Wie im Strichcode-Ablauf: Doppeltipp bucht einmal, Konfliktfälle am Zieltag zuerst klären.
    private func requestBooking(_ meal: Meal) {
        guard BookingGuard.shared.claimTap(meal.bookingTapKey) else { return }
        let target = BookingDraft()
        let kind: DayConflict = DayConflict.check(dayMeals: meals.on(target.day))
        if kind != .none {
            pendingMeal = meal
            conflict = BookingConflict(kind: kind, day: target.day)
            return
        }
        book(meal, resolution: .none)
    }

    /// GP-0124 (D286): Plus in der Trefferzeile. Gleicher Weg wie die Mengen-Auswahl (Doppeltipp-Schutz, Konfliktfälle,
    /// `Booking.commit`); ohne Konflikt bleibt das Blatt offen, Rückgängig steht in der einen Leiste.
    private func quickAdd(_ product: FoodProduct) {
        let target = BookingDraft()
        let meal: Meal = Z2SearchHit.quickMeal(product, date: target.date)
        guard DayConflict.check(dayMeals: meals.on(target.day)) == .none else {
            requestBooking(meal)
            return
        }
        guard BookingGuard.shared.claimTap(meal.bookingTapKey) else { return }
        let booked: [Meal] = Booking.commit([meal], day: target.day, slotID: target.slotID, date: target.date,
                                            resolution: .none, context: context)
        guard !booked.isEmpty else { return }
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
    }

    private func book(_ meal: Meal, resolution: Booking.Resolution) {
        let draft = BookingDraft()
        let booked: [Meal] = Booking.commit([meal], day: draft.day, slotID: draft.slotID, date: draft.date,
                                            resolution: resolution, context: context)
        guard !booked.isEmpty else { return }
        if !UndoBar.isActive() { Haptics.success() }  // GP-0085 (D255): Stufe 2 meldet das Speichern über Z2Haptics
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        dismiss()
        onFinished()
    }
}

/// „Mit Worten beschreiben“: der vorhandene Text-Ablauf (`TextEntrySection`), hier in einem eigenen kleinen Blatt.
/// Das Blatt schließt sich nach der Schätzung; gebucht wird danach vom Suchen-Blatt.
private struct NewDescribeSheet: View {
    @Environment(\.dismiss) private var dismiss
    let remainingKcal: Double
    let remainingProtein: Double
    let onEstimate: (MealAnalysis, String) -> Void

    var body: some View {
        NavigationStack {
            Form {
                TextEntrySection(remainingKcal: remainingKcal, remainingProtein: remainingProtein) { analysis, text in
                    onEstimate(analysis, text)
                    dismiss()
                }
            }
            .navigationTitle(T("ns.search.describe"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
            }
        }
    }
}

/// Reiter des Suchen-Blatts bei leerem Feld (D25).
enum NewSearchTab: String, CaseIterable, Identifiable {
    case all, dishes, foods, saved
    var id: String { rawValue }
    var titleKey: String { "ns.search.tab.\(rawValue)" }
}
