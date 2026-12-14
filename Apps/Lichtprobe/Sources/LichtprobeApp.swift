import SwiftUI
import SwiftData
import PhotoCore

@main
struct LichtprobeApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    /// Gewählte Sprache (Profil → Sprache); ein Wechsel zeichnet alles neu.
    @AppStorage(AppSprache.key) private var language = ""

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                plan: { _, next in
                    // Einstieg `.straightToScan`: Diese Seite wird nicht gezeigt.
                    Color.clear.onAppear(perform: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppSprache.locale)
            .id(language)
        }
        .modelContainer(for: [Abzug.self])
    }
}
