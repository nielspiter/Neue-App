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
}
