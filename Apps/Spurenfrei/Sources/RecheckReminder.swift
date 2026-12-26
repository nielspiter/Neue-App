import Foundation
import UserNotifications
import PhotoCore

/// Erinnerung ans erneute Prüfen als iPhone-Mitteilung. Wird nur auf dem Gerät geplant, kein Server.
/// Aus, bis man sie im Profil einschaltet. Jede Prüfung wird höchstens einmal gemeldet: Ist die Mitteilung zu einer
/// Prüfung schon gekommen, wird sie beim nächsten Öffnen nicht erneut auf morgen gelegt.
enum RecheckReminder {
    static let enabledKey = "spurenfrei.recheckReminder"
    /// Schon geplante oder gemeldete Prüfungen: Kennung der Prüfung -> Zeitpunkt der Mitteilung.
    static let announcedKey = "spurenfrei.recheck.announced"
    /// Eingeschaltet, aber iOS verbietet Mitteilungen: Der Wunsch bleibt gemerkt, bis sie wieder erlaubt sind.
    static let pausedKey = "spurenfrei.recheck.paused"
    static let idPrefix = "spurenfrei.recheck."
    /// iOS erlaubt höchstens 64 geplante Mitteilungen je App; wir bleiben weit darunter.
    static let maxPlanned = 20
    static let hour = 10

    static var isEnabled: Bool { UserDefaults.standard.bool(forKey: enabledKey) }

    struct Plan: Equatable, Sendable {
        let id: String
        let title: String
        let body: String
        let date: Date
        /// Kennungen der Prüfungen, die diese Mitteilung meldet.
        var keys: [String] = []
    }

    /// Kennung einer Prüfung für die Merkliste der Meldungen: Produkt und Datum der Prüfung. Eine neue Prüfung
    /// desselben Produkts hat eine neue Kennung und wird nach 90 Tagen wieder gemeldet.
    static func announceKey(for check: Check) -> String {
        check.productKey + "@" + String(Int(check.date.timeIntervalSince1970))
    }

    /// Welche Mitteilungen geplant werden: je Produkt die neueste Prüfung, fällig nach `recheckDays`,
    /// nur in der Zukunft, die nächsten zuerst. Schon fällige Produkte bekommen eine Mitteilung morgen.
    /// `announced`: schon geplante Mitteilungen. Liegt ihr Zeitpunkt in der Vergangenheit, ist die Mitteilung gekommen
    /// und wird nicht wiederholt; liegt er in der Zukunft, bleibt er (wird nicht bei jedem Öffnen verschoben).
    static func plans(for checks: [Check], now: Date = .now, calendar: Calendar = .current,
                      announced: [String: Date] = [:]) -> [Plan] {
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) ?? now
        var items: [(Check, Date, String)] = []
        for check in ShelfInsights.latestPerProduct(checks) {
            let key = announceKey(for: check)
            if let planned = announced[key] {
                if planned <= now { continue }
                items.append((check, planned, key))
                continue
            }
            let due = calendar.date(byAdding: .day, value: ShelfInsights.recheckDays, to: check.date) ?? check.date
            items.append((check, at(hour, on: max(due, tomorrow), calendar), key))
        }
        // Alles, was morgen kommt, in einer Sammel-Mitteilung statt vieler einzelner.
        let overdue = items.filter { calendar.isDate($0.1, inSameDayAs: tomorrow) }
        var out: [Plan] = []
        if overdue.count > 1 {
            out.append(Plan(id: idPrefix + "overdue", title: T("reminder.title"),
                            body: T("reminder.body.many", overdue.count), date: at(hour, on: tomorrow, calendar),
                            keys: overdue.map { $0.2 }))
        }
        let singles = overdue.count > 1 ? items.filter { !calendar.isDate($0.1, inSameDayAs: tomorrow) } : items
        for (check, date, key) in singles.sorted(by: { $0.1 < $1.1 }) {
            out.append(Plan(id: idPrefix + check.productKey, title: T("reminder.title"),
                            body: T("reminder.body.one", check.productName), date: date, keys: [key]))
        }
        return Array(out.prefix(maxPlanned))
    }

    /// Merkliste nach dem Planen: geplante Prüfungen mit ihrem Zeitpunkt; gemeldete bleiben, solange es die Prüfung gibt.
    static func updatedAnnounced(_ old: [String: Date], plans: [Plan], checks: [Check]) -> [String: Date] {
        let current = Set(ShelfInsights.latestPerProduct(checks).map(announceKey(for:)))
        var out = old.filter { current.contains($0.key) }
        for plan in plans {
            for key in plan.keys where out[key] == nil { out[key] = plan.date }
        }
        return out
    }

    private static func at(_ hour: Int, on date: Date, _ calendar: Calendar) -> Date {
        calendar.date(bySettingHour: hour, minute: 0, second: 0, of: date) ?? date
    }

    // MARK: Erlaubnis

    enum Permission: Equatable { case allowed, denied, notAsked }

    /// Fragt nach der Erlaubnis. Gibt zurück, ob Mitteilungen erlaubt sind.
    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    /// Aktueller Stand in den iPhone-Einstellungen.
    static func permission() async -> Permission {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral: return .allowed
        case .denied: return .denied
        default: return .notAsked
        }
    }

    /// Was der Schalter zeigt: nie "an", wenn iOS Mitteilungen verbietet (dann kommt keine).
    static func displayedState(enabled: Bool, permission: Permission) -> (on: Bool, denied: Bool) {
        switch permission {
        case .allowed: return (enabled, false)
        case .denied: return (false, true)
        case .notAsked: return (false, false)
        }
    }

    /// Schalter nach einer Prüfung der Erlaubnis (beim Öffnen und bei Rückkehr in die App). Verbietet iOS Mitteilungen,
    /// geht der Schalter aus und der Wunsch wird gemerkt (`paused`); erlaubt man sie später, ist er von selbst wieder an.
    /// Wer den Schalter selbst ausschaltet, löscht den Wunsch (`paused` = false).
    static func synced(enabled: Bool, paused: Bool, permission: Permission) -> (enabled: Bool, paused: Bool, denied: Bool) {
        let wanted = enabled || paused
        switch permission {
        case .allowed: return (wanted, false, false)
        case .denied: return (false, wanted, true)
        case .notAsked: return (false, wanted, false)
        }
    }

    // MARK: Planen

    /// Plant alle Mitteilungen neu (oder entfernt sie nur, wenn ausgeschaltet).
    @MainActor
    static func reschedule(checks: [Check]) {
        let defaults = UserDefaults.standard
        let stored = (defaults.dictionary(forKey: announcedKey) as? [String: Double] ?? [:])
            .mapValues { Date(timeIntervalSince1970: $0) }
        let planned = isEnabled ? plans(for: checks, announced: stored) : []
        if isEnabled {
            let updated = updatedAnnounced(stored, plans: planned, checks: checks)
            defaults.set(updated.mapValues { $0.timeIntervalSince1970 }, forKey: announcedKey)
        } else {
            // Ausgeschaltet: nichts gilt als gemeldet, beim Wiedereinschalten wird neu geplant.
            defaults.removeObject(forKey: announcedKey)
        }
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { pending in
            let old = pending.map(\.identifier).filter { $0.hasPrefix(idPrefix) }
            center.removePendingNotificationRequests(withIdentifiers: old)
            for plan in planned {
                let content = UNMutableNotificationContent()
                content.title = plan.title
                content.body = plan.body
                content.sound = .default
                let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: plan.date)
                let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
                center.add(UNNotificationRequest(identifier: plan.id, content: content, trigger: trigger))
            }
        }
    }

    static func removeAll() {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { pending in
            center.removePendingNotificationRequests(withIdentifiers: pending.map(\.identifier).filter { $0.hasPrefix(idPrefix) })
        }
    }
}
