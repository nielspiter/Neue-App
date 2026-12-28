import SwiftUI

/// Ein Bestand für die App und ihre Kurzbefehle: Siri startet die App auch ohne Fenster, und beide müssen dasselbe sehen und sichern.
@MainActor
enum AppBestand {
    static let daten = AppDaten()
    static let tunnel = TunnelController()
    static let plus = PlusStore()
}

@main
struct HeimtunnelApp: App {
    @StateObject private var daten = AppBestand.daten
    @StateObject private var tunnel = AppBestand.tunnel
    @StateObject private var plus = AppBestand.plus
    @AppStorage(AppLanguageChoice.storageKey) private var sprache = AppLanguageChoice.system.rawValue

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(daten)
                .environmentObject(tunnel)
                .environmentObject(plus)
                .environment(\.locale, AppLanguageChoice.locale)
                // Sprache sofort umschalten: alle Ansichten neu zeichnen (SOLL „Sprachen“).
                .id(sprache)
        }
    }
}
