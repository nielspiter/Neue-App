import SwiftUI
import SwiftData
import PhotoCore

@main
struct DepotlupeApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    /// Gewählte Sprache (Profil → Sprache); ein Wechsel zeichnet alles neu.
    @AppStorage(AppSprache.key) private var language = ""

    init() {
        Stil.richteLeisteEin()
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { AppRecipe.apply($0) },
                plan: { answers, next in
                    StartplanView(answers: answers, onContinue: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppSprache.locale)
            .id(language)
        }
        .modelContainer(for: [Position.self, Buchung.self])
    }
}
