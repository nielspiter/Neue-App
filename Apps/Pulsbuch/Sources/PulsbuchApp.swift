import SwiftUI
import SwiftData
import PhotoCore

@main
struct PulsbuchApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @State private var people = People()
    @AppStorage(LanguageChoice.storageKey) private var language = ""

    init() {
        // Vor dem ersten Zeichnen: Auch die Kern-Seiten (Fragebogen, Bezahlseite) sprechen die gewählte Sprache.
        AppRecipe.applyLanguage()
        let core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
        // Die Premium-Seite ist eine eigene (`OfferView`); die des Kerns erscheint nie.
        core.isPaywallPresented = false
        _core = State(initialValue: core)
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { AppRecipe.apply($0, people: people) },
                plan: { _, next in PlanView(onContinue: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(people)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, LanguageChoice.locale)
            .environment(\.onboardingHero, AnyView(WelcomeHero()))
            .id(language)
            .onChange(of: language) { _, _ in
                AppRecipe.applyLanguage()
                core.paywall = AppRecipe.paywall
                badges = BadgeStore(badges: AppRecipe.badges)
                // Die Mitteilungen tragen ihren Text fest in sich: in der neuen Sprache neu einplanen.
                ReminderScheduler.apply(ask: false)
            }
        }
        .modelContainer(for: Reading.self)
    }
}

/// Abzeichen auswerten (leise, ohne Druck).
@MainActor
enum Achievements {
    static func evaluate(readings: [ReadingValue], badges: BadgeStore, sharedReport: Bool = false) {
        badges.evaluate("first", when: !readings.isEmpty)
        let days = Set(Insights.within(readings, days: 7).map { Calendar.current.startOfDay(for: $0.date) })
        badges.evaluate("week", when: days.count >= 7)
        if sharedReport { badges.evaluate("report", when: true) }
    }
}
