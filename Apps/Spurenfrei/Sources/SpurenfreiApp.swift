import SwiftUI
import SwiftData
import PhotoCore

@main
struct SpurenfreiApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    /// Lauf 14: Datenbank über das versionierte Schema mit Umstellungsplan (`SpurenfreiStore`).
    private let container: ModelContainer

    init() {
        container = SpurenfreiStore.appContainer()
        let demo = Bundle.main.url(forResource: "DemoCheck", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
        // Lauf 12 (Y1): Antippen der Erinnerung öffnet „Produkte“ (vor der ersten Mitteilung einhängen).
        ReminderTapRouter.install()
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                plan: { answers, next in ShieldPlanView(profile: AllergyProfile(answers: answers), onContinue: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(\.calendar, TextLanguage.calendar)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(container)
    }
}

/// Schlüssel für kleine Einstellungen (nur auf dem Gerät).
enum Keys {
    static let cardShown = "spurenfrei.cardShown"
    static let cardLanguage = "spurenfrei.cardLanguage"
}

/// Abzeichen auswerten.
@MainActor
enum Achievements {
    static func evaluate(checks: [Check], badges: BadgeStore) {
        let usable = checks.filter { $0.analysis?.isUsable ?? true }
        badges.evaluate("first_check", when: !usable.isEmpty)
        badges.evaluate("checks_10", when: usable.count >= 10)
        badges.evaluate("checks_50", when: usable.count >= 50)
        badges.evaluate("card", when: UserDefaults.standard.bool(forKey: Keys.cardShown))
        badges.evaluate("recheck", when: ShelfInsights.recheckedProducts(usable) >= 1)
        badges.evaluate("abroad", when: usable.contains { ShelfInsights.isForeign($0) })
        badges.evaluate("menu", when: usable.contains { $0.kind == .menu })
    }

    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let all = (try? context.fetch(FetchDescriptor<Check>())) ?? []
        evaluate(checks: all, badges: badges)
    }

    static func noteCardShown(context: ModelContext, badges: BadgeStore) {
        UserDefaults.standard.set(true, forKey: Keys.cardShown)
        evaluate(context: context, badges: badges)
    }
}
