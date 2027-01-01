import SwiftUI
import PhotoCore

extension AppRecipe {
    /// Das Beispiel-Ergebnis gibt es nur für Bildschirmfotos und nur in der Entwicklerfassung. Zu einem eigenen Foto erscheint nie ein
    /// fremdes Ergebnis: Fehlt die Adresse des KI-Dienstes, sagt die App das, übernimmt nichts und zählt nichts.
    static func demoResult(defaults: UserDefaults = .standard) -> Data? {
        #if DEBUG
        guard defaults.bool(forKey: "seedDemo") || defaults.bool(forKey: "shotScan") else { return nil }
        let sample = Bundle.main.url(forResource: "DemoRepair", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        // `-shotScan YES -shotOpen photoNone`: ein Foto, auf dem keine Arbeit zu erkennen ist.
        return defaults.string(forKey: "shotOpen") == "photoNone" ? sample.flatMap(withoutWork) : sample
        #else
        return nil
        #endif
    }

    #if DEBUG
    /// Dieselbe Antwort, als hätte der Dienst nichts erkannt.
    private static func withoutWork(_ sample: Data) -> Data? {
        guard var json = try? JSONSerialization.jsonObject(with: sample) as? [String: Any] else { return nil }
        let nothing: [String: Any] = ["title": "", "category": "other", "summary": "", "likely_cause": ""]
        let noDanger: [String: Any] = ["hazard": "none", "pro_only": false, "immediate_actions": [String](), "warning": ""]
        let noCost: [String: Any] = ["low": 0, "typical": 0, "high": 0, "currency": "EUR"]
        json["is_home_issue"] = false
        json["issue"] = nothing
        json["safety"] = noDanger
        json["pro_cost"] = noCost
        json["cost_parts"] = [Any]()
        json["trade"] = ""
        return try? JSONSerialization.data(withJSONObject: json)
    }
    #endif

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
        OpenAppReminders.start()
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
