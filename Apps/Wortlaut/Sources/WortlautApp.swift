import SwiftUI
import SwiftData
import PhotoCore

@main
struct WortlautApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)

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
                main: { RootView() }
            )
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: [Conversation.self, Folder.self])
    }
}
