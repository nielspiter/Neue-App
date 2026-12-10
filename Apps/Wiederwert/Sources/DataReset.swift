import UserNotifications

/// WW-0265 (Ehrlichkeit und Datenschutz, ab Werk): „Alle Daten löschen“ entfernt auch alle Mitteilungen der App,
/// geplante und schon zugestellte. Sonst käme danach noch eine Mitteilung mit dem Titel eines gelöschten Teils.
/// Bewusst alle statt nur „stale-…“, damit künftige Mitteilungsarten nicht übersehen werden.
enum DataReset {
    static func clearNotifications(_ clear: () -> Void = {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }) {
        clear()
    }
}
