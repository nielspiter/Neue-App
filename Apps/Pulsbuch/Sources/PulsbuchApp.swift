import SwiftUI
import SwiftData
import PhotoCore

@main
struct PulsbuchApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @AppStorage(LanguageChoice.storageKey) private var language = ""

    init() {
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { AppRecipe.apply($0) },
                plan: { _, next in PlanView(onContinue: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, LanguageChoice.locale)
            .id(language)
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
