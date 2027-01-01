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
    static func plans(for checks: [Check], now: Date = .now, calendar: Calendar = TextLanguage.calendar,
                      announced: [String: Date] = [:]) -> [Plan] {
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) ?? now
        // Je Zeile der Produktliste (Produkt und Sorte, Lauf 5, K6); die Kennung der Zeile hält zwei Sorten auseinander.
        var items: [(Check, Date, String, String)] = []
        // Lauf 14 (AB1): Die Frist zählt ab `base` (ältere Zeile gleicher Marke und gleichen Namens: ab der neuesten
        // Prüfung dieser Ware). Kommt eine solche Prüfung nach dem Planen dazu, rückt eine geplante Mitteilung nach hinten.
        for row in ShelfInsights.recheckRows(checks) {
            let check = row.check, rowID = row.id
            let key = announceKey(for: check)
            let due = calendar.date(byAdding: .day, value: ShelfInsights.recheckDays, to: row.base) ?? row.base
            if let planned = announced[key] {
                if planned <= now { continue }
                items.append((check, max(planned, at(hour, on: due, calendar)), key, rowID))
                continue
            }
            items.append((check, at(hour, on: max(due, tomorrow), calendar), key, rowID))
        }
        // Alles, was am selben Tag kommt, in einer Sammel-Mitteilung statt vieler einzelner. Verglichen wird mit dem
        // geplanten Tag, nicht mit "morgen": Nach Mitternacht liegt eine schon geplante Sammel-Mitteilung auf "heute"
        // und darf nicht in Einzelmitteilungen zerfallen (Lauf 3, G6).
        let days = Dictionary(grouping: items) { calendar.startOfDay(for: $0.1) }
        var out: [Plan] = []
        var firstGroup = true
        for day in days.keys.sorted() {
            guard let group = days[day] else { continue }
            if group.count > 1 {
                let date = group.map { $0.1 }.min() ?? at(hour, on: day, calendar)
                // Die erste Sammel-Mitteilung behält ihre bisherige Kennung, weitere Tage bekommen das Datum dazu.
                let id = firstGroup ? idPrefix + "overdue" : idPrefix + "overdue." + String(Int(day.timeIntervalSince1970))
                firstGroup = false
                out.append(Plan(id: id, title: T("reminder.title"), body: T("reminder.body.many", group.count), date: date,
                                keys: group.map { $0.2 }.sorted()))
            } else {
                for (check, date, key, rowID) in group {
                    out.append(Plan(id: idPrefix + rowID, title: T("reminder.title"),
                                    body: T("reminder.body.one", check.productName), date: date, keys: [key]))
                }
            }
        }
        return Array(out.sorted { $0.date < $1.date }.prefix(maxPlanned))
    }

    /// Merkliste nach dem Planen: geplante Prüfungen mit ihrem Zeitpunkt; gemeldete bleiben, solange es die Prüfung gibt.
    static func updatedAnnounced(_ old: [String: Date], plans: [Plan], checks: [Check]) -> [String: Date] {
        let current = Set(ShelfInsights.latestPerProduct(checks).map(announceKey(for:)))
        var out = old.filter { current.contains($0.key) }
        for plan in plans {
            // Auch verschobene Zeitpunkte: Bliebe der alte stehen, gälte die Mitteilung nach diesem Tag als gekommen und
            // würde beim nächsten Öffnen gestrichen.
            for key in plan.keys { out[key] = plan.date }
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

    /// Gleicht Schalter und Erlaubnis ab: beim Start der App, bei jeder Rückkehr in die App und im Profil (Lauf 3, G7).
    /// Plant neu, wenn sich der Schalter dadurch ändert. Gibt zurück, ob iOS Mitteilungen verbietet.
    @MainActor
    @discardableResult
    static func syncPermission(checks: [Check]) async -> Bool {
        let state = await permission()
        let defaults = UserDefaults.standard
        let wasOn = defaults.bool(forKey: enabledKey)
        let next = synced(enabled: wasOn, paused: defaults.bool(forKey: pausedKey), permission: state)
        defaults.set(next.enabled, forKey: enabledKey)
        defaults.set(next.paused, forKey: pausedKey)
        if next.enabled != wasOn { reschedule(checks: checks) }
        return next.denied
    }

    // MARK: Planen

    /// Was nach dem Planen als gemeldet gilt (Lauf 3, G7). `nil` = Merkliste löschen (ausgeschaltet).
    /// Verbietet iOS Mitteilungen, kommt keine an: Dann wird nichts Neues vermerkt, und schon geplante, noch nicht
    /// fällige Einträge fallen heraus (ihre Mitteilungen werden entfernt). Gemeldete aus der Vergangenheit bleiben.
    static func announcedToStore(stored: [String: Date], updated: [String: Date], enabled: Bool, allowed: Bool,
                                 now: Date = .now) -> [String: Date]? {
        guard enabled else { return nil }
        guard allowed else { return stored.filter { $0.value <= now } }
        return updated
    }

    /// Plant alle Mitteilungen neu (oder entfernt sie nur, wenn ausgeschaltet oder von iOS verboten).
    @MainActor
    static func reschedule(checks: [Check]) {
        let stored = (UserDefaults.standard.dictionary(forKey: announcedKey) as? [String: Double] ?? [:])
            .mapValues { Date(timeIntervalSince1970: $0) }
        let enabled = isEnabled
        let planned = enabled ? plans(for: checks, announced: stored) : []
        let updated = enabled ? updatedAnnounced(stored, plans: planned, checks: checks) : [:]
        Task { @MainActor in
            var allowed = false
            if enabled { allowed = await permission() == .allowed }
            let defaults = UserDefaults.standard
            if let store = announcedToStore(stored: stored, updated: updated, enabled: enabled, allowed: allowed) {
                defaults.set(store.mapValues { $0.timeIntervalSince1970 }, forKey: announcedKey)
            } else {
                // Ausgeschaltet: nichts gilt als gemeldet, beim Wiedereinschalten wird neu geplant.
                defaults.removeObject(forKey: announcedKey)
            }
            schedule(allowed ? planned : [])
        }
    }

    /// Ersetzt die geplanten Mitteilungen dieser App durch `planned`.
    private static func schedule(_ planned: [Plan]) {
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
