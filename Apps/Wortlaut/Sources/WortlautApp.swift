import SwiftUI
import SwiftData
import PhotoCore

@main
struct WortlautApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    /// Sprache der App (Ich › Sprache der App). Ein Wechsel zeichnet die Hauptansicht sofort neu.
    @AppStorage(AppLanguageChoice.storageKey) private var appLanguage = ""

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    UserDefaults.standard.set(answers["use"] ?? "other", forKey: "wortlaut.use")
                },
                plan: { _, next in
                    // Beim Einstieg `.straightToScan` zeigt der Kern keinen Plan; nur zur Sicherheit.
                    Color.clear.onAppear(perform: next)
                },
                main: { RootView().id(appLanguage) }
            )
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLanguageChoice.locale)
        }
        .modelContainer(for: [Conversation.self, Folder.self])
    }
}
