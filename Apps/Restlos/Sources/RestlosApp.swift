import SwiftUI
import SwiftData
import PhotoCore

@main
struct RestlosApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        let demo = Bundle.main.url(forResource: "DemoFridge", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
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
        // Dieselben Modelle wie im Test `testPantrySurvivesRestart` (RestlosStore).
        .modelContainer(for: RestlosStore.models)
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
        let rescued = cooked.reduce(0) { $0 + ($1.idea?.uses.count ?? 0) }
        badges.evaluate("first_scan", when: !all.isEmpty)
        badges.evaluate("first_cook", when: !cooked.isEmpty)
        badges.evaluate("cook_5", when: cooked.count >= 5)
        badges.evaluate("cook_20", when: cooked.count >= 20)
        badges.evaluate("rescue_25", when: rescued >= 25)
        badges.evaluate("week_goal", when: cookedThisWeek(all) >= weeklyGoal)
        badges.evaluate("streak_3", when: Streaks.compute(dates: cooked.compactMap(\.cookedAt)).current >= 3)
    }
}
