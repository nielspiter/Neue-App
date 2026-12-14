import SwiftUI
import SwiftData
import PhotoCore

@main
struct ZutatenklarApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    /// Gewählte Sprache (Profil → Sprache): setzt Zahlen- und Datumsformat; die Texte zeichnet `RootView` neu.
    @AppStorage(AppLanguageChoice.defaultsKey) private var language = ""

    init() {
        ZKStyle.registerFonts()
        let demo = Bundle.main.url(forResource: "DemoLabel", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in DietProfile(answers: answers).save() },
                plan: { answers, next in
                    PlanView(profile: DietProfile(answers: answers), onContinue: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, language.isEmpty ? AppLanguageChoice.locale : Locale(identifier: language))
        }
        .modelContainer(for: Check.self)
    }
}

/// Abzeichen. Belohnt Sorgfalt (nachfragen, Antwort eintragen), nie "viele rote Produkte".
@MainActor
enum Achievements {
    static func evaluate(checks: [Check], badges: BadgeStore) {
        badges.evaluate("first_check", when: !checks.isEmpty)
        badges.evaluate("checks_10", when: checks.count >= 10)
        badges.evaluate("asked", when: checks.contains { $0.askedMakerAt != nil })
        badges.evaluate("answered", when: checks.contains { $0.makerAnswered })
        badges.evaluate("shelf_5", when: checks.filter(\.onShelf).count >= 5)
        let device = AppLanguageChoice.current
        badges.evaluate("abroad", when: checks.contains { check in
            let code = check.reading?.product.labelLanguage.lowercased().prefix(2) ?? ""
            return !code.isEmpty && code != device.prefix(2)
        })
    }

    static func evaluate(context: ModelContext, badges: BadgeStore) {
        evaluate(checks: (try? context.fetch(FetchDescriptor<Check>())) ?? [], badges: badges)
    }
}

/// Einmalige Erinnerung, ob der Hersteller geantwortet hat (lokal auf dem iPhone).
enum AnswerReminder {
    static func schedule(for check: Check) {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: "shotScan"), !defaults.bool(forKey: "seedDemo") else { return }
        let id = "zutatenklar.answer.\(check.persistentModelID.hashValue)"
        let body = T("rem.answer", check.productName.isEmpty ? T("product.unknown") : check.productName)
        Task {
            guard await Reminders.requestPermission() else { return }
            await Reminders.scheduleOnce(id: id, afterDays: 7, hour: 18, title: "Zutatenklar", body: body)
        }
    }
}
