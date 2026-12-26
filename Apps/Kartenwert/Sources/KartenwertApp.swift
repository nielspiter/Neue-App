import SwiftUI
import SwiftData
import UIKit
import PhotoCore

@main
struct KartenwertApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    /// Offener Reiter. Liegt hier, damit ein Sprachwechsel im Profil nicht zurück zum Start springt.
    @State private var tab = "start"
    @AppStorage(AppLang.key) private var languageRaw = ""
    @AppStorage(WelcomePage.seenKey) private var hasSeenWelcome = false
    /// Fortschritt des Kerns (`CoreRoot`): 0 = noch bei den Fragen.
    @AppStorage("core.stage") private var coreStage = 0

    init() {
        // Vor dem ersten Zeichnen: Texte des Kerns in der hier gewählten Sprache.
        CoreText.apply(language: AppLang.choice())
        // Die App zeichnet ihre Menüleiste selbst (`KWShell`). Die leere von iOS blitzte sonst auf, bis ein Reiter sie ausgeblendet hat.
        UITabBar.appearance().isHidden = true
        // Vorführmodus ohne Vermittler: passendes Beispiel für Karte oder Münze.
        let demoName = UserDefaults.standard.string(forKey: ItemKind.storageKey) == ItemKind.coin.rawValue ? "DemoCoin" : "DemoCard"
        let demo = Bundle.main.url(forResource: demoName, withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if coreStage == 0, !hasSeenWelcome {
                    WelcomePage { withAnimation(.easeInOut) { hasSeenWelcome = true } }.transition(.opacity)
                } else {
                    CoreRoot(
                        questions: AppRecipe.questions,
                        finishTitle: T("q.finish"),
                        onAnswers: { _ in },
                        // Bei diesem Einstieg gibt es keine Plan-Seite: Nach der Begrüßung kommt sofort das erste Foto.
                        plan: { _, next in Color.clear.onAppear(perform: next) },
                        // Systemknöpfe neutral statt Akzent. Muss innen sitzen, weil `CoreRoot` selbst den Akzent setzt.
                        main: { RootView(tab: $tab).id(languageRaw).tint(KWStyle.fg) }
                    )
                }
            }
            .environment(\.locale, AppLang.locale)
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.paywallPage, PaywallPage { close in CardPaywall(onClose: close) })
            .dynamicTypeSize(...KWStyle.largestText)
            .onChange(of: languageRaw) { _, _ in
                CoreText.apply(language: AppLang.choice(), overrides: AppRecipe.coreTexts)
                core.paywall = AppRecipe.paywall
                badges = BadgeStore(badges: AppRecipe.badges)
            }
        }
        .modelContainer(for: [CollectedCard.self, CollectedCoin.self])
    }
}
