import SwiftUI
import SwiftData
import PhotoCore

/// Hauptbereich: eigene Leiste wie beim Leitbild (Start · Kochbücher · [+] · Plan · Einkauf), Profil oben rechts auf Start.
/// Eigene Leiste, weil `TabShell` des Kerns einen Kamera-Knopf hat; hier öffnet das Plus das Blatt „Rezept speichern“.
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

    private var leftItems: [TabItem] {
        [
            TabItem(id: .home, title: T("tab.home"), symbol: "house", selectedSymbol: "house.fill"),
            TabItem(id: .cookbooks, title: T("tab.cookbooks"), symbol: "book.closed", selectedSymbol: "book.closed.fill")
        ]
    }

    private var rightItems: [TabItem] {
        [
            TabItem(id: .plan, title: T("tab.plan"), symbol: "calendar", selectedSymbol: "calendar"),
            TabItem(id: .shopping, title: T("tab.shopping"), symbol: "basket", selectedSymbol: "basket.fill")
        ]
    }

    var body: some View {
        Group {
            if appearanceReady {
                content
            } else {
                // Einen Augenblick warten, bis die Serifen-Titel eingestellt sind (gilt nur für neu erzeugte Leisten).
                Palette.paper.ignoresSafeArea()
            }
        }
        .onAppear {
            HeftAppearance.apply()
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
        .paperBackground()
        .tint(Palette.tomato)
        .sheet(isPresented: $nav.showAdd) {
            AddRecipeSheet(flow: addFlow)
                .environment(nav)
                .environment(core)
        }
        .reviewPrompt(core: core, isBusy: nav.showAdd)
        .onAppear(perform: seedForScreenshots)
    }

    /// Leiste mit rundem Plus-Knopf in der Mitte (Entwurf Start-A1).
    private var bar: some View {
        HStack(alignment: .bottom, spacing: 0) {
            ForEach(leftItems) { tabButton($0) }
            plusButton
            ForEach(rightItems) { tabButton($0) }
        }
        .padding(.top, 6)
        .padding(.bottom, 2)
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    private func tabButton(_ item: TabItem) -> some View {
        let on = nav.tab == item.id
        return Button {
            if !on { Haptics.tick() }
            nav.tab = item.id
        } label: {
            VStack(spacing: 3) {
                Image(systemName: on ? item.selectedSymbol : item.symbol)
                    .font(.system(size: 21, weight: .regular))
                    .frame(height: 26)
                Text(item.title)
                    .font(.caption2.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .foregroundStyle(on ? Palette.tomato : Palette.muted)
            .frame(maxWidth: .infinity, minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private var plusButton: some View {
        Button {
            Haptics.tap()
            nav.showAdd = true
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(Palette.onAccent)
                .frame(width: 62, height: 62)
                .background(
                    LinearGradient(colors: [Palette.tomato, Palette.tomatoDeep], startPoint: .top, endPoint: .bottom),
                    in: Circle()
                )
                .overlay(Circle().strokeBorder(Palette.paper, lineWidth: 5))
                .shadow(color: Palette.tomatoDeep.opacity(0.25), radius: 8, y: 3)
        }
        .buttonStyle(.plain)
        .offset(y: -14)
        .frame(maxWidth: .infinity)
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
