import Foundation
import PhotoCore

/// GP-0190 (Messlatte A21/A17): Die Zustimmung zur KI-Auswertung lässt sich in der neuen Oberfläche zurücknehmen.
/// Vorher gab es den Weg nur in „App und Daten“ der alten Oberfläche (`CoreSettingsView`); unter Profil › Daten fehlte er.
/// Zeigt sich unter Profil › Daten (die Gruppe mit Export und Sicherung), nur Stufe 2, nur über `SurfaceStyle.isStage2`.
/// Nimmt die Zustimmung über `CoreServices.withdrawAIConsent()` zurück (Kern unverändert); vor dem nächsten Foto
/// fragt die App wieder. Gespeicherte Einträge bleiben.
enum Z2ConsentLink {
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Nur auf der Unterseite „Daten“ (erkennbar an Export), nicht auf anderen Unterseiten.
    static func shows(pages: [SettingsPage], on: Bool) -> Bool {
        on && pages.contains(.export)
    }

    /// Erklärsatz je Stand.
    static func line(hasConsent: Bool, service: String) -> String {
        hasConsent ? T("gp190.given", service) : T("gp190.none", service)
    }

    static let keys: [String] = ["gp190.title", "gp190.given", "gp190.none", "gp190.withdraw", "gp190.confirm.title",
                                 "gp190.confirm.message", "gp190.confirm.ok", "gp190.confirm.cancel"]
}
