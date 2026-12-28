import SwiftUI
import SwiftData
import PhotoCore

/// Startargumente nur für die automatischen Bildschirmfotos (`Apps/Restlos/screenshots.txt`).
enum ScreenshotSetup {
    /// Leerer Start ohne Beispieldaten: gespeicherte Daten vorher löschen. Mit `-seedDemo` nie.
    static func startsEmpty(_ defaults: UserDefaults) -> Bool {
        defaults.bool(forKey: "shotEmpty") && !defaults.bool(forKey: "seedDemo")
    }
}

/// Lauf 12 (M2): Zeitplan der Beispieldaten, damit alle Zahlen auf „Gerettet“ dieselbe Geschichte erzählen. Vorher
/// lagen Kochen und Verbrauchen 1–4 Tage zurück: An einem Montag (erster Tag der Woche) war davon nichts in „Diese
/// Woche“ (0 Sachen, leere Kreise, „0 von 3“), aber der Monat zeigte 4 und die Serie „2 Tage in Folge“.
/// Jetzt: zwei Kochtage, heute und gestern, aber nur, wenn gestern in derselben Woche und demselben Monat liegt (sonst
/// beide heute). Je Kochtag zwei verbrauchte Vorräte. So gilt immer: Monat = Woche = Summe der Tageskreise =
/// „Insgesamt“ = Summe der „2 gerettet“ auf den Rezeptkarten = 4, heutiger Kreis gefüllt, Serie = Zahl der Kochtage
/// und „x von 3“ = Zahl der gekochten Rezepte in dieser Woche. Getestet.
enum DemoTimeline {
    static let usedPerCookDay: Int = 2

    /// Kochtage der beiden gekochten Beispiel-Rezepte (neuestes zuerst).
    static func cookDays(now: Date = .now, calendar: Calendar = .current) -> [Date] {
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: now),
              calendar.isDate(yesterday, equalTo: now, toGranularity: .weekOfYear),
              calendar.isDate(yesterday, equalTo: now, toGranularity: .month) else { return [now, now] }
        return [now, yesterday]
    }

    /// Wann der `index`-te verbrauchte Vorrat (aus „demo.used“) verbraucht wurde: je zwei an einem Kochtag.
    static func usedAt(index: Int, now: Date = .now, calendar: Calendar = .current) -> Date {
        let days: [Date] = cookDays(now: now, calendar: calendar)
        return days[min(index / usedPerCookDay, days.count - 1)]
    }
}

/// Lauf 15 (P14): Stimmige Beispieldaten auf „Einkauf“. Offen sind die ersten `openRecipes` Beispiel-Rezepte (die
/// übrigen gelten als gekocht, siehe `seedForScreenshots`). Ein Eintrag nennt nur ein offenes Rezept, dem etwas fehlt;
/// gibt es keines (das offene Omelett hat alles), steht er ohne „für …“ da wie eine eigene Notiz. Getestet.
enum DemoShopping {
    static let openRecipes: Int = 1

    static func source(_ recipes: [RecipeIdea], openCount: Int) -> String? {
        recipes.prefix(max(openCount, 0)).first { !$0.missing.isEmpty }?.title
    }
}

/// Lauf 10 (K12, soweit App-Mittel): leichte Umriss-Symbole in der Menüleiste statt gefüllter schwarzer. Grund, Größe und
/// die graue Auswahl-Kapsel gehören zur Leiste von iOS.
enum KitchenTabs {
    static let symbols: [String] = ["refrigerator", "book", "cart", "leaf"]
    static let variant: SymbolVariants = .none
}

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "home"
    @State private var showScan = false
    /// Profil liegt hinter dem Knopf oben rechts auf dem Kühlschrank; die Leiste hat vier beschriftete Plätze.
    @State private var showProfile = false
    /// Beispieldaten nur einmal pro Start anlegen (onAppear kann mehrfach kommen).
    @MainActor private static var didSeed = false

    var body: some View {
        // Lauf 5, D23: Menüleiste von iOS im Ton des Grundes (Creme, dunkel Braun), aktiv Espresso (`KitchenTabBar`).
        // Die Leiste `TabShell` des Kerns hat immer einen weißen bzw. schwarzen Grund; die Kamera ist der Knopf
        // „Daraus etwas kochen“ auf dem Start, die Leiste bleibt flach mit vier beschrifteten Plätzen.
        TabView(selection: $tab) {
            HomeView(onScan: { showScan = true }, onOpenProfile: { showProfile = true }, onOpenProgress: { tab = "progress" })
                .tabItem { tabLabel(T("tab.fridge"), KitchenTabs.symbols[0]) }
                .tag("home")
            SavedRecipesView(onScan: { showScan = true })
                .tabItem { tabLabel(T("tab.recipes"), KitchenTabs.symbols[1]) }
                .tag("recipes")
            ShoppingScreen()
                .tabItem { tabLabel(T("tab.shopping"), KitchenTabs.symbols[2]) }
                .tag("shopping")
            ProgressScreen(onScan: { showScan = true })
                .tabItem { tabLabel(T("tab.progress"), KitchenTabs.symbols[3]) }
                .tag("progress")
        }
        .tint(Kitchen.ink)
        .badgeCelebration(store: badges)
        .sheet(isPresented: $showProfile) {
            ProfileScreen().presentationDragIndicator(.visible)
        }
        .onAppear { seedForScreenshots() }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<FridgeAnalysis, FridgeResultView>(
                config: AppRecipe.scanConfig(answers: OnboardingStore.load(), useFirst: urgentNames()),
                // Zählt nur, wenn mindestens ein Rezept zur Ernährung und zu den Allergien passt (sonst gibt es nichts).
                countsAsScan: { output in
                    let profile = RecipeSafety.profile()
                    return RecipeSafety.countsAsScan(output, diet: profile.diet, allergies: profile.allergies)
                },
                rejection: { output in
                    output.isFoodScene && !output.recipes.isEmpty
                        ? nil
                        : ScanRejection(title: T("result.none.title"), tip: output.tip.isEmpty ? T("result.none.body") : output.tip)
                },
                onClose: { showScan = false }
            ) { scan in
                FridgeResultView(scan: scan, onDone: { tabAfter in
                    if let tabAfter { tab = tabAfter }
                    scan.close()
                })
            }
        }
        .reviewPrompt(core: core, isBusy: showScan)
        // Erinnerungen bei jedem Start neu planen; ist die Erlaubnis in iOS weg, geht der Schalter aus.
        .task { await PantryReminder.syncWithSystem(context: context) }
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }

    /// Lauf 10 (K12): Symbole der Menüleiste als Umriss (iOS füllt sie sonst schwarz und schwer).
    private func tabLabel(_ title: String, _ symbol: String) -> some View {
        Label(title, systemImage: symbol)
            .environment(\.symbolVariants, KitchenTabs.variant)
    }

    /// Was im Vorrat in den nächsten zwei Tagen weg muss: geht als Hinweis an die KI.
    private func urgentNames() -> [String] {
        let open = ((try? context.fetch(FetchDescriptor<PantryItem>(sortBy: [SortDescriptor(\.useBy)]))) ?? []).filter(\.isOpen)
        return Pantry.urgentNames(open)
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab progress`).
    private func seedForScreenshots() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") {
            switch start {
            case "profile": showProfile = true
            case "pantry": tab = defaults.string(forKey: "pantrySection") == "shopping" ? "shopping" : "home"
            default: tab = start
            }
        }
        // „3c-start-leer“ (`-shotEmpty YES`): Daten früherer Bildschirmfotos bleiben im Simulator gespeichert; ohne
        // Löschen zeigte der leere Start denselben Kühlschrank wie „3-start“.
        if ScreenshotSetup.startsEmpty(defaults), !Self.didSeed {
            Self.didSeed = true
            RestlosData.deleteModels(in: context)
            return
        }
        guard defaults.bool(forKey: "seedDemo"), !Self.didSeed,
              ((try? context.fetchCount(FetchDescriptor<SavedRecipe>())) ?? 0) == 0,
              let url = Bundle.main.url(forResource: "DemoFridge", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(FridgeAnalysis.self, from: data) else { return }
        Self.didSeed = true
        seedPantry(demo)
        let cookDays: [Date] = DemoTimeline.cookDays()
        for (index, idea) in demo.recipes.enumerated() {
            let recipe = SavedRecipe(idea: idea, photo: nil)
            recipe.savedAt = Calendar.current.date(byAdding: .day, value: -index, to: .now) ?? .now
            recipe.openedAt = recipe.savedAt
            if index >= DemoShopping.openRecipes {
                // Lauf 12 (M2): gekocht an den Kochtagen aus `DemoTimeline` (heute, gestern), passend zu den Vorräten.
                recipe.cookedAt = cookDays[min(index - 1, cookDays.count - 1)]
                // Lauf 8 (E12-Rest): je zwei abgebuchte Vorräte, zusammen die vier aus „demo.used“ („Insgesamt 4 gerettet“).
                recipe.rescuedCount = DemoTimeline.usedPerCookDay
            }
            context.insert(recipe)
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }

    private func seedPantry(_ demo: FridgeAnalysis) {
        let calendar = Calendar.current
        func day(_ n: Int) -> Date { calendar.date(byAdding: .day, value: n, to: .now) ?? .now }
        for item in Pantry.merge(demo.ingredients, into: [], now: day(-1)).new { context.insert(item) }
        let extra: [(String, String, String, Int, Double)] = T("demo.pantry").split(separator: "|").enumerated().map { index, name in
            let days = [0, 6, 21][index % 3]
            let category = ["produce", "dairy", "grains"][index % 3]
            return (String(name), "", category, days, [1.2, 1.9, 0.9][index % 3])
        }
        for (name, amount, category, days, value) in extra {
            context.insert(PantryItem(name: name, amount: amount, category: category, useBy: day(days), estValue: value, addedAt: day(-2)))
        }
        for (index, name) in T("demo.used").split(separator: "|").enumerated() {
            // Lauf 12 (M2): verbraucht an den Kochtagen (je zwei), damit Woche, Tageskreise und Monat zusammenpassen.
            let used: Date = DemoTimeline.usedAt(index: index)
            let item = PantryItem(name: String(name), amount: "", category: "produce", useBy: used, estValue: 1.5, addedAt: day(-6))
            item.usedAt = used
            context.insert(item)
        }
        let wasted = PantryItem(name: T("demo.wasted"), amount: "", category: "dairy", useBy: day(-3), estValue: 0.8, addedAt: day(-9))
        wasted.discardedAt = day(-2)
        context.insert(wasted)
        // Lauf 15 (P14): Die Einkaufsliste nennt nur ein Rezept, das noch offen ist und dem wirklich etwas fehlt
        // (`DemoShopping.source`). Vorher hieß es „für Ofentomaten mit Feta“, das unter „Rezepte“ schon „Gekocht“ war.
        let source: String? = DemoShopping.source(demo.recipes, openCount: DemoShopping.openRecipes)
        for name in T("demo.shopping").split(separator: "|") { context.insert(ShoppingItem(name: String(name), fromRecipe: source)) }
    }
}
