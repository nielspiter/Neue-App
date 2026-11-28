import SwiftUI
import SwiftData
import PhotoCore

@main
struct FarbsaisonApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        let demo = Bundle.main.url(forResource: "DemoColor", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                plan: { answers, next in PlanView(answers: answers, onContinue: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: [TypeReading.self, GarmentCheck.self])
    }
}

/// Abzeichen auswerten.
@MainActor
enum Achievements {
    static let sharedKey = "farbsaison.shared"

    static func evaluate(readings: [TypeReading], checks: [GarmentCheck], badges: BadgeStore) {
        badges.evaluate("first_reading", when: !readings.isEmpty)
        badges.evaluate("shared", when: UserDefaults.standard.bool(forKey: sharedKey))
        badges.evaluate("first_check", when: !checks.isEmpty)
        badges.evaluate("checks_10", when: checks.count >= 10)
        badges.evaluate("finds_5", when: ColorInsights.goodFinds(checks) >= 5)
        badges.evaluate("avoided_3", when: ColorInsights.avoidedMistakes(checks) >= 3)
        badges.evaluate("wardrobe_5", when: ColorInsights.ownedCount(checks) >= 5)
    }

    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let readings = (try? context.fetch(FetchDescriptor<TypeReading>())) ?? []
        let checks = (try? context.fetch(FetchDescriptor<GarmentCheck>())) ?? []
        evaluate(readings: readings, checks: checks, badges: badges)
    }
}
