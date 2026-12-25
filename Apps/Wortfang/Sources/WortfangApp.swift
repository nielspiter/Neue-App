import SwiftUI
import PhotoCore

@main
struct WortfangApp: App {
    @State private var core: CoreServices
    @State private var store = WortSpeicher()
    /// Offener Reiter; liegt hier, damit er einen Wechsel der App-Sprache übersteht.
    @State private var tab = "today"
    /// Gewählte Sprache (Ich → Sprache der App); ein Wechsel zeichnet alles neu.
    @AppStorage(AppSprache.key) private var language = ""

    /// Einstieg gesehen; `core.stage` ist der Stand im Kern (0 = noch vor der ersten Frage).
    @AppStorage(EinstiegView.storageKey) private var einstiegGesehen = false
    @AppStorage("core.stage") private var stage = 0

    init() {
        // Bildschirmfotos: `-shotStage 0` zeigt den Einstieg, mit `-shotIntro YES` gleich die Fragen danach.
        if UserDefaults.standard.string(forKey: "shotStage") == "0" {
            UserDefaults.standard.set(UserDefaults.standard.bool(forKey: "shotIntro"), forKey: EinstiegView.storageKey)
        }
        AppSprache.anwenden()
        // Beispiel-Ergebnis für den Demo-Modus (ohne Proxy-Adresse) und für Bildschirmfotos.
        let demo = DemoDaten.ergebnisURL.flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if EinstiegView.faellig(stage: stage, gesehen: einstiegGesehen) {
                    EinstiegView { withAnimation(.easeInOut(duration: 0.25)) { einstiegGesehen = true } }
                } else {
                    CoreRoot(
                        questions: AppRecipe.questions,
                        finishTitle: T("q.finish"),
                        onAnswers: { AppRecipe.apply($0) },
                        plan: { answers, next in
                            PlanView(answers: answers, onContinue: next)
                        },
                        main: { RootView(tab: $tab) }
                    )
                }
            }
            .environment(core)
            .environment(store)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppSprache.locale)
            .environment(\.paywallPage, { close in AnyView(PictolexPaywall(onClose: close)) })
            .id(language)
            .task(id: language) {
                // Texte der Bezahlseite in der gewählten Sprache.
                core.paywall = AppRecipe.paywall
            }
        }
    }
}
