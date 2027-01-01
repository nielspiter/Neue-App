import Foundation
import UserNotifications

/// Wo man beim Kochen gerade ist: Schritt und laufender Timer. Vorher gingen beide verloren, sobald man die Rezeptseite
/// verließ oder die App beendet wurde; der Timer klingelte dann weiter und ließ sich nicht mehr beenden.
/// Nur auf dem iPhone, höchstens ein Rezept, verfällt nach zwölf Stunden. Getestet.
struct CookingSession: Codable, Equatable {
    static let key = "restlos.cooking"
    static let maxAge: TimeInterval = 12 * 60 * 60

    /// Titel und Zeitpunkt des Merkens nennen das Rezept eindeutig (wie in der Sicherung).
    var title: String
    var savedAt: Date
    var step: Int
    var timerEnd: Date?
    var touchedAt: Date

    static func save(_ session: CookingSession, defaults: UserDefaults = .standard) {
        guard let data = try? JSONEncoder().encode(session) else { return }
        defaults.set(data, forKey: key)
    }

    static func load(title: String, savedAt: Date, now: Date = .now, defaults: UserDefaults = .standard) -> CookingSession? {
        guard let data = defaults.data(forKey: key),
              let session = try? JSONDecoder().decode(CookingSession.self, from: data) else { return nil }
        guard session.title == title, abs(session.savedAt.timeIntervalSince(savedAt)) < 1 else { return nil }
        guard now.timeIntervalSince(session.touchedAt) < maxAge else { return nil }
        return session
    }

    /// Nur das eigene Rezept vergessen, nicht das, was inzwischen auf einer anderen Seite kocht.
    static func clear(title: String, savedAt: Date, defaults: UserDefaults = .standard) {
        guard load(title: title, savedAt: savedAt, defaults: defaults) != nil else { return }
        defaults.removeObject(forKey: key)
    }

    /// Schritt innerhalb des Rezepts (nie über das Ende hinaus).
    static func validStep(_ step: Int, count: Int) -> Int {
        min(max(step, 0), max(count - 1, 0))
    }
}

/// Kochtimer: Kennung der Mitteilung und wann die App selbst klingelt. iOS zeigt Mitteilungen einer offenen App nur, wenn
/// die App es verlangt; genau beim Kochen ist sie offen (der Bildschirm bleibt an), der Timer lief also stumm ab.
enum CookingTimer {
    static let id = "restlos.timer"

    /// Mit Erlaubnis klingelt die Mitteilung (`TimerForeground`), ohne Erlaubnis die Rezeptseite. Nur kurz nach dem Ende:
    /// Wer eine Stunde später zurückkommt, sieht „Zeit ist um“, hört aber nichts mehr.
    static func ringsInApp(end: Date, now: Date, notificationsAllowed: Bool) -> Bool {
        let late: TimeInterval = now.timeIntervalSince(end)
        return !notificationsAllowed && late >= -1 && late < 5
    }

    static func presentation(for identifier: String) -> UNNotificationPresentationOptions {
        let ownPrefixes: [String] = [UseByPlan.group, "core.trial"]
        let isOwn: Bool = identifier == id || ownPrefixes.contains { identifier.hasPrefix($0) }
        return isOwn ? [.banner, .list, .sound] : []
    }
}

/// Zeigt Kochtimer, Haltbarkeits- und Testende-Erinnerung auch bei offener App. Sonst verschluckt iOS sie, und sie gelten
/// trotzdem als zugestellt.
final class TimerForeground: NSObject, UNUserNotificationCenterDelegate {
    static let shared = TimerForeground()

    /// iOS hält den Delegaten nur schwach, darum `shared`.
    static func install() {
        UNUserNotificationCenter.current().delegate = shared
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler(CookingTimer.presentation(for: notification.request.identifier))
    }
}
