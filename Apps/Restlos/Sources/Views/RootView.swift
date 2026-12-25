import SwiftUI
import SwiftData
import PhotoCore

struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @State private var tab = "fridge"
    @State private var showScan = false
    /// „Ich“ liegt hinter dem Knopf oben rechts im Kühlschrank.
    @State private var showProfile = false

    var body: some View {
        ZStack {
            main.accessibilityHidden(showProfile)
            // Kein Blatt: Über einem offenen Blatt könnte der Kern die Bezahlseite nicht zeigen.
            if showProfile {
                ProfileScreen(onClose: { withAnimation(.easeInOut(duration: 0.25)) { showProfile = false } })
                    .transition(.move(edge: .trailing))
                    .zIndex(1)
            }
        }
        .background(Kante.grund.ignoresSafeArea())
        .schriftgrenze()
        .badgeCelebration(store: badges)
        .onAppear(perform: prepareScreenshots)
        .fullScreenCover(isPresented: $showScan) { scanFlow }
        .reviewPrompt(core: core, isBusy: showScan)
        .onChange(of: core.wantsImmediateScan, initial: true) { _, wants in
            guard wants else { return }
            core.wantsImmediateScan = false
            showScan = true
        }
    }

    private var main: some View {
        VStack(spacing: 0) {
            TabView(selection: $tab) {
                FridgeView(onScan: { showScan = true }, onProfile: { withAnimation(.easeInOut(duration: 0.25)) { showProfile = true } })
                    .tag("fridge")
                    .toolbar(.hidden, for: .tabBar)
                RecipesView(onScan: { showScan = true })
                    .tag("recipes")
                    .toolbar(.hidden, for: .tabBar)
                ShoppingView()
                    .tag("shopping")
                    .toolbar(.hidden, for: .tabBar)
                BalanceView(onScan: { showScan = true })
                    .tag("balance")
                    .toolbar(.hidden, for: .tabBar)
            }
            RestlosTabBar(selection: $tab)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    private var scanFlow: some View {
        ScanFlowView<FridgeAnalysis, FridgeResultView>(
            config: AppRecipe.scanConfig(answers: OnboardingStore.load(), useFirst: urgentNames()),
            countsAsScan: { $0.isFoodScene && !$0.recipes.isEmpty },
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
        .schriftgrenze()
    }

    /// Was in den nächsten zwei Tagen weg muss: geht als Hinweis an die KI. Verdorbenes Fleisch und verdorbener Fisch nie.
    private func urgentNames() -> [String] {
        let open = ((try? context.fetch(FetchDescriptor<PantryItem>(sortBy: [SortDescriptor(\.useBy)]))) ?? []).filter(\.isOpen)
        return Pantry.useFirst(open)
    }

    private func prepareScreenshots() {
        #if DEBUG
        if let start = UserDefaults.standard.string(forKey: "startTab") {
            switch start {
            case "profile": showProfile = true
            case "home", "pantry": tab = "fridge"
            case "progress": tab = "balance"
            default: tab = start
            }
        }
        DemoSeed.runIfRequested(context: context, badges: badges)
        #endif
    }
}

#if DEBUG
/// Beispieldaten für automatische Bildschirmfotos (`-seedDemo YES`, dazu `-seedEvening YES` = Stand nach dem Kochen).
/// Sie ersetzen, was schon da ist, damit jedes Bild vom selben Stand ausgeht.
@MainActor
enum DemoSeed {
    /// Nur einmal pro Start, onAppear kann mehrfach kommen.
    private static var didRun = false

    static func runIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"), !didRun,
              let url = Bundle.main.url(forResource: "DemoFridge", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(FridgeAnalysis.self, from: data) else { return }
        didRun = true
        try? context.delete(model: SavedRecipe.self)
        try? context.delete(model: PantryItem.self)
        try? context.delete(model: ShoppingItem.self)
        badges.reset()
        defaults.set(T("staples.defaults"), forKey: Staples.key)

        let isEvening = defaults.bool(forKey: "seedEvening")
        for item in Pantry.merge(demo.ingredients, into: []).new { context.insert(item) }
        seedWeek(context)
        for (index, idea) in demo.recipes.enumerated() {
            // Der Grünkohlsalat bleibt nur Vorschlag: Gespeichert sind das erste und das letzte Rezept.
            guard index != 1 else { continue }
            let recipe = SavedRecipe(idea: idea, photo: nil)
            recipe.savedAt = Date.now.addingTimeInterval(Double(-index) * 60)
            context.insert(recipe)
        }
        for name in T("demo.shopping").split(separator: "|") {
            let isMissing = demo.recipes.last?.missing.contains(String(name)) ?? false
            context.insert(ShoppingItem(name: String(name), fromRecipe: isMissing ? demo.recipes.last?.title : nil))
        }
        let bought = ShoppingItem(name: T("demo.bought"))
        bought.done = true
        context.insert(bought)
        try? context.save()
        if isEvening { cookFirst(demo, context) }
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }

    /// Diese Woche schon gegessen, weggeworfen und gekocht. Alles frühestens am Wochenanfang, damit es an jedem Tag in die Woche fällt.
    private static func seedWeek(_ context: ModelContext) {
        let start = Calendar.current.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
        let span = max(Date.now.timeIntervalSince(start), 60)
        func moment(_ part: Double) -> Date { start.addingTimeInterval(span * part) }
        let used = T("demo.used").split(separator: "|").map(String.init)
        for (index, name) in used.enumerated() {
            let item = PantryItem(name: name, amount: "", category: "produce", useBy: .now, estValue: [1.2, 1.5, 1.8, 1.6][index % 4], addedAt: moment(0))
            item.usedAt = moment(0.2 + 0.1 * Double(index))
            context.insert(item)
        }
        let wasted = PantryItem(name: T("demo.wasted"), amount: "", category: "dairy", useBy: moment(0.5), estValue: 0.9, addedAt: moment(0))
        wasted.discardedAt = moment(0.6)
        context.insert(wasted)
        let steps = [T("demo.cooked.step")]
        let pan = SavedRecipe(idea: RecipeIdea(title: T("demo.cooked"), minutes: 25, difficulty: "easy", servings: 2, uses: Array(used.prefix(2)),
                                               missing: [], steps: steps, kcalPerServing: 520), photo: nil)
        pan.savedAt = moment(0.1)
        pan.cookedAt = moment(0.15)
        context.insert(pan)
        // Vorige Woche, zählt also nicht zum Wochenziel.
        let eggs = SavedRecipe(idea: RecipeIdea(title: T("demo.cooked2"), minutes: 15, difficulty: "easy", servings: 1,
                                                uses: T("demo.cooked2.uses").split(separator: "|").map(String.init), missing: [],
                                                steps: [T("demo.cooked2.step")], kcalPerServing: 300), photo: nil)
        eggs.savedAt = start.addingTimeInterval(-3 * 86_400)
        eggs.cookedAt = eggs.savedAt
        context.insert(eggs)
    }

    /// Stand nach dem Abendessen: Reis und Zucchini gegessen, zwei Eier übrig.
    private static func cookFirst(_ demo: FridgeAnalysis, _ context: ModelContext) {
        guard let idea = demo.recipes.first else { return }
        let items = ((try? context.fetch(FetchDescriptor<PantryItem>())) ?? []).filter(\.isOpen)
        for item in items {
            guard let index = idea.uses.firstIndex(where: { Pantry.matches($0, item.name) }) else { continue }
            switch Leftover.after(have: item.amount, used: idea.amount(ofUse: index)) {
            case .gone: item.usedAt = Date.now.addingTimeInterval(Double(-item.daysLeft()))
            case .rest(let amount): item.amount = amount
            case .some: break
            }
        }
        let saved = (try? context.fetch(FetchDescriptor<SavedRecipe>())) ?? []
        saved.first { $0.title == idea.title }?.cookedAt = .now
        try? context.save()
    }
}
#endif
