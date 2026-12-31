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
    static func cookDays(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Date] {
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: now),
              calendar.isDate(yesterday, equalTo: now, toGranularity: .weekOfYear),
              calendar.isDate(yesterday, equalTo: now, toGranularity: .month) else { return [now, now] }
        return [now, yesterday]
    }

    /// Wann der `index`-te verbrauchte Vorrat verbraucht wurde: je zwei an einem Kochtag. Lauf 17: Die verbrauchten Vorräte
    /// sind die Zutaten der gekochten Beispiel-Rezepte (`DemoData.used`, je Rezept an seinem Kochtag, gleiche Zählung).
    static func usedAt(index: Int, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date {
        let days: [Date] = cookDays(now: now, calendar: calendar)
        return days[min(index / usedPerCookDay, days.count - 1)]
    }
}

/// Lauf 15 (P14): Stimmige Beispieldaten auf „Einkauf“. Offen sind die ersten `openRecipes` Beispiel-Rezepte (die
/// übrigen gelten als gekocht, siehe `seedForScreenshots`). Ein Eintrag nennt nur ein offenes Rezept, dem etwas fehlt;
/// gibt es keines (das offene Omelett hat alles), steht er ohne „für …“ da wie eine eigene Notiz. Getestet.
/// Lauf 17 (S12): zwei offene Rezepte aus dem Foto (Reispfanne: alles da; Gemüse-Pasta: Nudeln und Basilikum fehlen).
/// Die gekochten stehen eigens in `DemoFridge.json` unter „demo“ (`DemoData`).
/// Lauf 18 (V3, V4): alle drei Rezepte des Beispiel-Fotos sind offen (vorher zwei): „Ein Foto, drei Rezepte“ stimmt
/// auf Start, Plan, Ergebnis und „Rezepte“, und das zweite Rezept ist überall dasselbe (Zucchini-Omelett).
enum DemoShopping {
    static let openRecipes: Int = 3

    static func source(_ recipes: [RecipeIdea], openCount: Int) -> String? {
        recipes.prefix(max(openCount, 0)).first { !$0.missing.isEmpty }?.title
    }

    /// Lauf 17 (S12): Je offenes Rezept, dem etwas fehlt, steht das erste Fehlende mit „für <Rezept>“ auf der Liste; der
    /// Rest erscheint darunter als Vorschlag („Fehlt in deinen Rezepten“, `ShoppingSuggestions`). So hat jeder Eintrag
    /// eine Herkunft, die unter „Rezepte“ offen zu sehen ist.
    static func entries(_ recipes: [RecipeIdea], openCount: Int) -> [(name: String, recipe: String)] {
        var out: [(name: String, recipe: String)] = []
        for idea in recipes.prefix(max(openCount, 0)) {
            guard let first = idea.missing.first else { continue }
            out.append((name: first, recipe: idea.title))
        }
        return out
    }
}

/// Lauf 17 (S1, S2, S5–S7): Teil „demo“ in `DemoFridge.json`: gekochte Rezepte und das eine Weggeworfene. Der Kern liest
/// dieselbe Datei als Beispiel-Auswertung (`FridgeAnalysis`) und überspringt diesen Teil.
struct DemoExtras: Decodable {
    var cooked: [RecipeIdea]
    var wasted: Ingredient
}

/// Lauf 17: EINE Quelle für alle Beispiel-Bilder (Foto-Ergebnis, Kühlschrank, Rezepte, Rezept, Einkauf, Gerettet, leerer
/// Start, Abzeichen). Vorher kamen Vorrat, Verbrauchtes und Einkauf aus Texten der Übersetzungen, die Rezepte aus der
/// Datei: „5 Zutaten erkannt“ neben 8 im Kühlschrank, Eier „noch 13 Tage“ und „noch 12 Tage“, „verbraucht Reis vom
/// Vortag, Eier und Zucchini“ neben „2 gerettet“, Reis gekocht und trotzdem unter „Heute“.
/// Jetzt: Vorrat = erkannte Zutaten (Bezugsdatum heute, gleiche Tage auf jedem Bild), Verbrauchtes = Zutaten der gekochten
/// Rezepte (je Rezept an seinem Kochtag, „verbraucht“ = „gerettet“), Einkauf aus den offenen Rezepten, Abzeichen am
/// ersten Kochtag. Getestet (`testLauf17Design…`).
enum DemoData {
    static let resource: String = "DemoFridge"
    /// Geschätzter Wert je verbrauchtem Beispiel-Vorrat („≈ 6 € nicht weggeworfen“ bei vier Dingen).
    static let usedValue: Double = 1.5

    private struct File: Decodable {
        var demo: DemoExtras
    }

    static func data(bundle: Bundle = .main) -> Data? {
        bundle.url(forResource: resource, withExtension: "json").flatMap { try? Data(contentsOf: $0) }
    }

    static func analysis(bundle: Bundle = .main) -> FridgeAnalysis? {
        data(bundle: bundle).flatMap { try? JSONDecoder().decode(FridgeAnalysis.self, from: $0) }
    }

    static func extras(bundle: Bundle = .main) -> DemoExtras? {
        data(bundle: bundle).flatMap { try? JSONDecoder().decode(File.self, from: $0).demo }
    }

    /// Restliche Tage einer Beispiel-Zutat (gleich auf Foto-Ergebnis, Kühlschrank, Rezept und leerem Start).
    static func daysLeft(_ name: String, in analysis: FridgeAnalysis) -> Int? {
        analysis.ingredients.first { Pantry.normalized($0.name) == Pantry.normalized(name) }?.useWithinDays
    }

    /// Vorrat aus dem Beispiel-Foto, Bezugsdatum `now`: genau die erkannten Zutaten.
    static func pantry(_ analysis: FridgeAnalysis, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [PantryItem] {
        Pantry.merge(analysis.ingredients, into: [], now: now, calendar: calendar).new
    }

    /// Lauf 18 (V3): Merkzeit des `index`-ten offenen Beispiel-Rezepts: je eine Minute älter als das davor.
    static func openSavedAt(_ index: Int, now: Date = .now) -> Date {
        now.addingTimeInterval(-60 * Double(max(index, 0)))
    }

    /// Kochtag des `index`-ten gekochten Beispiel-Rezepts (neuestes zuerst, `DemoTimeline`).
    static func cookDay(_ index: Int, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date {
        let days: [Date] = DemoTimeline.cookDays(now: now, calendar: calendar)
        return days[min(max(index, 0), days.count - 1)]
    }

    /// Verbrauchte Vorräte: die Zutaten der gekochten Rezepte, verbraucht an deren Kochtag.
    static func used(_ extras: DemoExtras, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [(name: String, usedAt: Date)] {
        var out: [(name: String, usedAt: Date)] = []
        for (index, idea) in extras.cooked.enumerated() {
            let day: Date = cookDay(index, now: now, calendar: calendar)
            for name in idea.uses { out.append((name: name, usedAt: day)) }
        }
        return out
    }

    /// Lauf 17 (S6): Abzeichen „Erster Blick“ und „Erstes Gericht“ am ersten Kochtag (dem ältesten), passend zur
    /// Wochenleiste; vorher stand dort das Datum des Bildschirmfotos.
    static func badgeDates(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [String: Date] {
        let first: Date = DemoTimeline.cookDays(now: now, calendar: calendar).last ?? now
        return ["first_scan": first, "first_cook": first]
    }

    /// Nur für Bildschirmfotos: die Abzeichen-Daten vor dem Anlegen des `BadgeStore` hinterlegen (er liest sie beim Start).
    static func prefillBadges(_ defaults: UserDefaults = .standard, key: String = "core.badges", now: Date = .now) {
        let dates: [String: Double] = badgeDates(now: now).mapValues { $0.timeIntervalSince1970 }
        defaults.set(dates, forKey: key)
    }
}

/// Lauf 10 (K12, soweit App-Mittel): leichte Umriss-Symbole in der Menüleiste statt gefüllter schwarzer. Grund, Größe und
/// die graue Auswahl-Kapsel gehören zur Leiste von iOS.
/// Lauf 17 (S8): Reiter „Gerettet“ mit dem eigenen Symbol `KitchenSymbols.saved` (Rettungsring) statt des Blatts, das im
/// Fragebogen „vegan“ heißt.
/// Lauf 20 „Zeitleiste“: dasselbe eigene Zeichen, jetzt `leaf.arrow.triangle.circlepath` (Bau-Hinweis 5).
/// Lauf 21 (AC8): `fork.knife.circle` (las sich nicht mehr als „Aktualisieren“, `KitchenSymbols`).
enum KitchenTabs {
    static let symbols: [String] = ["refrigerator", "book", "cart", KitchenSymbols.saved]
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
            // Lauf 20 „Zeitleiste“: Start ohne Profil-Knopf und ohne „gerettet“-Kapsel (Kamera oben rechts); das Profil
            // steht oben rechts auf „Gerettet“ wie im Entwurf E-4.
            // Lauf 23 (AF8): dasselbe Profil-Symbol auch rechts in der Datumszeile des Starts.
            HomeView(onScan: { showScan = true }, onOpenProfile: { showProfile = true })
                .tabItem { tabLabel(T("tab.fridge"), KitchenTabs.symbols[0]) }
                .tag("home")
            // Lauf 25 (AJ15): das Profil-Symbol oben rechts auf allen vier Reitern (vorher nur Start und Gerettet).
            SavedRecipesView(onScan: { showScan = true }, onOpenProfile: { showProfile = true })
                .tabItem { tabLabel(T("tab.recipes"), KitchenTabs.symbols[1]) }
                .tag("recipes")
            ShoppingScreen(onOpenProfile: { showProfile = true })
                .tabItem { tabLabel(T("tab.shopping"), KitchenTabs.symbols[2]) }
                .tag("shopping")
            ProgressScreen(onScan: { showScan = true }, onOpenProfile: { showProfile = true })
                .tabItem { tabLabel(T("tab.progress"), KitchenTabs.symbols[3]) }
                .tag("progress")
        }
        .tint(Kitchen.ink)
        .badgeCelebration(store: badges)
        .sheet(isPresented: $showProfile) {
            ProfileScreen().presentationDragIndicator(.visible)
        }
        .onAppear { seedForScreenshots() }
        // An anderer Stelle weitergemacht: „Rückgängig“ hat ausgedient.
        .onChange(of: tab) { _, _ in UndoCenter.shared.clear() }
        .onChange(of: showScan) { _, open in if open { UndoCenter.shared.clear() } }
        .saveAlert(saveNotice)
        .fullScreenCover(isPresented: $showScan) {
            ScanGate(onClose: { showScan = false }) {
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

    /// „Nicht gesichert“ erst zeigen, wenn nichts mehr über der Seite liegt (Kamera, Profil).
    private var saveNotice: Binding<Bool> {
        let isShown: Bool = SaveNotice.shared.isShown && !showScan && !showProfile
        return Binding(get: { isShown }, set: { SaveNotice.shared.isShown = $0 })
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
              let demo = DemoData.analysis(),
              let extras = DemoData.extras() else { return }
        Self.didSeed = true
        // Lauf 17: alles aus `DemoData` (eine Datei, ein Bezugsdatum). Offen: die ersten Rezepte des Beispiel-Fotos (heute
        // gezeigt); gekocht: die Rezepte aus „demo“, an den Kochtagen aus `DemoTimeline` (heute, gestern).
        seedPantry(demo, extras: extras)
        for idea in demo.recipes.prefix(DemoShopping.openRecipes) {
            let recipe = SavedRecipe(idea: idea, photo: nil)
            // Lauf 18 (V3): in der Reihenfolge der Datei gemerkt (das erste ist das neueste), damit „Rezepte“ bei gleicher
            // Rettung dieselbe Reihenfolge zeigt wie die Ergebnis-Seite.
            recipe.savedAt = DemoData.openSavedAt(demo.recipes.firstIndex(of: idea) ?? 0)
            recipe.openedAt = recipe.savedAt
            context.insert(recipe)
        }
        for (index, idea) in extras.cooked.enumerated() {
            let recipe = SavedRecipe(idea: idea, photo: nil)
            let day: Date = DemoData.cookDay(index)
            recipe.savedAt = day
            recipe.openedAt = day
            recipe.cookedAt = day
            // Lauf 17 (S7): „verbraucht Kartoffeln und Paprika“ und „2 gerettet“ zählen dasselbe: die Zutaten des Rezepts,
            // die als verbrauchte Vorräte angelegt sind (`DemoData.used`).
            recipe.rescuedCount = idea.uses.count
            context.insert(recipe)
        }
        try? context.save()
        // Die Abzeichen-Daten hat `RestlosApp` schon vor dem Start hinterlegt (`DemoData.prefillBadges`); hier kommt nur
        // dazu, was sonst noch erfüllt ist.
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }

    private func seedPantry(_ demo: FridgeAnalysis, extras: DemoExtras) {
        let calendar = TextLanguage.calendar
        func day(_ n: Int) -> Date { calendar.date(byAdding: .day, value: n, to: .now) ?? .now }
        // Lauf 17 (S2, S5): Vorrat = genau die Zutaten des Beispiel-Fotos, Bezugsdatum heute (vorher gestern plus drei
        // Dinge aus den Übersetzungen, die im Foto fehlten).
        for item in DemoData.pantry(demo) { context.insert(item) }
        for entry in DemoData.used(extras) {
            // Lauf 12 (M2): verbraucht an den Kochtagen (je zwei), damit Woche, Tageskreise und Monat zusammenpassen.
            let item = PantryItem(name: entry.name, amount: "", category: "produce",
                                  useBy: entry.usedAt, estValue: DemoData.usedValue, addedAt: day(-6))
            item.usedAt = entry.usedAt
            context.insert(item)
        }
        let wasted = PantryItem(name: extras.wasted.name, amount: extras.wasted.amount, category: extras.wasted.category,
                                useBy: day(-3), estValue: extras.wasted.estValue, addedAt: day(-9))
        wasted.discardedAt = day(-2)
        context.insert(wasted)
        // Lauf 15 (P14), Lauf 17 (S12): Die Einkaufsliste nennt nur offene Rezepte, denen wirklich etwas fehlt
        // (`DemoShopping.entries`), jeder Eintrag mit „für <Rezept>“.
        for entry in DemoShopping.entries(demo.recipes, openCount: DemoShopping.openRecipes) {
            context.insert(ShoppingItem(name: entry.name, fromRecipe: entry.recipe))
        }
    }
}
