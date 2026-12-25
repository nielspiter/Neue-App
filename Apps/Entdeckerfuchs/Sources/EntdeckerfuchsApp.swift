import SwiftUI
import SwiftData
import PhotoCore

@main
struct EntdeckerfuchsApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        let demo = Bundle.main.url(forResource: "DemoFind", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                // Platz "persönlicher Plan": hier richten die Eltern die App ein (Elternsperre, Zustimmung).
                plan: { _, next in ParentSetupView(onContinue: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: Find.self)
    }
}

/// Abzeichen auswerten. Keine Serien, die verfallen, und nichts, was nur mit Abo geht.
@MainActor
enum Achievements {
    static func evaluate(finds: [Find], badges: BadgeStore) {
        badges.evaluate("first", when: !finds.isEmpty)
        badges.evaluate("five", when: finds.count >= 5)
        badges.evaluate("twenty", when: finds.count >= 20)
        badges.evaluate("animals", when: finds.filter { $0.category == .animals }.count >= 3)
        badges.evaluate("vehicles", when: finds.filter { $0.category == .vehicles }.count >= 3)
        badges.evaluate("plants", when: finds.filter { $0.category == .plants }.count >= 3)
        for category in [FindCategory.nature, .home, .food, .tech, .buildings, .toys] {
            badges.evaluate(category.rawValue, when: finds.filter { $0.category == category }.count >= 3)
        }
        let month = MonthChallenge.ofTheMonth()
        badges.evaluate("month", when: month.progress(finds: finds) >= month.target)
        badges.evaluate("allpages", when: Set(finds.map(\.category)).count == FindCategory.allCases.count)
        badges.evaluate("quiz", when: finds.reduce(0) { $0 + $1.quizCorrect } >= 10)
        badges.evaluate("mission", when: finds.contains { find in
            Mission.ofTheDay(find.date).isMet(by: find)
        })
    }

    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let all = (try? context.fetch(FetchDescriptor<Find>())) ?? []
        evaluate(finds: all, badges: badges)
    }
}
