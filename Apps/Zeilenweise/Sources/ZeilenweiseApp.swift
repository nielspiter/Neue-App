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
        OpenAppReminders.start()
        _core = State(initialValue: Self.makeCore())
    }

    private static func makeCore() -> CoreServices {
        // Paket-Seiten, die im Abo gelesen wurden, abziehen, bevor der Kern seinen Vorrat liest.
        PackPages.own.settle()
        CoreWording.apply()
        return CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demoResult(isShot: ScreenshotSupport.isShot))
    }

    /// Das Beispiel steht nur in automatischen Bildschirmfotos für ein Ergebnis. Fehlt der App die Adresse der Auswertung, sagt sie das;
    /// nie zeigt sie ein Beispiel als Ergebnis des eigenen Fotos.
    static func demoResult(isShot: Bool) -> Data? {
        guard isShot else { return nil }
        return Bundle.main.url(forResource: "DemoReading", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
    }

    var body: some Scene {
        WindowGroup {
            ManuRoot(onLanguageChange: languageChanged)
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
