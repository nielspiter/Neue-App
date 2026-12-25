import Foundation

/// Persönliche Appetit-Zeiten (Soll G-A21, Weg „wenig Appetit“): In der Einzelansicht einer Mahlzeit kann man freiwillig
/// sagen, ob sie leicht oder schwer ging. Nach einigen leichten Mahlzeiten um ähnliche Uhrzeiten schlägt GainPlate unter
/// Erinnerungen eine eigene Zeit für Mittag oder Abend vor; übernommen wird nur auf Tipp. Gespeichert wird nur auf dem
/// iPhone: Zeitpunkt der Mahlzeit und leicht/schwer, kein Gericht, keine Menge. Im Schutzfall gibt es weder Frage noch
/// Vorschlag (keine Aufforderungen, `CareStatus.protection`).
struct AppetiteEntry: Codable, Equatable {
    /// Zeitpunkt der Mahlzeit (dient zugleich als Schlüssel: eine Antwort je Mahlzeit).
    var mealDate: Date
    var easy: Bool
}

enum AppetiteTimes {
    static let storageKey = "gain.appetite.entries"
    static let maxEntries = 200
    /// So weit zurück zählen Antworten für einen Vorschlag.
    static let windowDays = 28
    /// So viele leichte Mahlzeiten im selben Zeitfenster braucht ein Vorschlag.
    static let minEasy = 3
    /// Ab dieser Abweichung von der eingestellten Zeit lohnt ein Vorschlag.
    static let minShiftMinutes = 30

    enum Slot: String, CaseIterable, Identifiable {
        case lunch, dinner
        var id: String { rawValue }
        /// Zeitfenster in Minuten nach Mitternacht: Mittag 10:00–15:59, Abend 16:00–22:59.
        var window: Range<Int> { self == .lunch ? 600..<960 : 960..<1380 }
        var key: String { self == .lunch ? ReminderTimes.lunchKey : ReminderTimes.dinnerKey }
    }

    struct Suggestion: Equatable, Identifiable {
        var slot: Slot
        var minutes: Int
        var count: Int
        var id: String { slot.rawValue }
    }

    /// Frage und Vorschlag nur auf dem Weg „wenig Appetit“ und nie im Schutzfall.
    static func applies(_ status: CareStatus) -> Bool { status.littleAppetite && !status.protection }

    static func load(_ defaults: UserDefaults = .standard) -> [AppetiteEntry] {
        guard let data = defaults.data(forKey: storageKey) else { return [] }
        return (try? JSONDecoder().decode([AppetiteEntry].self, from: data)) ?? []
    }

    static func answer(for mealDate: Date, _ defaults: UserDefaults = .standard) -> Bool? {
        load(defaults).last { abs($0.mealDate.timeIntervalSince(mealDate)) < 1 }?.easy
    }

    /// Antwort setzen, ändern oder (nil) zurücknehmen.
    static func set(_ easy: Bool?, for mealDate: Date, _ defaults: UserDefaults = .standard) {
        var all: [AppetiteEntry] = load(defaults).filter { abs($0.mealDate.timeIntervalSince(mealDate)) >= 1 }
        if let easy { all.append(AppetiteEntry(mealDate: mealDate, easy: easy)) }
        all.sort { $0.mealDate < $1.mealDate }
        if let data = try? JSONEncoder().encode(Array(all.suffix(maxEntries))) { defaults.set(data, forKey: storageKey) }
    }

    /// Vorschläge je Zeitfenster: Mitte (Median) der leichten Mahlzeiten der letzten vier Wochen, auf 15 Minuten
    /// gerundet; nur mit genug Antworten und nur, wenn sie spürbar von der eingestellten Zeit abweicht.
    static func suggestions(_ entries: [AppetiteEntry], current: [Slot: Int], now: Date = .now,
                            calendar: Calendar = .current) -> [Suggestion] {
        let since: Date = calendar.date(byAdding: .day, value: -windowDays, to: now) ?? now
        let easy: [Int] = entries.filter { $0.easy && $0.mealDate >= since && $0.mealDate <= now }
            .map { ReminderTimes.minutes(from: $0.mealDate, calendar: calendar) }
        return Slot.allCases.compactMap { slot in
            let times: [Int] = easy.filter { slot.window.contains($0) }.sorted()
            guard times.count >= minEasy else { return nil }
            let middle: Int = times.count % 2 == 1
                ? times[times.count / 2]
                : (times[times.count / 2 - 1] + times[times.count / 2]) / 2
            let rounded: Int = Int((Double(middle) / 15).rounded()) * 15
            guard let set = current[slot], abs(rounded - set) >= minShiftMinutes else { return nil }
            return Suggestion(slot: slot, minutes: rounded, count: times.count)
        }
    }

    static func suggestions(_ defaults: UserDefaults = .standard, now: Date = .now) -> [Suggestion] {
        suggestions(load(defaults), current: [.lunch: ReminderTimes.lunch(defaults), .dinner: ReminderTimes.dinner(defaults)],
                    now: now)
    }
}
