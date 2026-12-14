import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich: eigene Menüleiste „Bon-Reiter“ (Start · Kochbücher · Plan · Einkauf, rechts „+ Rezept“), Einstellungen oben rechts auf Start.
/// Eigene Leiste, weil `TabShell` des Kerns einen Kamera-Knopf hat; hier öffnet „+ Rezept“ das Blatt „Neues Rezept holen“.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @State private var nav = AppNav()
    @State private var addFlow = AddFlow()
    @State private var appearanceReady = false
    @MainActor private static var didSeed = false

    private struct TabItem: Identifiable {
        let id: AppNav.Tab
        let title: String
        let symbol: String
        let selectedSymbol: String
    }

    private var items: [TabItem] {
        [
            TabItem(id: .home, title: T("tab.home"), symbol: "house", selectedSymbol: "house.fill"),
            TabItem(id: .cookbooks, title: T("tab.cookbooks"), symbol: "book.closed", selectedSymbol: "book.closed.fill"),
            TabItem(id: .plan, title: T("tab.plan"), symbol: "calendar", selectedSymbol: "calendar"),
            TabItem(id: .shopping, title: T("tab.shopping"), symbol: "list.bullet", selectedSymbol: "list.bullet")
        ]
    }

    var body: some View {
        Group {
            if appearanceReady {
                content
            } else {
                // Einen Augenblick warten, bis die Titelschrift eingestellt ist (gilt nur für neu erzeugte Leisten).
                Palette.bg.ignoresSafeArea()
            }
        }
        .onAppear {
            BonAppearance.apply()
            appearanceReady = true
        }
    }

    private var content: some View {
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
            bar
        }
        .environment(nav)
        .steelBackground()
        .tint(Palette.accent)
        .sheet(isPresented: $nav.showAdd) {
            AddRecipeSheet(flow: addFlow)
                .environment(nav)
                .environment(core)
        }
        .reviewPrompt(core: core, isBusy: nav.showAdd)
        .onAppear(perform: seedForScreenshots)
    }

    /// Menüleiste „Bon-Reiter“: hell auf Edelstahl unter einer 6-pt-Schiene, vier ungleich breite Reiter (der aktive als weißer Bon
    /// mit rotem Strich oben), rechts der breite rote Knopf „+ Rezept“. Passt es nicht (große Schrift, lange Wörter), teilen sich die
    /// Reiter die Breite und der Knopf zeigt nur das Plus.
    private var bar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Palette.rail)
                .frame(height: Bon.rail)
                .accessibilityHidden(true)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 2) {
                    ForEach(items) { tabButton($0, stretch: false) }
                    Spacer(minLength: 8)
                    plusButton(compact: false)
                }
                HStack(alignment: .center, spacing: 2) {
                    ForEach(items) { tabButton($0, stretch: true) }
                    plusButton(compact: true)
                }
            }
            .padding(.leading, 8)
            .padding(.trailing, 10)
            .padding(.bottom, 4)
        }
        .background(Palette.bg.ignoresSafeArea(edges: .bottom))
    }

    private func tabButton(_ item: TabItem, stretch: Bool) -> some View {
        let on = nav.tab == item.id
        return Button {
            if !on { Haptics.tick() }
            nav.tab = item.id
        } label: {
            VStack(spacing: 3) {
                Image(systemName: on ? item.selectedSymbol : item.symbol)
                    .font(.system(size: 20, weight: .semibold))
                    .frame(height: 24)
                Text(item.title)
                    .font(Typo.tab(13, heavy: on))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 7)
            .padding(.top, 9)
            .padding(.bottom, 6)
            .frame(maxWidth: stretch ? .infinity : nil, minHeight: 58)
            .background(on ? Palette.card : Color.clear)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(on ? Palette.accent : Color.clear)
                    .frame(height: 3)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    /// Breiter roter Bon-Knopf „+ Rezept“ (52 hoch), knapp nur mit Plus.
    private func plusButton(compact: Bool) -> some View {
        Button {
            Haptics.tap()
            nav.showAdd = true
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .bold))
                if !compact {
                    Text(T("tab.add"))
                        .font(Typo.button(17, heavy: true))
                        .lineLimit(1)
                }
            }
            .foregroundStyle(Palette.onAccent)
            .padding(.horizontal, 14)
            .frame(minWidth: 52, minHeight: 52)
            .background(Palette.accent)
            .contentShape(Rectangle())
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
        guard defaults.bool(forKey: "seedDemo"), !Self.didSeed else { return }
        Self.didSeed = true
        DemoData.seed(into: context)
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

        let days = Week.days(from: Week.start(of: .now))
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
