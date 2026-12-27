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
                // Sprache sofort umschalten: alle Ansichten neu zeichnen (SOLL „Sprachen“).
                .id(sprache)
                .onAppear { PruefFenster.schmal() }
        }
    }
}

/// Nur im Prüfzweig.
@MainActor
enum PruefFenster {
    static func schmal() {
        let breite = UserDefaults.standard.double(forKey: "demoBreite")
        guard breite > 0 else { return }
        Task { @MainActor in
            for _ in 0..<40 {
                for szene in UIApplication.shared.connectedScenes {
                    for fenster in (szene as? UIWindowScene)?.windows ?? [] {
                        let soll = CGRect(x: 0, y: 0, width: breite, height: 568)
                        if fenster.frame != soll { fenster.frame = soll }
                    }
                }
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
        }
    }
}
