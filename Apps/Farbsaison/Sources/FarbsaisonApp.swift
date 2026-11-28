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
        .modelContainer(for: TypeReading.self)
    }
}

/// Abzeichen auswerten.
@MainActor
enum Achievements {
    static let sharedKey = "farbsaison.shared"
    static let drapeKey = "farbsaison.drapeUsed"
    static let neighbourKey = "farbsaison.neighbourCompared"

    static func evaluate(readings: [TypeReading], badges: BadgeStore) {
        let defaults = UserDefaults.standard
        let current = readings.first?.type
        let confirmations = current.map { ColorInsights.confirmations(readings, for: $0) } ?? 0
        badges.evaluate("first_reading", when: readings.contains { !$0.isManual })
        badges.evaluate("confirmed", when: confirmations >= 2)
        badges.evaluate("steady", when: confirmations >= 3)
        badges.evaluate("drape", when: defaults.bool(forKey: drapeKey))
        badges.evaluate("neighbour", when: defaults.bool(forKey: neighbourKey))
        badges.evaluate("shared", when: defaults.bool(forKey: sharedKey))
    }

    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let readings = (try? context.fetch(FetchDescriptor<TypeReading>(sortBy: [SortDescriptor(\.date, order: .reverse)]))) ?? []
        evaluate(readings: readings, badges: badges)
    }

    static func mark(_ key: String, context: ModelContext, badges: BadgeStore) {
        UserDefaults.standard.set(true, forKey: key)
        evaluate(context: context, badges: badges)
    }
}
