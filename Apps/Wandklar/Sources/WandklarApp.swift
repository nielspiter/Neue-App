import SwiftUI
import SwiftData
import PhotoCore

@main
struct WandklarApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    /// Sprache aus Profil → Sprache; leer = wie das iPhone. Ein Wechsel zeichnet die App sofort neu.
    @AppStorage(AppLanguage.key) private var language = ""

    init() {
        let demo = Bundle.main.url(forResource: "DemoMold", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        ScreenshotSupport.seedAnswersIfRequested()
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                // Bei diesem Einstieg gibt es keine Plan-Seite: nach drei Seiten kommt sofort das erste Foto.
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLanguage.locale)
            .id(language)
        }
        .modelContainer(for: [Spot.self, SpotCheck.self, ClimateReading.self])
    }
}
