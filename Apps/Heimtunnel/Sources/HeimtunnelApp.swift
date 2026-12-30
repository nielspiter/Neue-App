import SwiftUI

@main
struct HeimtunnelApp: App {
    @StateObject private var daten = AppDaten()
    @StateObject private var tunnel = TunnelController()
    @StateObject private var plus = PlusStore()
    @AppStorage(AppLanguageChoice.storageKey) private var sprache = AppLanguageChoice.system.rawValue

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(daten)
                .environmentObject(tunnel)
                .environmentObject(plus)
                .environment(\.locale, AppLanguageChoice.locale)
                .environment(\.calendar, .app)
                // Sprache sofort umschalten: alle Ansichten neu zeichnen (SOLL „Sprachen“).
                .id(sprache)
        }
    }
}
