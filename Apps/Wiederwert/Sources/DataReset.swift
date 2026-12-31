import Foundation
import UserNotifications

/// WW-0265 (Ehrlichkeit und Datenschutz, ab Werk): „Alle Daten löschen“ entfernt auch die Mitteilungen der App,
/// geplante und schon zugestellte. Sonst käme danach noch eine Mitteilung mit dem Titel eines gelöschten Teils.
/// Bewusst alle statt nur „stale-…“, damit künftige Mitteilungsarten nicht übersehen werden. Ausnahme: die von der
/// Bezahlseite versprochene Erinnerung an das Test-Ende (`core.trial`) gehört zum Abo, nicht zu den eigenen Daten.
enum DataReset {
    /// Geplante Mitteilungen, die das Löschen überstehen.
    static let kept: Set<String> = ["core.trial"]

    /// Welche geplanten Mitteilungen gelöscht werden: alle außer `kept`.
    static func removable(_ ids: [String]) -> [String] { ids.filter { !kept.contains($0) } }

    static func clearNotifications(_ clear: () -> Void = {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            center.removePendingNotificationRequests(withIdentifiers: DataReset.removable(requests.map(\.identifier)))
        }
        center.removeAllDeliveredNotifications()
    }) {
        clear()
    }

    // MARK: G3 (24.12.2026): gespeicherte Werte

    /// Alle eigenen Schlüssel beginnen so. Neue müssen es auch (Test `WWRound5Tests` über den ganzen Quelltext), dann löscht
    /// „Alle Daten löschen“ sie von selbst mit.
    static let prefix = "wiederwert."

    /// Bleibt: die Zähler der Obergrenze und der Testwoche. Sonst ließe sich die Grenze durch Löschen umgehen; die Rückfrage sagt es.
    /// Der Zähler der Gratis-Teile liegt im Schlüsselbund (Kern) und bleibt ebenso.
    static let keptPrefix = "wiederwert.cap."

    /// Eigene Schlüssel ohne den Anfang `wiederwert.`, die eine Einstellung des Nutzers sind. Auch die Gestaltung zum Testen geht zurück auf „Bisher“.
    static let alsoErased: Set<String> = ["appLanguage", LookVariant.storageKey]

    /// Stand des Einstiegs (Fragebogen oder Hauptbereich). Gehört dem Kern; „Alle Daten löschen“ setzt ihn dort zurück (`OnboardingStore.reset`).
    static let stageOfCore = "core.stage"

    /// Bei welcher Frage der Einstieg steht. Gehört ebenso dem Kern, hier nur gelesen.
    static let questionOfCore = "core.onboarding.index"

    /// Schalter der Test-Fassungen (Vorschau, neue Oberfläche): Angaben zur Fassung, nicht zum Nutzer. Sie bleiben, damit nach dem
    /// Löschen nicht plötzlich eine andere Oberfläche erscheint. Dazu gehört auch der Schalter in `NewSurface.swift`.
    static let testSwitches: Set<String> = ["newFlow", "areaNameChoice", "profileOrder", "earningsRingChoice", "photoChangeReanalyzeChoice",
                                            "priceRecommendationChoice"]

    static func isErased(_ key: String) -> Bool { alsoErased.contains(key) || (key.hasPrefix(prefix) && !key.hasPrefix(keptPrefix)) }

    static func clearStored(_ defaults: UserDefaults = .standard) {
        AppLanguage.forgetSystem(defaults)
        for key in defaults.dictionaryRepresentation().keys where isErased(key) { defaults.removeObject(forKey: key) }
    }
}
