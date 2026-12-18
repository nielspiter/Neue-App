import SwiftUI
import PhotoCore

@main
struct MonatsrestApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: AppRecipe.demoReceipt)
    @State private var store = BudgetStore()
    @AppStorage(MRLanguage.key) private var language = ""
    @AppStorage(MRStil.key) private var stil = ""

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    AppRecipe.apply(answers, to: store)
                },
                plan: { answers, next in
                    FirstSetupView(answers: answers, onContinue: next)
                },
                main: { MRLockGate { RootView() } }
            )
            .environment(core)
            .environment(store)
            .environment(\.locale, MRLanguage.locale)
            // Sprache oder Stil gewechselt: alle Ansichten neu aufbauen (Texte, Farben, Schriften).
            .id(language + "|" + stil)
            .onChange(of: language) { _, _ in core.paywall = AppRecipe.paywall }
        }
    }
}
