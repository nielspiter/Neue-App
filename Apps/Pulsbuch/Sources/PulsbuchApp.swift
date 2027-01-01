import SwiftUI
import SwiftData
import PhotoCore

@main
struct PulsbuchApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @State private var people = People()
    @State private var notes = VeryHighNotes()
    @State private var undo = UndoCenter()
    @AppStorage(LanguageChoice.storageKey) private var language = ""

    init() {
        OpenAppReminders.start()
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
                onAnswers: { AppRecipe.apply($0) },
                plan: { _, next in StartView(onContinue: next) },
                main: {
                    // Ab hier wieder die Farben von iOS: Jeder eigene Bildschirm setzt seine selbst.
                    RootView().foregroundStyle(Color.primary, Color.secondary)
                }
            )
            // Fragebogen des Kerns: Titel und Nebentext in denselben Farben wie auf den eigenen Seiten.
            .foregroundStyle(Praxis.ink, Praxis.mute)
            .environment(core)
            .environment(badges)
            .environment(people)
            .environment(notes)
            .environment(undo)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, LanguageChoice.locale)
            // Auch die Datumsräder zeigen den gregorianischen Kalender, wie jedes Datum der App.
            .environment(\.calendar, LanguageChoice.calendar(device: .autoupdatingCurrent))
            .environment(\.onboardingHero, AnyView(WelcomeHero()))
            .id(language)
            .onChange(of: language) { _, _ in
                AppRecipe.applyLanguage()
                core.paywall = AppRecipe.paywall
                undo.clear()
                badges = BadgeStore(badges: AppRecipe.badges)
                // Die Mitteilungen tragen ihren Text fest in sich: in der neuen Sprache neu einplanen.
                ReminderScheduler.apply(ask: false)
            }
        }
        .modelContainer(for: Reading.self)
    }
}

/// Abzeichen auswerten (leise, ohne Druck). An einem Tag mit sehr hohem Wert wird nichts gefeiert.
@MainActor
enum Achievements {
    static func evaluate(readings: [ReadingValue], badges: BadgeStore, sharedReport: Bool = false, now: Date = AppClock.now) {
        guard !VeryHighNotes.isQuietDay(readings, now: now) else { return }
        badges.evaluate("first", when: !readings.isEmpty)
        if sharedReport { badges.evaluate("report", when: true) }
    }
}
