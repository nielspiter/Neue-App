import SwiftUI
import SwiftData
import PhotoCore

/// GP-0294 (Soll-Video 9.12.2026, Paket 4): Reiter „Mahlzeiten“. Suchen in früheren Mahlzeiten, Gemerktes und zuletzt
/// Gegessenes mit einem Tipp für heute wieder eintragen, oben ein Knopf „Mahlzeit eintragen“ (öffnet das Eintragen-Blatt).
/// Zahlen in den Zeilen nur wie auf „Heute“ (`EntryNumbers.inRows`). Farben und Maße aus `SurfaceStyle` (Test D276).
struct Z2MealsTabView: View {
    var onAdd: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    @Query(sort: \FavoriteMeal.created, order: .reverse) private var favorites: [FavoriteMeal]
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @State private var query = ""
    private static let fade: CGFloat = 48
    @State private var confirmation: String?
    @AppStorage(Z2PreviewFlags.mealsKey) private var previewMealsOld = false
    @AppStorage(Z2PreviewFlags.mealsVariantKey) private var previewMealsVariant = ""
    /// Balken je Mahlzeit (Platz 1 und 2); die @AppStorage-Werte lösen das Neuzeichnen aus.
    private var previewMeals: Bool { _ = (previewMealsOld, previewMealsVariant); return Z2PreviewFlags.meals() }
    private var mealsRank2: Bool { _ = (previewMealsOld, previewMealsVariant); return Z2PreviewFlags.mealsVariant() == .rank2 }
    /// GP-0351 (Vorschau „Zuletzt gegessen“): Abschnitt im Verbund; der Wert löst das Neuzeichnen aus.
    @AppStorage(Z2PreviewFlags.mealsRecentKey) private var previewRecentRaw = false
    private var previewRecent: Bool { _ = previewRecentRaw; return Z2PreviewFlags.mealsRecent() }
    private var mealsRank3: Bool { _ = (previewMealsOld, previewMealsVariant); return Z2PreviewFlags.mealsVariant() == .rank3 }
    /// GP-0335: gewählter Reiter; zu Beginn die Tageszeit von jetzt.
    @State private var timeTab: TodayTimeGroups.Kind = TodayTimeGroups.kind(for: .now)
    @Environment(\.dynamicTypeSize) private var typeSize
    /// GP-0355 (Video 10.12., E13): „Passt noch in deinen Tag“ und „Heute noch … offen“ nur über das Archiv.
    @AppStorage(Z2Archive.Item.mealsFits.key) private var archiveFits = false
    /// E14: Übersicht Frühstück, Mittag, Abend, Zwischendurch, jede mit „Eintragen“ (Blatt für diese Mahlzeit).
    @State private var mealAdd: Z2MealGroups.AddTarget?
    @AppStorage(MealSlots.storageKey) private var slotsRaw = ""
    /// Aufgeklappte Tageszeiten („Weitere“) und „Gemerkt“.
    @State private var expandedKinds: Set<TodayTimeGroups.Kind> = []
    @State private var savedOpen = false
    /// GP-0356 (Auswahl 13.12., Punkt 4): Reiter Alle, Zuletzt, Gemerkt unter dem Suchfeld (wie Platz 4).
    @State private var listTab: Z2MealsTab.ListTab = .all
    @State private var listTabOpen = false
    /// GP-0370: geöffnete Planen-Seite und was sie öffnet.
    @State private var steps = PageSteps()
    /// GP-0374: Strichcode direkt aus dem Suchfeld.
    @State private var showBarcode = false
    @State private var dayAsk = DayAsk()
    /// Ab Werk (ohne Vorschau-Plätze 2/3 und ohne „Zuletzt gegessen“-Vorschau) gilt die Auswahl des Inhabers vom 13.12.
    private var usesListTabs: Bool { !mealsRank2 && !mealsRank3 && !previewRecent }
    /// Neue Gestaltung zum Testen: eine Zeile je Gericht, nur die Tageszeit von jetzt offen (`Z2BoldMeals`).
    @AppStorage(LookVariant.defaultsKey) private var lookVariant = LookVariant.classic.rawValue
    private var isBold: Bool { usesListTabs && LookVariant.isBold(lookVariant) }
    @State private var listArea: CGSize = .zero
    @State private var scrollTarget: String?
    /// Frühere Gerichte für „Passt noch“: in Platz 3 nur aus dem gewählten Reiter.
    private var fittingSource: [Meal] { mealsRank3 ? Z2MealsTab.inKind(shownRecent, kind: timeTab) : shownRecent }
    private var style: SurfaceStyle { SurfaceStyle.current }

    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
    }
    private var showsNumbers: Bool { EntryNumbers.inRows(gate) }
    private var shownFavorites: [FavoriteMeal] { favorites.filter { Z2MealsTab.matches($0.name, query: query) } }
    private var shownRecent: [Meal] { Z2MealsTab.recent(meals, query: query) }
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]
    /// GP-0300: heute schon gegessen und was noch frei ist (Rest sinkt sofort nach dem Eintragen, @Query).
    private var eatenToday: Double { meals.on(.now).totals.kcal }
    private var room: Double? {
        guard showsNumbers, let plan = planStore.plan else { return nil }
        let range: Z2TargetRange.Range? = Z2TargetRange.isOn()
            ? Z2TargetRange.current(plan: plan, latest: Z2TargetRange.weighing(weights.first), protection: gate.protection)
            : nil
        return Z2MealsTab.room(eatenToday: eatenToday,
                               top: Z2MealsTab.dayTop(range: range, planTarget: plan.kcalTarget(on: .now)))
    }

    var body: some View {
        NavigationStack(path: $steps.path) {
            List {
                titleRow
                    .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                searchField
                    .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                // GP-0356: ab Werk oben nur Suchfeld und Reiter (Platz 4); Eintragen je Tageszeit weiter unten.
                if !usesListTabs {
                    Button(action: onAdd) {
                        Label(T("gp294.add"), systemImage: "plus")
                    }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                    .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                }
                if let confirmation {
                    Label(confirmation, systemImage: "checkmark.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(style.balanceGood.color)
                        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                }
                if let room {
                    if mealsRank2 {
                        // GP-0329 (Vorschau „Mahlzeiten Platz 2“): großes Band „Heute noch offen“.
                        roomBanner(room)
                            .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                    } else if archiveFits {
                        Label(Z2Units.sentence("gp300.meals.room", Z2Balance.energy(room)), systemImage: "gauge.with.needle")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(style.primaryText.color)
                            .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                    }
                }
                if mealsRank3 && !shownRecent.isEmpty {
                    timeTabs
                    if Z2MealsTab.inKind(shownRecent, kind: timeTab).isEmpty {
                        Text(query.isEmpty ? T("gp335.emptyTab") : T("gp294.noMatch"))
                            .font(.footnote)
                            .foregroundColor(style.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                            .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                    }
                }
                if archiveFits, let room {
                    let fitting: [Meal] = Z2MealsTab.fitting(fittingSource, room: room)
                    if !fitting.isEmpty {
                        sectionTitle(T("gp300.meals.fits"))
                        ForEach(fitting) { meal in
                            row(name: meal.name, detail: meal.kcalText, kcal: meal.kcal) {
                                again(meal.repeated())
                            }
                        }
                    }
                }
                // GP-0351 (Vorschau): „Zuletzt gegessen“ zwischen „Passt noch in deinen Tag“ und den Tageszeiten, nur ohne Suche.
                let lastEaten: [Meal] = shownLastEaten
                if !lastEaten.isEmpty {
                    sectionTitle(T("gp294.recent"))
                    ForEach(lastEaten) { meal in
                        row(name: meal.name, detail: showsNumbers ? meal.kcalText : nil, kcal: meal.kcal) {
                            again(meal.repeated())
                        }
                    }
                }
                if usesListTabs {
                    listTabsBlock
                    // GP-0374: „Alle“ zeigt die Tageszeiten, „Zuletzt“ und „Gemerkt“ ihre Liste.
                } else if !shownFavorites.isEmpty {
                    sectionTitle(T("gp294.saved"))
                    // GP-0355 (F17): kurz, „Weitere“ klappt auf.
                    ForEach(Z2ShortList.shown(shownFavorites, expanded: savedOpen)) { favorite in
                        row(name: favorite.name, detail: showsNumbers ? favorite.kcalText : nil, kcal: favorite.kcal) {
                            again(favorite.booking())
                        }
                    }
                }
                if !usesListTabs {
                    moreRow(Z2ShortList.moreCount(total: shownFavorites.count, expanded: savedOpen)) {
                        Z2Motion.change { savedOpen = true }
                    }
                }
                if !mealsRank3, !isBold, !usesListTabs || listTab == .all {
                    // GP-0355 (Video 10.12., E14): Übersicht Frühstück, Mittag, Abend, Zwischendurch (immer alle vier,
                    // beim Suchen nur die mit Treffern), je mit „Eintragen“ und den früheren Gerichten dieser Tageszeit.
                    ForEach(overviewGroups(lastEaten)) { group in
                        slotHeader(group.kind)
                        // GP-0371: leer nur melden, wenn es zu dieser Tageszeit wirklich nichts gibt (nicht, wenn es oben steht).
                        if group.meals.isEmpty, !hasAnyMeal(of: group.kind) {
                            Text(T("gp355b.meals.slotEmpty"))
                                .font(.footnote)
                                .foregroundColor(style.secondaryText.color)
                                .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                        }
                        let open: Bool = expandedKinds.contains(group.kind)
                        let shown: [Meal] = Z2ShortList.shown(group.meals, expanded: open)
                        // Der nächste Kopf bringt mit seiner Tippfläche schon Luft mit: zusammen rund 32 Punkt bis zu seiner Schrift.
                        let isLastGroup: Bool = group.kind == overviewGroups(lastEaten).last?.kind
                        ForEach(shown) { meal in
                            row(name: meal.name, detail: showsNumbers ? meal.kcalText : nil, kcal: meal.kcal,
                                edge: (meal.id == shown.first?.id, meal.id == shown.last?.id),
                                gapAfter: isLastGroup ? style.spacing.l : style.spacing.xs) {
                                again(meal.repeated())
                            }
                        }
                        moreRow(Z2ShortList.moreCount(total: group.meals.count, expanded: open)) {
                            Z2Motion.change { expandedKinds.formUnion([group.kind]) }
                        }
                    }
                    if usesListTabs { savedOnlyRows }
                } else if mealsRank3, !shownRecent.isEmpty {
                    // GP-0300: frühere Mahlzeiten nach Tageszeit (Verbund mit „Passt noch in deinen Tag“).
                    // GP-0335: in Platz 3 nur die Gruppe des gewählten Reiters (`byTimeSource`).
                    ForEach(Z2MealsTab.byTimeOfDay(byTimeSource(lastEaten))) { group in
                        sectionTitle(T(group.kind.titleKey))
                        ForEach(group.meals) { meal in
                            row(name: meal.name, detail: showsNumbers ? meal.kcalText : nil, kcal: meal.kcal) {
                                again(meal.repeated())
                            }
                        }
                    }
                }
                // GP-0355 (E14): ohne Suche zeigt die Übersicht die vier Tageszeiten mit „Eintragen“; die Karte nur in
                // Platz 3 oder wenn die Suche nichts findet.
                if shownFavorites.isEmpty && shownRecent.isEmpty && (mealsRank3 || !query.isEmpty) {
                    Z2EmptyStateCard(symbol: "fork.knife",
                                     sentence: query.isEmpty ? T("gp294.empty") : T("gp294.noMatch"),
                                     buttonTitle: query.isEmpty ? T("gp294.add") : nil, buttonSymbol: "plus",
                                     action: query.isEmpty ? onAdd : nil)
                        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
                }
                // GP-0370 (P3): Wochenplan, Einkaufsliste und feste Mahlzeiten standen nur tief im Profil.
                if usesListTabs, !isBold, showsPlan {
                    sectionTitle(T("gp370.plan.title"))
                    planCard
                }
                Z2BottomRoom()
                    .id(Z2BoldMeals.rowID(Z2BoldMeals.endID))
            }
            .listStyle(.plain)
            .modifier(Z2BoldMealsScroll(target: $scrollTarget))
            .dayAsk(dayAsk)
            // GP-0372: einzeilige Überschriften ohne die übliche Mindesthöhe von 44 pt; Knöpfe bringen ihre Höhe selbst mit.
            .environment(\.defaultMinListRowHeight, 1)
            .scrollContentBackground(.hidden)
            .background { if isBold { Z2BoldMealsArea(size: $listArea) } }
            .background(style.background.color)
            .z2BottomFade(height: Self.fade)
            .scrollDismissesKeyboard(.immediately)
            .navigationTitle(T("gp294.tab"))
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showBarcode) { NewBarcodeFlowView(onFinished: { showBarcode = false }) }
            .pageSteps()
            .navigationDestination(for: Meal.self) { meal in MealDetailView(meal: meal) }
            .sheet(item: $mealAdd) { target in
                QuickAddView(day: target.day, slotID: target.slotID, offersDishList: isBold)
            }
        }
        .environment(steps)
    }

    // MARK: GP-0383 Tellerstücke

    /// Titel und rechts der Teller von heute: Ein Tipp auf das Plus legt das Stück darauf.
    @ViewBuilder private var titleRow: some View {
        if isBold { boldTitleRow } else { classicTitleRow }
    }

    /// Neue Gestaltung: rechts in Worten, was heute schon gegessen ist. Ist neben dem Titel kein Platz, steht es darunter.
    private var boldTitleRow: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: style.spacing.m) {
                Z2PageTitle(T("gp294.tab"))
                Spacer(minLength: 0)
                todayEaten(.trailing)
            }
            VStack(alignment: .leading, spacing: style.spacing.s) {
                Z2PageTitle(T("gp294.tab"))
                todayEaten(.leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Dieselbe Tageszahl wie auf „Heute“ (mit „ca.“, sobald eine Schätzung dabei ist); nur, wo Zahlen gezeigt werden.
    @ViewBuilder private func todayEaten(_ side: HorizontalAlignment) -> some View {
        let today: [Meal] = boldToday
        if showsNumbers, !today.isEmpty {
            let words: String = T("z2b.meals.today")
            let amount: String = ApproxDisplay.kcalText(today.totals.kcal, estimate: today.hasEstimates)
            let names: String = today.map(\.name).joined(separator: ", ")
            VStack(alignment: side, spacing: 0) {
                Text(verbatim: words)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(style.secondaryText.color)
                Text(verbatim: amount)
                    .font(.title3.weight(.bold))
                    .monospacedDigit()
                    .foregroundColor(style.primaryText.color)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: words))
            .accessibilityValue(Text(verbatim: amount + ". " + names))
        }
    }

    private var classicTitleRow: some View {
        HStack(spacing: style.spacing.m) {
            Z2PageTitle(T("gp294.tab"))
            Spacer(minLength: 0)
            if !typeSize.isAccessibilitySize, let plate = todayPlate {
                Z2PlateRing(plate: plate, side: 52, photos: Z2TodayPlate.photos(meals.on(.now)), isRunning: true)
                    .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Der Zielbereich von heute; nur, wo Zahlen gezeigt werden.
    private var plateRange: Z2TargetRange.Range? {
        guard showsNumbers, let plan = planStore.plan, Z2TargetRange.isOn() else { return nil }
        return Z2TargetRange.current(plan: plan, latest: Z2TargetRange.weighing(weights.first), protection: gate.protection)
    }

    /// Einmal um den Teller: das Ende des Zielbereichs, ohne Bereich das Tagesziel. `nil`: keine Zahlen, also keine Stücke.
    private var plateGoal: Double? {
        guard showsNumbers, let plan = planStore.plan else { return nil }
        return Z2MealsTab.dayTop(range: plateRange, planTarget: plan.kcalTarget(on: .now))
    }

    private var todayPlate: Z2PlateDay? {
        plateGoal.flatMap { Z2TodayPlate.make(meals.on(.now), goal: $0, range: plateRange) }
    }

    /// Das Gericht als Stück des Tagestellers, so breit wie seine Kalorien; ohne Zahlen das runde Foto.
    @ViewBuilder private func picture(name: String, kcal: Double?) -> some View {
        if let kcal, let goal = plateGoal, let turn = Z2MealPiece.turn(kcal: kcal, goal: goal) {
            Z2MealPiece(data: photo(of: name), name: name, turn: turn, isCompact: typeSize.isAccessibilitySize)
                // Abstand zur Trennlinie, zusätzlich zum Rand der Zeile.
                .padding(.vertical, Z2MealPiece.lineGap)
        } else {
            Z2FoodImage(data: photo(of: name), name: name)
        }
    }

    // MARK: GP-0374 Suchfeld

    /// Suchfeld als Kapsel in der Seite, rechts der Strichcode (wie im Blatt „Eintragen“).
    private var searchField: some View {
        HStack(spacing: style.spacing.s) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(style.secondaryText.color)
                .accessibilityHidden(true)
            TextField("", text: $query, prompt: Text(T(usesListTabs ? "gp356.meals.search" : "gp294.search"))
                .foregroundColor(style.secondaryText.color))
                .foregroundColor(style.primaryText.color)
                .submitLabel(.search)
                .autocorrectionDisabled()
                .accessibilityLabel(T(usesListTabs ? "gp356.meals.search" : "gp294.search"))
            if query.isEmpty {
                Button { showBarcode = true } label: {
                    Image(systemName: "barcode.viewfinder")
                        .font(.title3)
                        .foregroundColor(style.primaryText.color)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .accessibilityLabel(T(Stage2Wording.key(NewEntryChoice.barcode.titleKey)))
            } else {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(style.secondaryText.color)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .accessibilityLabel(T("gp374.search.clear"))
            }
        }
        .font(.body)
        .padding(.leading, style.spacing.m)
        .padding(.trailing, style.spacing.s)
        .frame(minHeight: 44)
        .background(style.card.color, in: RoundedRectangle(cornerRadius: style.buttonRadius, style: .continuous))
    }

    /// Gemerktes, das noch nie gegessen wurde: es hat keine Tageszeit und steht deshalb unter den Tageszeiten.
    @ViewBuilder private var savedOnlyRows: some View {
        let eaten: Set<String> = Set(shownRecent.map { Z2MealsTab.key($0.name) })
        let only: [FavoriteMeal] = shownFavorites.filter { !eaten.contains(Z2MealsTab.key($0.name)) }
        let shown: [FavoriteMeal] = Z2ShortList.shown(only, expanded: savedOpen)
        if !only.isEmpty {
            sectionTitle(T("gp294.saved"))
            ForEach(shown) { favorite in
                row(name: favorite.name, detail: showsNumbers ? favorite.kcalText : nil, kcal: favorite.kcal,
                    edge: (favorite.id == shown.first?.id, favorite.id == shown.last?.id)) {
                    again(favorite.booking())
                }
            }
            moreRow(Z2ShortList.moreCount(total: only.count, expanded: savedOpen)) {
                Z2Motion.change { savedOpen = true }
            }
        }
    }

    // MARK: GP-0370 Planen

    /// Drei Wege zum Vorplanen in einer Karte (Premium-Teil: `SettingsDestination` erklärt ihn ohne Abo).
    private var planCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Z2MealsTab.planPages, id: \.self) { page in
                Button {
                    steps.open(.settings(SettingsRoute(page: page)))
                } label: {
                    HStack(spacing: style.spacing.s) {
                        Image(systemName: page.symbol)
                            .font(.body)
                            .foregroundColor(style.secondaryText.color)
                            .frame(minWidth: 28)
                            .accessibilityHidden(true)
                        Text(T(Z2MealsTab.planTitleKey(page)))
                            .font(.body)
                            .foregroundColor(style.primaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: style.spacing.s)
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.semibold))
                            .foregroundColor(style.secondaryText.color)
                            .accessibilityHidden(true)
                    }
                    .frame(minHeight: 52)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                if page != Z2MealsTab.planPages.last { Divider() }
            }
        }
        .surfaceCard()
        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
    }

    // MARK: GP-0356 Reiter Alle, Zuletzt, Gemerkt

    /// Reiter (Reihenfolge `Z2MealsTab.listTabs`) und darunter die kurze Liste des gewählten Reiters, je Zeile ein Plus.
    @ViewBuilder private var listTabsBlock: some View {
        Z2Segments(items: Z2MealsTab.listTabs.map { Z2Segments.Item(value: $0, title: T($0.titleKey)) },
                   selection: listTab, onSelect: { new in
                       Z2Motion.change { listTab = new; listTabOpen = false }
                   })
        .accessibilityLabel(T("gp356.meals.tabs"))
        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
        let entries: [Z2MealsTab.Entry] = listTab == .all ? [] : listEntries
        if entries.isEmpty, listTab != .all {
            Text(T(query.trimmingCharacters(in: .whitespaces).isEmpty ? listTab.emptyKey : "gp294.noMatch"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
        }
        if isBold {
            boldList
        } else {
            let shown: [Z2MealsTab.Entry] = Z2ShortList.shown(entries, expanded: listTabOpen)
            ForEach(shown) { entry in
                listTabRow(entry, edge: (entry.id == shown.first?.id, entry.id == shown.last?.id))
            }
            moreRow(Z2ShortList.moreCount(total: entries.count, expanded: listTabOpen)) {
                Z2Motion.change { listTabOpen = true }
            }
        }
    }

    /// Wege zum Vorplanen: nur ohne Suche und nicht im Schutzfall.
    private var showsPlan: Bool {
        query.trimmingCharacters(in: .whitespaces).isEmpty && ProtectionGate.shows(.weekPlan, gate)
    }

    // MARK: Neue Gestaltung

    private var boldList: some View {
        let isSearching: Bool = !query.trimmingCharacters(in: .whitespaces).isEmpty
        let groups: [Z2BoldDishGroup] = listTab == .all ? boldTimeGroups : [boldTabGroup]
        return Z2BoldMeals(groups: groups, isSearching: isSearching,
                           canHint: listTab == .all,
                           showsPlan: showsPlan, screen: listArea, scrollTarget: $scrollTarget,
                           onAdd: { kind in
                               mealAdd = Z2MealGroups.addTarget(for: kind, day: Calendar.app.startOfDay(for: .now),
                                                                slots: MealSlots.decode(slotsRaw))
                           },
                           onPlan: { page in steps.open(.settings(SettingsRoute(page: page))) })
    }

    /// Die Tageszeiten in ihrer Reihenfolge, danach Gemerktes, das noch nie gegessen wurde.
    private var boldTimeGroups: [Z2BoldDishGroup] {
        let now: TodayTimeGroups.Kind = ScreenshotSupport.mealsKind ?? TodayTimeGroups.kind(for: .now)
        let recent: [Meal] = shownRecent.filter { !UndoBar.shared.hides($0) }
        // Beim Suchen zählen nur die Treffer, jeder mit Plus.
        let isSearching: Bool = !query.trimmingCharacters(in: .whitespaces).isEmpty
        let today: [TodayTimeGroups.Group] = isSearching ? [] : TodayTimeGroups.groups(of: boldToday)
        var out: [Z2BoldDishGroup] = overviewGroups([]).map { group in
            boldGroup(group, today: today.first { $0.kind == group.kind }, isNow: group.kind == now)
        }
        let eaten: Set<String> = Set(recent.map { Z2MealsTab.key($0.name) })
        let only: [FavoriteMeal] = shownFavorites.filter { !eaten.contains(Z2MealsTab.key($0.name)) }
        if !only.isEmpty {
            out.append(Z2BoldDishGroup(id: "saved", title: T("gp294.saved"), kind: nil,
                                       dishes: only.map { boldDish($0) }, opensByItself: recent.isEmpty))
        }
        return out
    }

    /// Einträge von heute in der Reihenfolge des Tages (wie auf „Heute“), ohne eben Gelöschtes.
    private var boldToday: [Meal] {
        meals.on(.now).filter { !UndoBar.shared.hides($0) }.sorted { $0.date < $1.date }
    }

    /// Eine Tageszeit: was heute eingetragen ist, und davon getrennt frühere Gerichte zum Wiedereintragen.
    private func boldGroup(_ group: TodayTimeGroups.Group, today: TodayTimeGroups.Group?, isNow: Bool) -> Z2BoldDishGroup {
        let title: String = T(Z2MealsTab.overviewTitleKey(group.kind))
        let eaten: [Meal] = today?.meals ?? []
        let again: [Meal] = Z2MealsTab.notEaten(group.meals, today: eaten)
        return Z2BoldDishGroup(id: group.kind.rawValue, title: title, kind: group.kind,
                               dishes: again.map { boldDish($0) },
                               eaten: eaten.map { boldEntry($0, slot: title) },
                               summary: today.map { eatenText($0) },
                               opensByItself: isNow)
    }

    /// „2 Mahlzeiten, 900 kcal“, mit einer Schätzung darin „ca. 950 kcal“; im Schutzfall und zahlenarm nur die Anzahl.
    private func eatenText(_ group: TodayTimeGroups.Group) -> String {
        let count: String = T(Z2BoldMealsLayout.countKey(group.meals.count), group.meals.count)
        guard showsNumbers else { return count }
        return count + ", " + ApproxDisplay.kcalText(group.totalKcal, estimate: group.hasEstimate)
    }

    /// Ein Eintrag von heute; Antippen öffnet ihn wie auf „Heute“.
    private func boldEntry(_ meal: Meal, slot: String) -> Z2BoldDish {
        Z2BoldDish(id: "eaten." + meal.id.uuidString, name: meal.name.isEmpty ? slot : meal.name,
                   detail: showsNumbers ? meal.kcalText : nil,
                   picture: { isMini in boldPicture(meal.name, own: meal, isMini: isMini) },
                   action: { steps.push(meal) })
    }

    /// „Zuletzt“ und „Gemerkt“: eine Liste ohne Überschrift, der Reiter nennt sie schon.
    private var boldTabGroup: Z2BoldDishGroup {
        let recent: [Meal] = shownRecent
        let saved: [FavoriteMeal] = shownFavorites
        let dishes: [Z2BoldDish] = listEntries.compactMap { entry -> Z2BoldDish? in
            switch entry.source {
            case .recent: return recent.first { Z2MealsTab.key($0.name) == entry.id }.map { boldDish($0) }
            case .saved: return saved.first { Z2MealsTab.key($0.name) == entry.id }.map { boldDish($0) }
            }
        }
        return Z2BoldDishGroup(id: "tab." + listTab.rawValue, title: "", kind: nil, dishes: dishes)
    }

    private func boldDish(_ meal: Meal) -> Z2BoldDish {
        Z2BoldDish(id: Z2MealsTab.key(meal.name), name: meal.name, detail: showsNumbers ? meal.kcalText : nil,
                   picture: { isMini in boldPicture(meal.name, own: meal, isMini: isMini) },
                   action: { again(meal.repeated()) })
    }

    private func boldDish(_ favorite: FavoriteMeal) -> Z2BoldDish {
        Z2BoldDish(id: Z2MealsTab.key(favorite.name), name: favorite.name,
                   detail: showsNumbers ? favorite.kcalText : nil,
                   picture: { isMini in boldPicture(favorite.name, own: nil, isMini: isMini) },
                   action: { again(favorite.booking()) })
    }

    /// Dieselbe Wahl wie `photo(of:)`, aber verkleinert und zwischengespeichert. Das eigene Foto zuerst: So wird meistens
    /// kein anderer Eintrag gelesen.
    private func boldPicture(_ name: String, own: Meal?, isMini: Bool) -> UIImage? {
        if let own, let image = Z2PlateImages.dish(own.id.uuidString, isMini: isMini, load: { own.photo }) { return image }
        let key: String = Z2MealsTab.key(name)
        guard !key.isEmpty else { return nil }
        if let other = meals.first(where: { Z2MealsTab.key($0.name) == key && $0.photo != nil }) {
            return Z2PlateImages.dish(other.id.uuidString, isMini: isMini, load: { other.photo })
        }
        guard let saved = favorites.first(where: { Z2MealsTab.key($0.name) == key && $0.photo != nil }) else { return nil }
        return Z2PlateImages.dish("saved-\(key)-\(saved.created.timeIntervalSince1970)", isMini: isMini, load: { saved.photo })
    }

    private var listEntries: [Z2MealsTab.Entry] {
        Z2MealsTab.entries(for: listTab, recent: shownRecent.map(\.name), saved: shownFavorites.map(\.name))
    }

    private func hasAnyMeal(of kind: TodayTimeGroups.Kind) -> Bool {
        shownRecent.contains { TodayTimeGroups.kind(for: $0.date) == kind }
    }

    /// Eine Zeile eines Reiters: frühere Mahlzeit (noch einmal eintragen) oder Gemerktes (eintragen).
    @ViewBuilder private func listTabRow(_ entry: Z2MealsTab.Entry, edge: (first: Bool, last: Bool)) -> some View {
        switch entry.source {
        case .recent:
            if let meal = shownRecent.first(where: { Z2MealsTab.key($0.name) == entry.id }) {
                row(name: meal.name, detail: showsNumbers ? meal.kcalText : nil, kcal: meal.kcal, edge: edge) {
                    again(meal.repeated())
                }
            }
        case .saved:
            if let favorite = shownFavorites.first(where: { Z2MealsTab.key($0.name) == entry.id }) {
                row(name: favorite.name, detail: showsNumbers ? favorite.kcalText : nil, kcal: favorite.kcal,
                    edge: edge) {
                    again(favorite.booking())
                }
            }
        }
    }

    /// E14: alle vier Tageszeiten (auch leere); beim Suchen nur die mit Treffern.
    private func overviewGroups(_ lastEaten: [Meal]) -> [TodayTimeGroups.Group] {
        let source: [Meal] = byTimeSource(lastEaten)
        return query.trimmingCharacters(in: .whitespaces).isEmpty
            ? Z2MealGroups.rows(of: source)
            : Z2MealsTab.byTimeOfDay(source)
    }

    /// Kopf einer Tageszeit: Name links, „Eintragen“ rechts (öffnet das Eintragen-Blatt für diese Mahlzeit von heute).
    private func slotHeader(_ kind: TodayTimeGroups.Kind) -> some View {
        HStack(alignment: .center, spacing: style.spacing.s) {
            Text(T(usesListTabs ? Z2MealsTab.overviewTitleKey(kind) : kind.titleKey))
                .font(.title3.weight(.semibold))
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: style.spacing.s)
            Button {
                mealAdd = Z2MealGroups.addTarget(for: kind, day: Calendar.app.startOfDay(for: .now),
                                                 slots: MealSlots.decode(slotsRaw))
            } label: {
                // Blau und halbfett: Grau liest es sich wie eine Beschriftung (blind 0:3 verloren).
                Text(T("gp355b.meals.add"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(style.kcalAccent.color)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(T(Z2MealGroups.addA11yKey, T(kind.titleKey)))
        }
        .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
    }

    /// F17: „Weitere (n)“ unter einer kurzen Liste; ohne weitere Einträge nichts.
    @ViewBuilder
    private func moreRow(_ count: Int, action: @escaping () -> Void) -> some View {
        if count > 0 {
            Button(action: action) {
                Text(T("gp355b.more", count))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
        }
    }

    /// GP-0351: „Zuletzt gegessen“ (nur mit Vorschau-Schalter und ohne Suche), ohne die Gerichte unter „Passt noch“.
    private var shownLastEaten: [Meal] {
        guard previewRecent, query.trimmingCharacters(in: .whitespaces).isEmpty else { return [] }
        let fitting: [Meal] = room.map { archiveFits ? Z2MealsTab.fitting(fittingSource, room: $0) : [] } ?? []
        return Z2MealsRecent.lastEaten(shownRecent, excluding: fitting)
    }

    /// GP-0351: Die Tageszeiten zeigen die übrigen Gerichte, damit keins zweimal direkt untereinander steht.
    /// GP-0352 (Bündel 11, Punkt 9): mit dem Vorschau-Schalter (ohne Suche) auch ohne die Gerichte unter „Passt noch in
    /// deinen Tag“ (vorher standen sie dort und noch einmal in ihrer Tageszeit). Ohne Schalter wie bisher.
    /// GP-0354: in Platz 3 (Reiter nach Tageszeit) nur die Gerichte des gewählten Reiters.
    private func byTimeSource(_ lastEaten: [Meal]) -> [Meal] {
        let source: [Meal] = timeOfDaySource(lastEaten)
        return mealsRank3 ? Z2MealsTab.inKind(source, kind: timeTab) : source
    }

    private func timeOfDaySource(_ lastEaten: [Meal]) -> [Meal] {
        if previewRecent, query.trimmingCharacters(in: .whitespaces).isEmpty {
            let fitting: [Meal] = room.map { archiveFits ? Z2MealsTab.fitting(fittingSource, room: $0) : [] } ?? []
            return Z2MealsRecent.timeOfDaySource(shownRecent, lastEaten: lastEaten, fitting: fitting)
        }
        // GP-0374: unter „Alle“ steht jede Mahlzeit einmal, in ihrer Tageszeit.
        if usesListTabs { return shownRecent }
        guard !lastEaten.isEmpty else { return shownRecent }
        let shown: Set<String> = Set(lastEaten.map { Z2MealsTab.key($0.name) })
        return shownRecent.filter { !shown.contains(Z2MealsTab.key($0.name)) }
    }

    /// GP-0335 (Vorschau „Mahlzeiten Platz 3“): Reiter Früh, Mittag, Abend, Snack.
    /// Bei größter Schrift passen vier Reiter nicht nebeneinander: dann als Auswahlmenü (ganzer Name lesbar).
    @ViewBuilder private var timeTabs: some View {
        if Z2XxlReader(size: typeSize).stacked {
            timeTabPicker
                .pickerStyle(.menu)
                .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
        } else {
            timeTabPicker
                .pickerStyle(.segmented)
                .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
        }
    }

    private var timeTabPicker: some View {
        Picker(T("gp335.tabs"), selection: $timeTab) {
            ForEach(TodayTimeGroups.Kind.allCases, id: \.self) { kind in
                Text(T(Z2MealsTab.tabKey(kind))).tag(kind)
            }
        }
    }

    private var rowInsets: EdgeInsets {
        EdgeInsets(top: style.spacing.xs, leading: 20, bottom: style.spacing.xs, trailing: 20)
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.title3.weight(.semibold))
            .foregroundColor(style.primaryText.color)
            .accessibilityAddTraits(.isHeader)
            .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)
    }

    /// `edge` sagt, ob die Zeile am Anfang oder Ende ihrer Liste steht (Linie nur zwischen den Zeilen).
    private func row(name: String, detail: String?, kcal: Double? = nil,
                     edge: (first: Bool, last: Bool) = (true, true), gapAfter: CGFloat? = nil, log: @escaping () -> Void) -> some View {
        // Ein breites Stück ragt bis zu 8 Punkte aus seiner Spalte: Der Name beginnt mit Luft daneben.
        HStack(alignment: .center, spacing: Z2MealPiece.textGap) {
            picture(name: name, kcal: kcal)
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                Text(name)
                    .font(.body.weight(.medium))
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                if let detail {
                    Text(detail)
                        .font(.subheadline)
                        .foregroundColor(style.secondaryText.color)
                }
                // GP-0321 (Vorschau „Mahlzeiten Platz 1“): wie viel vom heute noch freien Rest diese Mahlzeit deckt.
                if previewMeals, let kcal, let share = Z2PreviewFlags.mealShare(kcal: kcal, room: room) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(style.cardBorder.color)
                            Capsule().fill(style.balanceGood.color).frame(width: max(geo.size.width * share, 2))
                        }
                    }
                    .frame(height: 6)
                    .accessibilityElement()
                    .accessibilityLabel(T("gp321.mealShare", Int((share * 100).rounded())))
                }
            }
            Spacer(minLength: style.spacing.s)
            Button(action: log) {
                Label(T("gp294.logAgain"), systemImage: "plus")
                    .labelStyle(.iconOnly)
                    .font(.title3)
                    .foregroundColor(style.kcalAccent.color)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("gp294.logAgain.a11y", name))
        }
        .surfaceListSegment(isFirst: edge.first, isLast: edge.last, height: 84)
        .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: edge.last ? (gapAfter ?? style.spacing.l) : 0, trailing: 20)).listRowSeparator(.hidden).listRowBackground(Color.clear)
    }

    /// Eigenes Foto zu diesem Namen: das jüngste einer eingetragenen Mahlzeit, sonst das der gemerkten; ohne Foto nil.
    private func photo(of name: String) -> Data? {
        let key: String = Z2MealsTab.key(name)
        return meals.first { $0.photo != nil && Z2MealsTab.key($0.name) == key }?.photo
            ?? favorites.first { $0.photo != nil && Z2MealsTab.key($0.name) == key }?.photo
    }

    /// GP-0329: Band „Heute noch offen“ mit großer Zahl und kurzer Erklärung des Balkens.
    private func roomBanner(_ room: Double) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Text(T("gp329.banner.title"))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(style.secondaryText.color)
            HStack(alignment: .firstTextBaseline, spacing: style.spacing.xs) {
                Text(Z2Balance.energy(room))
                    .font(.system(.largeTitle, design: style.numberDesign).weight(.bold))
                    .monospacedDigit()
                    .foregroundColor(style.primaryText.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(Z2Units.sentence("gp291.unit"))
                    .font(.headline)
                    .foregroundColor(style.secondaryText.color)
            }
            Text(T("gp329.banner.note"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }

    /// Das Plus einer Zeile: dieselbe Rückfrage wie überall, wenn der Tag schon eine Summe hat. In Stufe 2 meldet die Leiste
    /// unten „Eingetragen“ mit „Rückgängig“ (auch für VoiceOver); sonst steht die Bestätigung oben in der Liste.
    private func again(_ meal: Meal) {
        let before: Double? = room
        dayAsk.log(meal, in: context) { _ in
            guard !UndoBar.isActive() else { return }
            confirm(meal.name, kcal: meal.kcal, roomBefore: before)
        }
    }

    /// Bestätigung mit dem neuen Rest (vorher frei minus diese Mahlzeit), unabhängig davon, wann die Liste nachlädt.
    private func confirm(_ name: String, kcal: Double, roomBefore: Double?) {
        let text: String = roomBefore.map { Z2Units.sentence("gp300.meals.logged", name, Z2Balance.energy(max($0 - kcal, 0))) }
            ?? T("gp294.logged", name)
        Z2Motion.change { confirmation = text }
        // GP-0313: VoiceOver sagt die Bestätigung an (sonst nur ein Ruckeln, doppeltes Eintragen möglich).
        UIAccessibility.post(notification: .announcement, argument: text)
    }
}
