import SwiftUI
import SwiftData
import PhotoCore

@main
struct WiederwertApp: App {
    @State private var core: CoreServices
    @State private var badges: BadgeStore
    /// Sprachauswahl in der App (SOLL.md 14.12.2026 04:40): Wechsel zeichnet die App sofort neu, ohne Neustart.
    @AppStorage(AppLanguage.key) private var languageRaw = ""

    init() {
        // WW-0175: nur Debug-Bauten (UI-Rundgänge), `-qaReset YES`: Start wie nach einer frischen Installation.
        QAReset.runIfRequested()
        // WW-0177: Abzeichen erst nach dem Zurücksetzen laden (vorher las die Eigenschaft sie schon vor `init`).
        _badges = State(initialValue: BadgeStore(badges: AppRecipe.badges))
        AppLanguage.applyToSystem()
        // Nur für die Bildfolgen echter Aufgaben (`-seedDemo YES -taskShot …`); sonst ohne Wirkung.
        TaskShots.prepareStart()
        // Grundstil „Preisauszeichner“ (14.12.2026): Titel der Navigationsleiste in der eigenen Titelschrift, nur neue Oberfläche.
        if NewSurface.isOn { WWFont.applyNavigationTitles() }
        let demo = Bundle.main.url(forResource: "DemoItem", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            // Vor dem Zeichnen und nach jedem Wechsel: Auch Kamera, Zustimmung und Fragebogen sprechen die gewählte Sprache.
            let _ = AppRecipe.speak(languageRaw)
            Group {
                if NewSurface.isOn {
                    // Eigene Wurzel, damit überall die eigene Bezahlseite erscheint.
                    ShowcaseRoot(questions: AppRecipe.questions, finishTitle: T("q.finish"), onAnswers: { MonthGoal.apply($0) }) {
                        RootView().id(languageRaw)
                    }
                } else {
                    CoreRoot(
                        questions: AppRecipe.questions,
                        finishTitle: T("q.finish"),
                        onAnswers: { _ in },
                        // Bei diesem Einstieg gibt es keine Plan-Seite: nach der Begrüßung kommt sofort das erste Foto.
                        plan: { _, next in Color.clear.onAppear(perform: next) },
                        main: { RootView().id(languageRaw) }
                    )
                }
            }
            .environment(\.locale, AppLanguage.locale)
            .environment(\.calendar, .app)
            .onChange(of: languageRaw) {
                AppLanguage.applyToSystem()
                core.paywall = AppRecipe.paywall
            }
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.activeTheme)
        }
        .modelContainer(for: ClosetItem.self)
    }
}
