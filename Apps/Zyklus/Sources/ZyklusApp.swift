import SwiftUI
import SwiftData
import PhotoCore

@main
struct ZyklusApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @AppStorage(AppLanguageChoice.storageKey) private var language = AppLanguageChoice.system.rawValue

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
            .environment(\.locale, AppLanguageChoice.locale)
            // Sprache sofort umschalten: alle Ansichten neu zeichnen (SOLL-Nachtrag 04:40).
            .id(language)
        }
        .modelContainer(for: DayLog.self)
    }
}

/// Abzeichen auswerten (leise, ohne Druck).
@MainActor
enum Achievements {
    static func evaluate(periods: [PeriodSpan], hasEntries: Bool, badges: BadgeStore, sharedReport: Bool = false) {
        badges.evaluate("first", when: hasEntries)
        badges.evaluate("cycle", when: periods.count >= 2)
        if sharedReport { badges.evaluate("report", when: true) }
    }
}
