import SwiftUI
import SwiftData
import PhotoCore

@main
struct ZeilenweiseApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    /// Wechselt die Sprache der App, wird die Oberfläche neu aufgebaut (sofort wirksam).
    @State private var languageStamp = AppLang.effective

    init() {
        _core = State(initialValue: Self.makeCore())
    }

    private static func makeCore() -> CoreServices {
        // Paket-Seiten, die im Abo gelesen wurden, abziehen, bevor der Kern seinen Vorrat liest.
        PackPages.own.settle()
        CoreWording.apply()
        let demo = Bundle.main.url(forResource: "DemoReading", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        return CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo)
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    if let target = answers["target"] { TargetLanguage.choose(target) }
                },
                // Einstieg direkt zur Kamera: keine Plan-Seite.
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView(onLanguageChange: languageChanged) }
            )
            .id(languageStamp)
            .environment(\.locale, AppLang.locale)
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: SavedDocument.self)
    }

    private func languageChanged() {
        // Neu aufbauen, damit auch Bezahlseite, Kamera und Einstellungen sofort die gewählte Sprache sprechen. Käufe,
        // Zähler und Zustimmung liegen im Schlüsselbund bzw. auf dem iPhone und bleiben erhalten.
        core = Self.makeCore()
        badges = BadgeStore(badges: AppRecipe.badges)
        languageStamp = AppLang.effective
    }
}
