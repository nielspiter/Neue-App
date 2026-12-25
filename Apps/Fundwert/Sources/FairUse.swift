import Foundation
import PhotoCore

/// Faire Obergrenze im Abo (Bauhandbuch Schritt 4: auch ein Vielnutzer im Jahresabo macht kein Minus).
/// Gezählt werden nur gelungene KI-Auswertungen mit Abo oder Test: Einschätzen, Marke zeigen, Flohmarkt, Möbel,
/// Neu einschätzen und Fragen zum Stück. Ohne Abo gelten die 3 Gratis-Einschätzungen des Kerns.
/// Gezählt wird nur auf diesem iPhone; der Vermittler kennt keine Nutzer.
/// 10 am Tag, 100 im Monat: von Claude entschieden am 4.12.2026 (umkehrbar, Regel des Inhabers vom 4.12., Einspruch im Durchlauf).
enum FairUse {
    static let dailyCap = 10
    static let monthlyCap = 100

    private static let dayKey = "fundwert.fair.day"
    private static let dayCountKey = "fundwert.fair.dayCount"
    private static let monthKey = "fundwert.fair.month"
    private static let monthCountKey = "fundwert.fair.monthCount"

    enum Limit: Equatable { case none, day, month }

    private static func stamp(_ date: Date, _ components: Set<Calendar.Component>) -> String {
        let c = Calendar.current.dateComponents(components, from: date)
        return [c.year, c.month, c.day].compactMap { $0 }.map(String.init).joined(separator: "-")
    }

    static func used(now: Date = .now, defaults: UserDefaults = .standard) -> (day: Int, month: Int) {
        let day = defaults.string(forKey: dayKey) == stamp(now, [.year, .month, .day]) ? defaults.integer(forKey: dayCountKey) : 0
        let month = defaults.string(forKey: monthKey) == stamp(now, [.year, .month]) ? defaults.integer(forKey: monthCountKey) : 0
        return (day, month)
    }

    static func record(now: Date = .now, defaults: UserDefaults = .standard) {
        let current = used(now: now, defaults: defaults)
        defaults.set(stamp(now, [.year, .month, .day]), forKey: dayKey)
        defaults.set(current.day + 1, forKey: dayCountKey)
        defaults.set(stamp(now, [.year, .month]), forKey: monthKey)
        defaults.set(current.month + 1, forKey: monthCountKey)
    }

    static func limit(now: Date = .now, defaults: UserDefaults = .standard) -> Limit {
        let current = used(now: now, defaults: defaults)
        if current.month >= monthlyCap { return .month }
        if current.day >= dailyCap { return .day }
        return .none
    }

    /// Satz, wenn die Grenze erreicht ist; `nil`, wenn es weitergeht oder kein Abo läuft (dann zählt der Kern).
    @MainActor
    static func blockedMessage(_ core: CoreServices, now: Date = .now, defaults: UserDefaults = .standard) -> String? {
        guard core.purchases.hasAccess else { return nil }
        switch limit(now: now, defaults: defaults) {
        case .none: return nil
        case .day: return T("fair.reached.day", dailyCap)
        case .month: return T("fair.reached.month", monthlyCap)
        }
    }

    /// Nach einer gelungenen Auswertung: nur mit Abo oder Test zählen.
    @MainActor
    static func recordIfSubscribed(_ core: CoreServices) {
        if core.purchases.hasAccess { record() }
    }
}
