import Foundation
import PhotoCore

/// Lichtungs-Bilanz je Monat: wie viel gelöscht wurde, nach Bereich. Nur auf diesem iPhone gespeichert.
struct Ledger: Codable, Equatable {
    struct Month: Codable, Equatable {
        var freed: Int64 = 0
        var count: Int = 0
        var byArea: [String: Int64] = [:]
        var countByArea: [String: Int] = [:]
        /// true, wenn eine der Größen nur geschätzt war (fehlt in Daten früherer Fassungen).
        var estimated: Bool?
    }

    var months: [String: Month] = [:]

    var totalFreed: Int64 { months.values.reduce(0) { $0 + $1.freed } }
    var totalIsEstimate: Bool { months.values.contains { $0.estimated == true } }
    /// Erster Monat mit Löschung ("2026-09").
    var firstMonth: String? { months.filter { $0.value.freed > 0 }.keys.min() }

    /// Ein Monat mit Löschungen, für die Liste auf dem aufgeräumten Start.
    struct Past: Identifiable, Equatable {
        let date: Date
        let freed: Int64
        let isEstimate: Bool
        var id: Date { date }
    }

    /// Die letzten Monate mit Löschungen, ältester zuerst (höchstens `count`).
    func past(_ count: Int) -> [Past] {
        let keys = months.filter { $0.value.freed > 0 }.keys.sorted().suffix(count)
        return keys.compactMap { key -> Past? in
            guard let date = Self.date(ofMonth: key), let month = months[key] else { return nil }
            return Past(date: date, freed: month.freed, isEstimate: month.estimated == true)
        }
    }

    func month(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> Month {
        months[FreeAllowance.monthKey(date, calendar: calendar)] ?? Month()
    }

    mutating func record(bytes: Int64, count: Int, area: AreaKind?, now: Date, isEstimate: Bool = false, calendar: Calendar = TextLanguage.calendar) {
        let key = FreeAllowance.monthKey(now, calendar: calendar)
        var m = months[key] ?? Month()
        m.freed += max(0, bytes)
        m.count += max(0, count)
        let a = area?.rawValue ?? "pass"
        m.byArea[a, default: 0] += max(0, bytes)
        m.countByArea[a, default: 0] += max(0, count)
        if isEstimate { m.estimated = true }
        months[key] = m
    }

    /// "2026-09" → Datum am Monatsersten.
    static func date(ofMonth key: String, calendar: Calendar = TextLanguage.calendar) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 2 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: 1))
    }

    static let key = "lichtung.ledger"

    static func load(_ defaults: UserDefaults = .standard) -> Ledger {
        guard let data = defaults.data(forKey: key), let l = try? JSONDecoder().decode(Ledger.self, from: data) else { return Ledger() }
        return l
    }

    func save(_ defaults: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(self) { defaults.set(data, forKey: Self.key) }
    }
}
