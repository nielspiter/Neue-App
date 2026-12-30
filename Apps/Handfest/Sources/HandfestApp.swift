import SwiftUI
import PhotoCore

extension AppRecipe {
    /// Das Beispiel-Ergebnis gibt es nur für Bildschirmfotos und nur in der Entwicklerfassung. Zu einem eigenen Foto erscheint nie ein
    /// fremdes Ergebnis: Fehlt die Adresse des KI-Dienstes, sagt die App das, übernimmt nichts und zählt nichts.
    static func demoResult(defaults: UserDefaults = .standard) -> Data? {
        #if DEBUG
        guard defaults.bool(forKey: "seedDemo") || defaults.bool(forKey: "shotScan") else { return nil }
        return Bundle.main.url(forResource: "DemoRepair", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        #else
        return nil
        #endif
    }

    @MainActor
    static func makeCore(defaults: UserDefaults = .standard) -> CoreServices {
        CoreServices(config: config, paywall: paywall, demoResult: demoResult(defaults: defaults))
    }
}

@main
struct HandfestApp: App {
    @State private var core: CoreServices
    @State private var store = BillingStore()

    init() {
        ScreenshotSupport.seedAnswersIfRequested()
        AppRecipe.keepQuestionAfterUpdate()
        SharedFiles.removeAll()  // geteilte Dateien vom letzten Mal
        _core = State(initialValue: AppRecipe.makeCore())
        CoreTexts.apply()
        AppFont.applyToNavigationBar()
    }

    var body: some Scene {
        WindowGroup {
            MetrivaRoot()
            .environment(core)
            .environment(store)
            .environment(\.theme, AppRecipe.theme)
            .font(.app(.body))
            .environment(\.locale, LanguageSettings.shared.locale)
            .environment(\.calendar, .inApp)
        }
    }
}
