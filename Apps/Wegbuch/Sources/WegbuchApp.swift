import SwiftUI
import PhotoCore

@main
struct WegbuchApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    @State private var store: LogbookStore
    /// Automatische Fahrterkennung. Wird beim Start der App angelegt, auch wenn iOS sie im Hintergrund weckt
    /// (wesentlicher Ortswechsel), damit die Standort-Meldungen ankommen.
    @State private var tracker: AutoTracker
    /// Antworten auf die Mitteilung „Fahrt erkannt“ (Knöpfe Geschäftlich / Privat, Tippen öffnet das Einordnen).
    /// Beim Start angelegt, weil iOS die App für einen Knopf im Hintergrund startet.
    @State private var notifier: TripNotifier
    @AppStorage(WegLanguage.key) private var language = ""

    init() {
        let store = LogbookStore()
        _store = State(initialValue: store)
        // Kurzbefehle lesen dasselbe Buch (nur die Zahl offener Fahrten), statt ein zweites anzulegen.
        ShortcutRouter.shared.store = store
        _tracker = State(initialValue: AutoTracker(store: store))
        _notifier = State(initialValue: TripNotifier(store: store))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    store.saveWorkHours(AppRecipe.workHours(answers))
                },
                plan: { _, next in
                    FirstSetupView(onContinue: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(store)
            .environment(tracker)
            .environment(notifier)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, WegLanguage.locale)
            .id(language)
            .onChange(of: language) { _, _ in core.paywall = AppRecipe.paywall }
        }
    }
}
