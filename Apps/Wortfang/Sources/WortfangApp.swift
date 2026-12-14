import SwiftUI
import PhotoCore

@main
struct WortfangApp: App {
    @State private var core: CoreServices
    @State private var store = WortSpeicher()
    /// Gewählte Sprache (Ich → Sprache der App); ein Wechsel zeichnet alles neu.
    @AppStorage(AppSprache.key) private var language = ""

    init() {
        // Beispiel-Ergebnis für den Demo-Modus (ohne Proxy-Adresse) und für Bildschirmfotos.
        let demo = Bundle.main.url(forResource: "DemoFang", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { AppRecipe.apply($0) },
                plan: { answers, next in
                    PlanView(answers: answers, onContinue: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(store)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppSprache.locale)
            .id(language)
            .task(id: language) {
                // Texte der Bezahlseite in der gewählten Sprache.
                core.paywall = AppRecipe.paywall
            }
        }
    }
}
