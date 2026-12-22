import SwiftUI
import SwiftData
import PhotoCore

@main
struct DepotlupeApp: App {
    @State private var core = Kasse.dienste(CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall))
    /// Gewählte Sprache (Profil → Sprache); ein Wechsel zeichnet alles neu.
    @AppStorage(AppSprache.key) private var language = ""

    init() {
        Stil.richteLeisteEin()
    }

    var body: some Scene {
        WindowGroup {
            AppWurzel(fragen: AppRecipe.fragen, onAntworten: { AppRecipe.apply($0) }) {
                CoreRoot(
                    questions: AppRecipe.fragen,
                    finishTitle: T("q.finish"),
                    onAnswers: { AppRecipe.apply($0) },
                    plan: { answers, next in
                        StartplanView(answers: answers, onContinue: next)
                    },
                    main: { RootView() }
                )
            }
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppSprache.locale)
            .id(language)
            .onChange(of: language) { _, _ in core.paywall = AppRecipe.paywall }
        }
        .modelContainer(for: [Position.self, Buchung.self])
    }
}
