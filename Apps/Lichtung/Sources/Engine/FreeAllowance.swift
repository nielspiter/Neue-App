import Foundation
import PhotoCore

/// Gratis-Grenze fürs Löschen: bis `limit` Bilder je Kalendermonat ohne Abo.
/// Durchsicht, Megabyte und Begründungen sind immer gratis. Gezählt wird nur auf diesem iPhone.
struct FreeAllowance: Equatable, Codable {
    static let limit = 150
    /// Monat als "2026-12".
    var month: String
    var used: Int

    static func monthKey(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        let c = calendar.dateComponents([.year, .month], from: date)
        return String(format: "%04d-%02d", c.year ?? 0, c.month ?? 0)
    }

    /// Stand für den Monat von `now`; ein neuer Monat beginnt wieder bei 0.
    func current(now: Date, calendar: Calendar = TextLanguage.calendar) -> FreeAllowance {
        let key = Self.monthKey(now, calendar: calendar)
        return key == month ? self : FreeAllowance(month: key, used: 0)
    }

    func remaining(now: Date, calendar: Calendar = TextLanguage.calendar) -> Int {
        max(0, Self.limit - current(now: now, calendar: calendar).used)
    }

    /// Darf man `count` Bilder löschen? Mit Abo immer.
    func allows(_ count: Int, premium: Bool, now: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
        premium || count <= remaining(now: now, calendar: calendar)
    }

    /// Nach dem Löschen hochzählen (mit Abo wird nicht gezählt).
    func recording(_ count: Int, premium: Bool, now: Date, calendar: Calendar = TextLanguage.calendar) -> FreeAllowance {
        var next = current(now: now, calendar: calendar)
        if !premium { next.used = min(Self.limit, next.used + max(0, count)) }
        return next
    }

    /// Erster Tag des nächsten Monats (ab dann wieder gratis).
    static func nextReset(after now: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        let start = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) ?? now
        return calendar.date(byAdding: .month, value: 1, to: start) ?? now
    }

    // MARK: Speicher (UserDefaults)

    private static let key = "lichtung.freeAllowance"

    static func load(_ defaults: UserDefaults = .standard, now: Date = .now) -> FreeAllowance {
        if let data = defaults.data(forKey: key), let saved = try? JSONDecoder().decode(FreeAllowance.self, from: data) {
            return saved.current(now: now)
        }
        return FreeAllowance(month: monthKey(now), used: 0)
    }

    func save(_ defaults: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(self) { defaults.set(data, forKey: Self.key) }
    }
}

/// Das Angebot kommt einmal von selbst: nach der ersten Durchsicht, die etwas zum Löschen gefunden hat. Die Seite lässt sich schließen,
/// am Gratis-Umfang ändert sich nichts.
enum FirstOffer {
    static let key = "lichtung.firstOffer"

    static func isDue(hasAccess: Bool, proposed: Int, isScanning: Bool, isBusy: Bool, defaults: UserDefaults = .standard) -> Bool {
        !defaults.bool(forKey: key) && !hasAccess && proposed > 0 && !isScanning && !isBusy
    }

    static func markShown(_ defaults: UserDefaults = .standard) { defaults.set(true, forKey: key) }
}
