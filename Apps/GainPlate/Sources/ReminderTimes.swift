import Foundation

/// Eigene Uhrzeiten und Pause für die Erinnerungen (Soll G-A20: Uhrzeit frei wählbar, pausierbar). Ab Werk wie bisher:
/// Mittag 13:00, Abend 19:30, Wiegen montags um 8 Uhr. Alles liegt nur auf dem iPhone unter „gain.“ und kommt damit
/// mit der Sicherung mit. Eine Pause plant bis zu ihrem Ende nichts ein; beim nächsten Öffnen danach gilt wieder alles.
enum ReminderTimes {
    static let lunchKey = "gain.reminders.lunchMinutes"
    static let dinnerKey = "gain.reminders.dinnerMinutes"
    static let weighDayKey = "gain.reminders.weighDay"
    static let weighHourKey = "gain.reminders.weighHour"
    static let pausedUntilKey = "gain.reminders.pausedUntil"

    /// Minuten nach Mitternacht.
    static let defaultLunch = 13 * 60
    static let defaultDinner = 19 * 60 + 30
    /// Kalender-Wochentag, 1 = Sonntag, 2 = Montag.
    static let defaultWeighDay = 2
    static let defaultWeighHour = 8

    static let allKeys: [String] = [lunchKey, dinnerKey, weighDayKey, weighHourKey, pausedUntilKey]

    static func lunch(_ defaults: UserDefaults = .standard) -> Int { minutes(lunchKey, defaultLunch, defaults) }
    static func dinner(_ defaults: UserDefaults = .standard) -> Int { minutes(dinnerKey, defaultDinner, defaults) }

    static func weighDay(_ defaults: UserDefaults = .standard) -> Int {
        guard defaults.object(forKey: weighDayKey) != nil else { return defaultWeighDay }
        let day = defaults.integer(forKey: weighDayKey)
        return (1...7).contains(day) ? day : defaultWeighDay
    }

    static func weighHour(_ defaults: UserDefaults = .standard) -> Int {
        guard defaults.object(forKey: weighHourKey) != nil else { return defaultWeighHour }
        let hour = defaults.integer(forKey: weighHourKey)
        return (0...23).contains(hour) ? hour : defaultWeighHour
    }

    /// D97: nächste Essens-Erinnerung (Mittag oder Abend, Minuten seit Mitternacht) nach `now`; sonst morgen Mittag.
    static func nextMeal(lunch: Int, dinner: Int, now: Date = .now, calendar: Calendar = .current) -> Date {
        let start: Date = calendar.startOfDay(for: now)
        let today: [Date] = [lunch, dinner].sorted().compactMap { calendar.date(byAdding: .minute, value: $0, to: start) }
        if let next = today.first(where: { $0 > now }) { return next }
        let tomorrow: Date = calendar.date(byAdding: .day, value: 1, to: start) ?? start
        return calendar.date(byAdding: .minute, value: min(lunch, dinner), to: tomorrow) ?? tomorrow
    }

    /// D51 (Leitbild Nr. 75): Tage bis zum nächsten Wiegetag (0 = heute).
    static func daysUntilWeighDay(from date: Date, weekday: Int, calendar: Calendar = .current) -> Int {
        let today: Int = calendar.component(.weekday, from: date)
        return (weekday - today + 7) % 7
    }

    private static func minutes(_ key: String, _ fallback: Int, _ defaults: UserDefaults) -> Int {
        guard defaults.object(forKey: key) != nil else { return fallback }
        let value = defaults.integer(forKey: key)
        return (0..<(24 * 60)).contains(value) ? value : fallback
    }

    static func setMinutes(_ minutes: Int, key: String, _ defaults: UserDefaults = .standard) {
        defaults.set(((minutes % 1440) + 1440) % 1440, forKey: key)
    }

    /// Stunde und Minute aus den gespeicherten Minuten.
    static func parts(_ minutes: Int) -> (hour: Int, minute: Int) { (minutes / 60, minutes % 60) }

    /// Für den Zeit-Wähler: heutiges Datum mit dieser Uhrzeit, und zurück.
    static func date(fromMinutes minutes: Int, calendar: Calendar = .current, now: Date = .now) -> Date {
        let (hour, minute) = parts(minutes)
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: now) ?? now
    }

    static func minutes(from date: Date, calendar: Calendar = .current) -> Int {
        let c = calendar.dateComponents([.hour, .minute], from: date)
        return (c.hour ?? 0) * 60 + (c.minute ?? 0)
    }

    // MARK: Pause

    enum PauseLength: String, CaseIterable, Identifiable {
        case untilTomorrow, week
        var id: String { rawValue }
    }

    static func pausedUntil(_ defaults: UserDefaults = .standard) -> Date? {
        guard defaults.object(forKey: pausedUntilKey) != nil else { return nil }
        return Date(timeIntervalSince1970: defaults.double(forKey: pausedUntilKey))
    }

    static func isPaused(now: Date = .now, _ defaults: UserDefaults = .standard) -> Bool {
        guard let until = pausedUntil(defaults) else { return false }
        return until > now
    }

    /// Ende der Pause: „Bis morgen“ endet morgen früh um 5 Uhr, „Eine Woche“ in sieben Tagen um 5 Uhr.
    static func pauseEnd(_ length: PauseLength, now: Date = .now, calendar: Calendar = .current) -> Date {
        let days = length == .untilTomorrow ? 1 : 7
        let start = calendar.startOfDay(for: now)
        let day = calendar.date(byAdding: .day, value: days, to: start) ?? now
        return calendar.date(byAdding: .hour, value: 5, to: day) ?? day
    }

    static func pause(_ length: PauseLength, now: Date = .now, _ defaults: UserDefaults = .standard) {
        defaults.set(pauseEnd(length, now: now).timeIntervalSince1970, forKey: pausedUntilKey)
    }

    static func resume(_ defaults: UserDefaults = .standard) { defaults.removeObject(forKey: pausedUntilKey) }
}
