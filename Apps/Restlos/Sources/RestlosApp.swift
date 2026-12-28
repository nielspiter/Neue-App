import SwiftUI
import SwiftData
import PhotoCore

@main
struct RestlosApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    /// Lauf 13: einmal beim Start angelegt (`RestlosStore.makeContainer`).
    private let container: ModelContainer = RestlosStore.makeContainer()

    init() {
        let demo = Bundle.main.url(forResource: "DemoFridge", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
        KitchenTabBar.apply()
        KitchenNavBar.apply()
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                onAnswers: { _ in },
                plan: { answers, next in
                    KitchenProfileView(answers: answers, onContinue: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        // Dieselben Modelle wie im Test `testPantrySurvivesRestart` (RestlosStore). Lauf 13: mit Fassung 1 und Umzugsplan
        // (`RestlosStore.makeContainer`, Test `testLauf13SchemaVersionOne`).
        .modelContainer(container)
    }
}

/// Lauf 4, D17: Wie weit jedes Abzeichen ist (dieselben Regeln wie `Achievements.evaluate`), für die eigene Zeile
/// „Nächstes: … (2 von 5)“ unter „Gerettet“ statt des Rasters aus dem Kern.
enum BadgeProgress {
    struct Counts: Equatable {
        var saved: Int = 0
        var cooked: Int = 0
        var rescued: Int = 0
        var week: Int = 0
        var goal: Int = 3
        var streak: Int = 0
    }

    struct Step: Equatable {
        let id: String
        let have: Int
        let need: Int
        var fraction: Double { need > 0 ? Double(have) / Double(need) : 0 }
    }

    /// Stand eines Abzeichens, `have` höchstens `need`.
    static func step(_ id: String, counts: Counts) -> Step? {
        func make(_ value: Int, _ need: Int) -> Step {
            Step(id: id, have: min(max(value, 0), need), need: need)
        }
        switch id {
        case "first_scan": return make(counts.saved, 1)
        case "first_cook": return make(counts.cooked, 1)
        case "cook_5": return make(counts.cooked, 5)
        case "cook_20": return make(counts.cooked, 20)
        case "rescue_25": return make(counts.rescued, 25)
        case "week_goal": return make(counts.week, max(counts.goal, 1))
        case "streak_3": return make(counts.streak, 3)
        default: return nil
        }
    }

    /// Das gesperrte Abzeichen, das am nächsten ist; bei Gleichstand das frühere in der Liste. `nil`, wenn alle da sind.
    static func next(order: [String], unlocked: Set<String>, counts: Counts) -> Step? {
        var best: Step?
        for id in order where !unlocked.contains(id) {
            guard let candidate = step(id, counts: counts) else { continue }
            if let current = best, candidate.fraction <= current.fraction { continue }
            best = candidate
        }
        return best
    }

    /// Linien-Fassung eines SF-Symbols („leaf.fill“ → „leaf“).
    static func lineSymbol(_ name: String) -> String {
        name.hasSuffix(".fill") ? String(name.dropLast(5)) : name
    }
}

/// Wöchentliches Ziel und Abzeichen.
@MainActor
enum Achievements {
    static var weeklyGoal: Int { OnboardingStore.load().int("goal") ?? 3 }

    static func cookedThisWeek(_ recipes: [SavedRecipe]) -> Int {
        let calendar = Calendar.current
        return recipes.filter { recipe in
            guard let cooked = recipe.cookedAt else { return false }
            return calendar.isDate(cooked, equalTo: .now, toGranularity: .weekOfYear)
        }.count
    }

    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let all = (try? context.fetch(FetchDescriptor<SavedRecipe>())) ?? []
        let cooked = all.filter { $0.cookedAt != nil }
        // Lauf 8 (E12-Rest): abgebuchte Vorräte, wie auf den Karten.
        let rescued: Int = SavedRecipe.rescuedTotal(cooked)
        badges.evaluate("first_scan", when: !all.isEmpty)
        badges.evaluate("first_cook", when: !cooked.isEmpty)
        badges.evaluate("cook_5", when: cooked.count >= 5)
        badges.evaluate("cook_20", when: cooked.count >= 20)
        badges.evaluate("rescue_25", when: rescued >= 25)
        badges.evaluate("week_goal", when: cookedThisWeek(all) >= weeklyGoal)
        badges.evaluate("streak_3", when: Streaks.compute(dates: cooked.compactMap(\.cookedAt)).current >= 3)
    }
}
