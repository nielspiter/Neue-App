import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich: eigene helle Menüleiste (Start · Kochbücher · Plan · Einkauf links, rechts Kapsel „+ Rezept“), Einstellungen oben rechts auf Start.
/// Eigene Leiste, weil `TabShell` des Kerns einen Kamera-Knopf hat; hier öffnet „+ Rezept“ das Blatt „Rezept holen“.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @State private var nav = AppNav()
    @State private var addFlow = AddFlow()
    @State private var timers = CookTimers.shared
    @State private var shot: ShotScreen?
    @Environment(\.scenePhase) private var scenePhase
    @MainActor private static var didSeed = false

    private struct TabItem: Identifiable {
        let id: AppNav.Tab
        let title: String
        let symbol: String
    }

    private var items: [TabItem] {
        [
            TabItem(id: .home, title: T("tab.home"), symbol: "house"),
            TabItem(id: .cookbooks, title: T("tab.cookbooks"), symbol: "book.closed"),
            TabItem(id: .plan, title: T("tab.plan"), symbol: "calendar"),
            TabItem(id: .shopping, title: T("tab.shopping"), symbol: "bag")
        ]
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                switch nav.tab {
                case .home: HomeView()
                case .cookbooks: CookbooksView()
                case .plan: PlanView()
                case .shopping: ShoppingView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if !timers.items.isEmpty { TimerStrip() }
            bar
        }
        .environment(nav)
        .screenBg()
        .tint(Palette.ink)
        .sheet(isPresented: $nav.showAdd) {
            AddRecipeSheet(flow: addFlow)
                .environment(nav)
                .environment(core)
        }
        .fullScreenCover(item: $nav.cookTarget) { target in
            if let recipe = recipe(target.recipeID) {
                CookModeView(recipe: recipe, servings: target.servings)
            }
        }
        .fullScreenCover(item: $shot) { ShotView(screen: $0).environment(nav).environment(core) }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { nav.refreshDay() }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: DispatchQueue.main)) { _ in
            nav.refreshDay()
        }
        .reviewPrompt(core: core, isBusy: nav.showAdd)
        .onAppear(perform: seedForScreenshots)
    }

    private func recipe(_ id: UUID) -> SavedRecipe? {
        (try? context.fetch(FetchDescriptor<SavedRecipe>()))?.first { $0.id == id }
    }

    /// Menüleiste: weiß mit feiner Linie oben, vier Reiter links (aktiver Reiter mit Kapsel in Safran-Tönung),
    /// rechts Kapsel „+ Rezept“ mit Plus in Safran. Passt es nicht (große Schrift), teilen sich die Reiter die Breite
    /// und der Knopf zeigt nur das Plus.
    private var bar: some View {
        VStack(spacing: 0) {
            Hairline()
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 0) {
                    ForEach(items) { tabButton($0, stretch: false) }
                    Spacer(minLength: 8)
                    plusButton(compact: false)
                }
                HStack(alignment: .center, spacing: 0) {
                    ForEach(items) { tabButton($0, stretch: true) }
                    plusButton(compact: true)
                }
            }
            .padding(.leading, 6)
            .padding(.trailing, 12)
            .padding(.top, 6)
            .padding(.bottom, 2)
        }
        .background(Palette.card.ignoresSafeArea(edges: .bottom))
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func tabButton(_ item: TabItem, stretch: Bool) -> some View {
        let on = nav.tab == item.id
        return Button {
            if !on { Haptics.tick() }
            nav.tab = item.id
        } label: {
            VStack(spacing: 3) {
                Image(systemName: item.symbol)
                    .font(.system(size: 19, weight: .regular))
                    .frame(width: 52, height: 30)
                    .background(Capsule().fill(on ? Palette.tint : Color.clear))
                Text(item.title)
                    .font(Typo.tab(active: on))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(on ? Palette.ink : Palette.sub)
            .padding(.horizontal, 3)
            .frame(maxWidth: stretch ? .infinity : nil, minHeight: 54)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    /// Kapsel „+ Rezept“ (44 hoch, feine Linie, Plus in Safran), knapp nur mit Plus.
    private func plusButton(compact: Bool) -> some View {
        Button {
            Haptics.tap()
            nav.showAdd = true
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "plus")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(Palette.accent)
                if !compact {
                    Text(T("tab.add"))
                        .font(Typo.button())
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, compact ? 12 : 16)
            .frame(minWidth: 44, minHeight: 44)
            .background(Capsule().fill(Palette.card))
            .overlay(Capsule().strokeBorder(Palette.line2, lineWidth: Look.line))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("add.title"))
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab plan`).
    private func seedForScreenshots() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") {
            if start == "add" {
                nav.showAdd = true
            } else if let tab = AppNav.Tab(rawValue: start) {
                nav.tab = tab
            }
        }
        if defaults.bool(forKey: "seedDemo"), !Self.didSeed {
            Self.didSeed = true
            DemoData.seed(into: context)
        }
        #if DEBUG
        if let name = defaults.string(forKey: "shotOpen") { shot = ShotScreen(rawValue: name) }
        #endif
    }
}

/// Einzelne Seiten für automatische Bildschirmfotos (`-shotOpen recipe`), siehe `screenshots.txt`.
enum ShotScreen: String, Identifiable {
    case recipe, plain, cook, timer, review, link, profile, toList, planSheet, store, emptyBook, meals

    var id: String { rawValue }
}

struct ShotView: View {
    let screen: ShotScreen
    @Query(sort: \SavedRecipe.createdAt, order: .reverse) private var recipes: [SavedRecipe]
    @State private var draft = RecipeReader.parseText(T("demo.review.text"))
    @State private var books: Set<UUID> = []
    @State private var flow = AddFlow()

    var body: some View {
        if let recipe = recipes.first {
            content(recipe)
        }
    }

    @ViewBuilder
    private func content(_ recipe: SavedRecipe) -> some View {
        switch screen {
        case .recipe: NavigationStack { RecipeDetailView(recipe: recipe) }
        case .plain: NavigationStack { RecipeDetailView(recipe: recipes.first { $0.origin == "text" } ?? recipe) }
        case .cook: CookModeView(recipe: recipe, servings: 4, startStep: 2)
        case .timer:
            CookModeView(recipe: recipe, servings: 4, startStep: 2)
                .onAppear {
                    if CookTimers.shared.items.isEmpty, let time = StepTimes.find(in: recipe.steps.joined(separator: " ")).first {
                        CookTimers.shared.start(time, recipe: recipe, servings: 4, notify: false)
                    }
                }
        case .review:
            NavigationStack {
                ReviewRecipeView(draft: $draft, books: $books, dishKey: "shot", isNew: true, isSaving: false, onCancel: {}, onSave: {})
            }
        case .link:
            AddRecipeSheet(flow: flow).onAppear { flow.screen = .link }
        case .profile: NavigationStack { ProfileView() }
        case .toList: AddToShoppingSheet(recipe: recipe, servings: 4, preSkipped: [1])
        case .planSheet: PlanRecipeSheet(recipe: recipe)
        case .store: ShoppingView(inStore: true)
        case .emptyBook: NavigationStack { RecipeListView(bookID: UUID(), title: T("demo.book.baking")) }
        case .meals: NavigationStack { MealsEditor() }
        }
    }
}

/// Beispieldaten für Bildschirmfotos (vier Rezepte mit echten Zutaten, Plan dieser Woche, Kochbücher, Vorrat).
enum DemoData {
    @MainActor
    static func seed(into context: ModelContext) {
        let existing = (try? context.fetch(FetchDescriptor<SavedRecipe>())) ?? []
        guard existing.isEmpty else { return }

        let quick = Cookbook(name: T("demo.book.quick"), symbol: "flame", sortIndex: 0)
        let baking = Cookbook(name: T("demo.book.baking"), symbol: "birthday.cake", sortIndex: 1)
        let sunday = Cookbook(name: T("demo.book.sunday"), symbol: "sun.max", sortIndex: 2)
        [quick, baking, sunday].forEach { context.insert($0) }

        func lines(_ key: String) -> [String] {
            T(key).components(separatedBy: "|").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        }

        func recipe(_ key: String, servings: Int, minutes: Int, origin: String, source: String?, books: [UUID], daysAgo: Int) -> SavedRecipe {
            var d = RecipeDraft()
            d.title = T("demo.\(key).title")
            d.servings = servings
            d.minutes = minutes
            d.origin = origin
            d.sourceName = source
            d.ingredients = lines("demo.\(key).ing")
            d.steps = lines("demo.\(key).steps")
            let created = Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
            let r = SavedRecipe(draft: d, cookbookIDs: books, now: created)
            context.insert(r)
            return r
        }

        let veg = recipe("veg", servings: 2, minutes: 35, origin: "manual", source: nil, books: [quick.id], daysAgo: 6)
        let apple = recipe("apple", servings: 12, minutes: 60, origin: "photo", source: nil, books: [baking.id, sunday.id], daysAgo: 3)
        let risotto = recipe("risotto", servings: 4, minutes: 40, origin: "web", source: "kochtagebuch.de", books: [quick.id, sunday.id], daysAgo: 1)
        let shakshuka = recipe("shakshuka", servings: 2, minutes: 25, origin: "social", source: "instagram.com", books: [quick.id], daysAgo: 0)
        veg.notes = T("demo.veg.note")
        // Eingefügter Text ohne passendes Motiv: neutraler Teller.
        var pasted = RecipeReader.parseText(T("demo.review.text"))
        pasted.origin = "text"
        let earlier = Calendar.current.date(byAdding: .day, value: -9, to: .now) ?? .now
        context.insert(SavedRecipe(draft: pasted, cookbookIDs: [quick.id], now: earlier))

        let days = Week.days(from: Week.start(of: CoreClock.now))
        let household = Prefs.household
        let plan: [(Int, Meal, SavedRecipe)] = [(0, .dinner, veg), (1, .dinner, shakshuka), (3, .dinner, risotto), (5, .lunch, apple)]
        for (index, meal, r) in plan where index < days.count {
            context.insert(PlanEntry(day: days[index], meal: meal, recipeID: r.id, servings: meal == .lunch ? 4 : household))
        }

        for name in [T("demo.staple.salt"), T("demo.staple.pepper"), T("demo.staple.oil")] {
            context.insert(PantryStaple(name: name))
        }
        try? context.save()
    }
}
