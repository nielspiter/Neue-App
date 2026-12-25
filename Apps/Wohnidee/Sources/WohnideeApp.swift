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
        AppLanguage.applyToCore()
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: DemoProposal.data))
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
            .environment(\.theme, AppRecipe.config.theme)
            .environment(\.locale, AppLanguage.locale)
            .environment(\.onboardingHero, AnyView(BeispielZimmer()))
            .environment(\.paywallPage, { close in AnyView(EtapioPaywall(onClose: close)) })
            // Ab der drittgrößten Bedienungshilfe-Stufe wächst nichts mehr, sonst zerbrechen lange Wörter.
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .id(language)
            .onChange(of: language) { _, _ in
                // Abzeichen und Abo-Angaben tragen fertige Texte: in der neuen Sprache neu anlegen.
                badges = BadgeStore(badges: AppRecipe.badges)
                core.paywall = AppRecipe.paywall
            }
        }
        .modelContainer(for: [SavedRoom.self])
    }
}
