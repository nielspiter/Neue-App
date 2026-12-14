import SwiftUI
import PhotoCore

@main
struct WegbuchApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    @State private var store: LogbookStore
    /// Automatische Fahrterkennung. Wird beim Start der App angelegt, auch wenn iOS sie im Hintergrund weckt
    /// (wesentlicher Ortswechsel), damit die Standort-Meldungen ankommen.
    @State private var tracker: AutoTracker
    @AppStorage(WegLanguage.key) private var language = ""

    init() {
        let store = LogbookStore()
        _store = State(initialValue: store)
        _tracker = State(initialValue: AutoTracker(store: store))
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
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, WegLanguage.locale)
            .id(language)
            .onChange(of: language) { _, _ in core.paywall = AppRecipe.paywall }
        }
    }
}
