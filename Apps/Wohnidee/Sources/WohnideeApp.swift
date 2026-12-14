import SwiftUI
import SwiftData
import PhotoCore

@main
struct WohnideeApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    /// Gewählte Sprache; ein Wechsel zeichnet die ganze App neu (Inhaber 14.12.: sofort, ohne Neustart).
    @AppStorage(AppLanguage.storageKey) private var language = ""

    init() {
        let demo = Bundle.main.url(forResource: "DemoProposal", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                // Einstieg „sofort erstes Foto“: keine Plan-Seite.
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLanguage.locale)
            .id(language)
        }
        .modelContainer(for: [SavedRoom.self])
    }
}
