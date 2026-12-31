import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Hauptbereich: eigene Menüleiste (Start · Kochbücher · Plan · Einkauf, rechts „+ Rezept“), Einstellungen oben rechts auf Start.
/// Eigene Leiste, weil `TabShell` des Kerns einen Kamera-Knopf hat; hier öffnet „+ Rezept“ das Blatt „Rezept holen“.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @State private var nav = AppNav()
    @State private var addFlow = AddFlow()
    @State private var timers = CookTimers.shared
    @State private var shot: ShotScreen?
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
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
            TabItem(id: .shopping, title: T("tab.shopping"), symbol: "cart")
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
        .saveFailedAlert(isPresented: $nav.saveFailed)
        .sheet(isPresented: $nav.showAdd, onDismiss: {
            // Ohne Netz oder freien Import kommt der nächste Eintrag erst beim nächsten Öffnen der App, nicht sofort.
            let paused = addFlow.queuePaused
            addFlow.queuePaused = false
            addFlow.sheetClosed()
            // Später: Vorher kann noch die Bezahlseite aufgehen (`presentPaywall`, Angebot nach dem ersten Rezept).
            if !paused { takeShared(after: 1.8) }
        }) {
            AddRecipeSheet(flow: addFlow)
                .environment(nav)
                .environment(core)
        }
        .fullScreenCover(item: $nav.cookTarget) { target in
            if let recipe = recipe(target.recipeID) {
                CookModeView(recipe: recipe, servings: target.servings)
            }
        }
        .fullScreenCover(isPresented: $nav.showPlus) {
            PlusView { nav.showPlus = false }
                .environment(core)
        }
        .fullScreenCover(item: $shot) { ShotView(screen: $0).environment(nav).environment(core) }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                nav.refreshDay()
                takeShared()
            }
        }
        .onChange(of: nav.showPlus) { _, open in
            if !open { takeShared(after: 0.8) }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: DispatchQueue.main)) { _ in
            nav.refreshDay()
        }
        .reviewPrompt(core: core, isBusy: nav.showAdd || nav.showPlus)
        .onAppear(perform: seedForScreenshots)
        .onAppear { takeShared(after: 0.6) }
    }

    /// Link oder Text aus dem Teilen-Menü abholen und das Plus-Blatt damit öffnen. Kochen, ein offenes Fenster oder ein
    /// ungespeicherter Entwurf werden nicht unterbrochen; dann kommt der Eintrag beim nächsten Mal dran.
    private func takeShared(after delay: Double = 0) {
        Task { @MainActor in
            if delay > 0 { try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000)) }
            guard !SharedInbox().items.isEmpty else { return }
            // Direkt nach dem Start hat iOS das Abo noch nicht gemeldet.
            if !core.purchases.hasAccess && ImportAllowance.remaining() == 0 { try? await Task.sleep(nanoseconds: 1_500_000_000) }
            let canImport = core.purchases.hasAccess || ImportAllowance.remaining() > 0
            guard !nav.showPlus, nav.cookTarget == nil, nav.sharedItem == nil, !addFlow.busy, addFlow.screen != .review,
                  nav.showAdd || !Self.isCovered, let item = SharedInbox().next(canImport: canImport),
                  item.id != addFlow.sharedID else { return }
            nav.sharedItem = item
            nav.showAdd = true
        }
    }

    /// Liegt schon ein Blatt oder Vollbild über der App (Kochmodus, Profil, Einplanen)? Ein zweites zeigt iOS nicht.
    @MainActor private static var isCovered: Bool {
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        return windows.first(where: \.isKeyWindow)?.rootViewController?.presentedViewController != nil
    }

    private func recipe(_ id: UUID) -> SavedRecipe? {
        (try? context.fetch(FetchDescriptor<SavedRecipe>()))?.first { $0.id == id }
    }

    /// Menüleiste: vier Reiter (aktiv: dunkel und halbfett), rechts „+ Rezept“. Bei sehr großer Schrift wachsen Zeichen und Text,
    /// soweit vier Reiter nebeneinander passen; langes Drücken zeigt den Reiter ganz groß. Passt es nicht (lange Wörter), zeigt der
    /// Knopf nur das Plus.
    private var bar: some View {
        VStack(spacing: 0) {
            Hairline()
            ViewThatFits(in: .horizontal) {
                if !large {
                    HStack(alignment: .center, spacing: 0) {
                        ForEach(items) { tabButton($0, stretch: false) }
                        // Neue Gestaltung: „+ Rezept“ steht nicht so dicht an „Einkauf“.
                        Spacer(minLength: isNew ? 16 : 8)
                        plusButton(compact: false)
                    }
                }
                HStack(alignment: .center, spacing: 0) {
                    ForEach(items) { tabButton($0, stretch: true) }
                    plusButton(compact: true)
                }
            }
            .padding(.leading, 8)
            .padding(.trailing, 20)
            .padding(.top, 6)
            .padding(.bottom, 2)
        }
        .background(Palette.bg.ignoresSafeArea(edges: .bottom))
        .dynamicTypeSize(.large)
    }

    private var large: Bool { typeSize.isAccessibilitySize }

    private var isNew: Bool { LookVariant.shown(lookRaw) == .bold && !large }

    private func tabButton(_ item: TabItem, stretch: Bool) -> some View {
        let on = nav.tab == item.id
        return Button {
            if !on { Haptics.tick() }
            nav.tab = item.id
        } label: {
            VStack(spacing: 3) {
                Image(systemName: on && item.id != .plan ? item.symbol + ".fill" : item.symbol)
                    .font(.system(size: large ? 30 : 20, weight: on ? .semibold : .regular))
                    .frame(width: 50, height: large ? 38 : 28)
                Text(item.title)
                    .font(large ? .system(size: 14, weight: on ? .semibold : .medium) : Typo.tab(active: on))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(on ? Palette.ink : Palette.sub)
            .padding(.horizontal, 3)
            .frame(maxWidth: stretch ? .infinity : nil, minHeight: large ? 66 : 54)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.title)
        .accessibilityShowsLargeContentViewer { Label(item.title, systemImage: item.symbol) }
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    /// „+ Rezept“ (44 hoch, feine Linie), knapp nur mit Plus.
    private func plusButton(compact: Bool) -> some View {
        Button {
            Haptics.tap()
            nav.showAdd = true
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "plus")
                    .font(.system(size: large ? 28 : 19, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                if !compact {
                    Text(T("tab.add"))
                        .font(Typo.button())
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, compact ? 12 : (isNew ? 14 : 16))
            .frame(minWidth: large ? 56 : 44, minHeight: large ? 56 : 44)
            .background(Capsule().fill(Palette.bg))
            .overlay(Capsule().strokeBorder(Palette.line2, lineWidth: Look.line))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("add.sheet.title"))
        .accessibilityShowsLargeContentViewer { Label(T("tab.add"), systemImage: "plus") }
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab plan`), nie in der ausgelieferten App.
    private func seedForScreenshots() {
        #if DEBUG
        let defaults = UserDefaults.standard
        if !Self.didSeed {
            Self.didSeed = true
            if defaults.bool(forKey: "seedEmpty") { DemoData.wipe(context) }
            if defaults.bool(forKey: "seedDemo") { DemoData.seed(into: context) }
        }
        if let start = defaults.string(forKey: "startTab") {
            if start == "add" {
                nav.showAdd = true
            } else if let tab = AppNav.Tab(rawValue: start) {
                nav.tab = tab
            }
        }
        if let name = defaults.string(forKey: "shotOpen") { shot = ShotScreen(rawValue: name) }
        if defaults.bool(forKey: "showPaywall") { nav.showPlus = true }
        #endif
    }
}

/// Einzelne Seiten für automatische Bildschirmfotos (`-shotOpen recipe`), siehe `screenshots.txt`.
enum ShotScreen: String, Identifiable {
    case recipe, steps, plain, cook, timer, review, link, profile, toList, planSheet, store, emptyBook, meals, finished, photo
    case text, importError, canQuestion, servingsQuestion, timerDone, twoTimers, scaled

    var id: String { rawValue }
}

struct ShotView: View {
    let screen: ShotScreen
    @Query(sort: \SavedRecipe.createdAt, order: .reverse) private var recipes: [SavedRecipe]
    @State private var draft = RecipeReader.parseText(T("demo.review.text"))
    @State private var books: Set<UUID> = []
    @State private var flow = AddFlow()

    var body: some View {
        // Überall dasselbe Beispiel: das Risotto, das heute im Plan steht.
        if let recipe = recipes.first(where: { $0.origin == "web" }) ?? recipes.first {
            content(recipe)
        }
    }

    @ViewBuilder
    private func content(_ recipe: SavedRecipe) -> some View {
        switch screen {
        case .recipe: NavigationStack { RecipeDetailView(recipe: recipe) }
        case .photo: NavigationStack { RecipeDetailView(recipe: recipes.first { $0.imageData != nil } ?? recipe) }
        case .steps: NavigationStack { RecipeDetailView(recipe: recipe, showSteps: true) }
        case .plain: NavigationStack { RecipeDetailView(recipe: recipes.first { $0.origin == "text" } ?? recipe) }
        case .cook: CookModeView(recipe: recipe, servings: 4, startStep: 2)
        case .finished: CookModeView(recipe: recipe, servings: 4, finished: true)
        case .timer:
            CookModeView(recipe: recipe, servings: 4, startStep: 2)
                .onAppear {
                    if CookTimers.shared.items.isEmpty, recipe.steps.count > 2, let time = StepTimes.find(in: recipe.steps[2]).first {
                        CookTimers.shared.start(time, recipe: recipe, servings: 4, step: 2, spot: 0, notify: false, elapsed: 5 * 60)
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
        case .text:
            AddRecipeSheet(flow: flow).onAppear {
                flow.pasteText = T("demo.review.text")
                flow.screen = .text
            }
        case .importError:
            AddRecipeSheet(flow: flow).onAppear {
                flow.linkText = recipe.sourceURL ?? ""
                flow.error = Importer.message(.noRecipe)
                flow.partial = recipe.draft
                flow.screen = .link
            }
        case .canQuestion:
            NavigationStack {
                ReviewRecipeView(draft: $draft, books: $books, dishKey: "shot", isNew: true, isSaving: false, onCancel: {}, onSave: {})
            }
            .onAppear { if !draft.ingredients.isEmpty { draft.ingredients[0] = "2 Dosen Tomaten" } }
        case .servingsQuestion:
            NavigationStack {
                ReviewRecipeView(draft: $draft, books: $books, dishKey: "shot", isNew: true, isSaving: false, onCancel: {}, onSave: {})
            }
            .onAppear {
                guard let cake = recipes.first(where: { $0.origin == "photo" }) else { return }
                draft = cake.draft
                draft.servingsKnown = false
                draft.yieldText = "1 Springform (26 cm)"
            }
        case .timerDone:
            CookModeView(recipe: recipe, servings: 4, startStep: 2).onAppear { startTimers(recipe, count: 1, elapsed: 24 * 3600) }
        case .twoTimers:
            // Shakshuka: Schritt 3 „10 Minuten“, Schritt 4 „6–8 Minuten“.
            let two = recipes.first { $0.origin == "social" } ?? recipe
            CookModeView(recipe: two, servings: 4, startStep: 3).onAppear { startTimers(two, count: 2, elapsed: 90) }
        case .scaled:
            CookModeView(recipe: scaledExample(recipe), servings: 8, startStep: 0)
        }
    }

    /// Die ersten Zeiten des Rezepts als laufende Timer (ohne Mitteilung).
    private func startTimers(_ recipe: SavedRecipe, count: Int, elapsed: Int) {
        guard CookTimers.shared.items.isEmpty else { return }
        let all = recipe.steps.enumerated().flatMap { step in
            StepTimes.find(in: step.element).enumerated().map { (step: step.offset, spot: $0.offset, time: $0.element) }
        }
        for item in all.prefix(count) {
            CookTimers.shared.start(item.time, recipe: recipe, servings: 4, step: item.step, spot: item.spot, notify: false, elapsed: elapsed)
        }
    }

    /// Ein Schritt mit Menge im Text, für doppelt so viele Personen: zeigt den Hinweis zur Umrechnung.
    private func scaledExample(_ recipe: SavedRecipe) -> SavedRecipe {
        var draft = recipe.draft
        if !draft.steps.isEmpty, let line = recipe.ingredients.last { draft.steps[0] = line + ": " + draft.steps[0] }
        return SavedRecipe(draft: draft)
    }
}

/// Beispieldaten für Bildschirmfotos (sechs Rezepte mit echten Zutaten, Plan dieser Woche, Kochbücher, Vorrat, halb erledigter
/// Einkauf). Alles hängt am heutigen Tag: gestern gekocht das Ofengemüse, heute Risotto, morgen Shakshuka, übermorgen „Reste“.
/// Nur in Testbauten; ersetzt dort vorhandene Daten, damit jedes Bild gleich beginnt.
enum DemoData {
    /// Platz in der Woche, `offset` Tage von heute; läuft am Rand der Woche um.
    static func slot(today: Int, offset: Int, count: Int = 7) -> Int { ((today + offset) % count + count) % count }

    @MainActor
    static func wipe(_ context: ModelContext) {
        func clear<Item: PersistentModel>(_ type: Item.Type) {
            for item in (try? context.fetch(FetchDescriptor<Item>())) ?? [] { context.delete(item) }
        }
        clear(PlanEntry.self)
        clear(ShoppingCheck.self)
        clear(ShoppingExtra.self)
        clear(ShoppingRecipe.self)
        clear(PantryStaple.self)
        clear(SavedRecipe.self)
        clear(Cookbook.self)
        CookTimers.shared.stopAll()
        UserDefaults.standard.removeObject(forKey: CookProgress.key)
        try? context.save()
    }

    @MainActor
    static func seed(into context: ModelContext) {
        wipe(context)
        UserDefaults.standard.set(4, forKey: Prefs.householdKey)

        let sunday = Cookbook(name: T("demo.book.sunday"), symbol: "sun.max", sortIndex: 0)
        let quick = Cookbook(name: T("demo.book.quick"), symbol: "flame", sortIndex: 1)
        let baking = Cookbook(name: T("demo.book.baking"), symbol: "birthday.cake", sortIndex: 2)
        [sunday, quick, baking].forEach { context.insert($0) }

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
            d.sourceURL = origin == "web" ? source.map { "https://" + $0 } : nil
            d.ingredients = lines("demo.\(key).ing")
            d.steps = lines("demo.\(key).steps")
            let created = Calendar.current.date(byAdding: .day, value: -daysAgo, to: CoreClock.now) ?? CoreClock.now
            let r = SavedRecipe(draft: d, cookbookIDs: books, now: created)
            context.insert(r)
            return r
        }

        let veg = recipe("veg", servings: 2, minutes: 35, origin: "manual", source: nil, books: [quick.id, sunday.id], daysAgo: 6)
        let apple = recipe("apple", servings: 12, minutes: 60, origin: "photo", source: nil, books: [sunday.id, baking.id], daysAgo: 3)
        let shakshuka = recipe("shakshuka", servings: 2, minutes: 25, origin: "social", source: "instagram.com", books: [quick.id], daysAgo: 1)
        let risotto = recipe("risotto", servings: 4, minutes: 40, origin: "web", source: "kochtagebuch.de", books: [sunday.id, quick.id], daysAgo: 0)
        let pasta = recipe("bolognese", servings: 4, minutes: 45, origin: "manual", source: nil, books: [sunday.id], daysAgo: 2)
        // Kochbücher und Bezahlseite zeigen alle Beispiele gezeichnet. Nur `-shotOpen photo` braucht ein eigenes Foto des fertigen
        // Gerichts (Unsplash-Lizenz, siehe Resources/DemoPhotos/LIZENZEN.md).
        if UserDefaults.standard.string(forKey: "shotOpen") == ShotScreen.photo.rawValue {
            pasta.imageData = Bundle.main.url(forResource: "demo-bolognese", withExtension: "jpg").flatMap { try? Data(contentsOf: $0) }
        }
        veg.notes = T("demo.veg.note")
        apple.person = T("demo.apple.person")
        // Eingefügter Text ohne Foto, ohne Quelle, ohne Dauer und ohne Kochbuch.
        var pasted = RecipeReader.parseText(T("demo.review.text"))
        pasted.origin = "text"
        pasted.minutes = nil
        let earlier = Calendar.current.date(byAdding: .day, value: -9, to: CoreClock.now) ?? CoreClock.now
        context.insert(SavedRecipe(draft: pasted, cookbookIDs: [], now: earlier))

        let week = Week.start(of: CoreClock.now)
        let days = Week.days(from: week)
        let today = days.firstIndex { Calendar.current.isDate($0, inSameDayAs: CoreClock.now) } ?? 0
        var plan: [PlanEntry] = []
        for (offset, meal, r) in [(-4, Meal.lunch, apple), (-1, Meal.dinner, veg), (0, Meal.dinner, risotto), (1, Meal.dinner, shakshuka)] {
            let index = slot(today: today, offset: offset)
            guard index < days.count else { continue }
            plan.append(PlanEntry(day: days[index], meal: meal, recipeID: r.id, servings: meal == .lunch ? 12 : 4))
            if offset < 0, index < today { r.lastCookedAt = days[index].addingTimeInterval(19 * 3600) }
        }
        let free = slot(today: today, offset: 2)
        if free < days.count {
            plan.append(PlanEntry(day: days[free], meal: .dinner, recipeID: nil, servings: 4, text: T("demo.plan.free")))
        }
        plan.forEach { context.insert($0) }

        let staples = [T("demo.staple.salt"), T("demo.staple.pepper"), T("demo.staple.oil")].map { PantryStaple(name: $0) }
        staples.forEach { context.insert($0) }

        // Eingekauft ist alles außer dem, was erst für die Shakshuka gebraucht wird.
        let bought = ShoppingBuilder.lines(entries: plan.filter { $0.recipeID != shakshuka.id }, recipes: [veg, apple, risotto],
                                           staples: Set(staples.map(\.currentKey)))
        // `-shotMissing YES`: Für heute fehlen noch Zitronen, Brühe und Parmesan.
        let offen: Set<ZutatForm> = UserDefaults.standard.bool(forKey: "shotMissing") ? [.zitrone, .bruehe, .parmesan] : []
        for line in bought where !offen.contains(ZutatCache.form(line.name, unit: line.unit)) {
            context.insert(ShoppingCheck(line: line, weekStart: week))
        }
        try? context.save()
    }
}
