import SwiftUI
import SwiftData
import PhotoCore

@main
struct KartenwertApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    /// Sprachauswahl in der App (SOLL.md 14.12.2026 04:40): Wechsel zeichnet die App sofort neu, ohne Neustart.
    @AppStorage(AppLang.key) private var languageRaw = ""

    init() {
        // Vorführmodus (ohne Vermittler): Münz-Ergebnis, wenn beim Start „Münze“ gewählt ist (auch für Bildschirmfotos `-kartenwert.kind coin`).
        let demoName = UserDefaults.standard.string(forKey: ItemKind.storageKey) == ItemKind.coin.rawValue ? "DemoCoin" : "DemoCard"
        let demo = Bundle.main.url(forResource: demoName, withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                // Bei diesem Einstieg gibt es keine Plan-Seite: nach der Begrüßung kommt sofort das erste Foto.
                plan: { _, next in Color.clear.onAppear(perform: next) },
                // Systemknöpfe („Schließen“, Teilen, Leisten-Symbole) neutral fast schwarz statt Akzent: der Akzent hat nur
                // feste, ausdrücklich gesetzte Aufgaben (Blindtest Claude Runde 5 Nr. 2). Muss innen sitzen, weil `CoreRoot`
                // selbst `.tint(theme.accent)` setzt.
                main: { RootView().id(languageRaw).tint(KWStyle.fg) }
            )
            .environment(\.locale, AppLang.locale)
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: [CollectedCard.self, CollectedCoin.self])
    }
}
