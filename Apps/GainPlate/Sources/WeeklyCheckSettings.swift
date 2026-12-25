import Foundation

/// Einstellungen des Wochen-Abgleichs (Abgleich MacroFactor Nr. 138, 142, 144): fester Wochentag, Bausteine an oder aus,
/// Anpassung nach Gewicht an oder aus und eine Pause (z. B. Urlaub, Krankheit). Nur auf dem iPhone (`UserDefaults`).
struct WeeklyCheckSettings: Codable, Equatable {
    /// Fester Wochentag (1 = Sonntag … 7 = Samstag); nil: sieben Tage nach dem letzten Abgleich.
    var weekday: Int?
    /// Vorschlag für ein neues kcal-Ziel aus der Waage. Aus: der Abgleich zeigt nur, was Waage und Tagebuch sagen.
    var adjustsTarget: Bool
    /// Baustein „Waage“ (Veränderung, Wiegungen) zeigen.
    var showsScale: Bool
    /// Baustein „Tagebuch“ (erfasste Tage, Lücken) zeigen.
    var showsFood: Bool
    /// Pause bis einschließlich diesem Tag: kein Vorschlag, das Ziel bleibt.
    var pausedUntil: Date?

    init(weekday: Int? = nil, adjustsTarget: Bool = true, showsScale: Bool = true, showsFood: Bool = true,
         pausedUntil: Date? = nil) {
        self.weekday = weekday
        self.adjustsTarget = adjustsTarget
        self.showsScale = showsScale
        self.showsFood = showsFood
        self.pausedUntil = pausedUntil
    }

    private enum CodingKeys: String, CodingKey { case weekday, adjustsTarget, showsScale, showsFood, pausedUntil }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        weekday = try c.decodeIfPresent(Int.self, forKey: .weekday)
        adjustsTarget = try c.decodeIfPresent(Bool.self, forKey: .adjustsTarget) ?? true
        showsScale = try c.decodeIfPresent(Bool.self, forKey: .showsScale) ?? true
        showsFood = try c.decodeIfPresent(Bool.self, forKey: .showsFood) ?? true
        pausedUntil = try c.decodeIfPresent(Date.self, forKey: .pausedUntil)
    }

    static let storageKey = "gain.weeklyCheck.settings"
    /// Mit festem Wochentag liegen zwischen zwei Abgleichen mindestens so viele Tage.
    static let minDaysBetween = 4

    static func decode(_ data: Data) -> WeeklyCheckSettings {
        (try? JSONDecoder().decode(WeeklyCheckSettings.self, from: data)) ?? WeeklyCheckSettings()
    }

    var encoded: Data { (try? JSONEncoder().encode(self)) ?? Data() }

    static func load(defaults: UserDefaults = .standard) -> WeeklyCheckSettings {
        decode(defaults.data(forKey: storageKey) ?? Data())
    }

    func isPaused(now: Date = .now, calendar: Calendar = .current) -> Bool {
        guard let until = pausedUntil else { return false }
        return calendar.startOfDay(for: now) <= calendar.startOfDay(for: until)
    }

    /// Tag des nächsten Abgleichs (Tagesbeginn); nil, wenn noch nie abgeglichen (dann sofort fällig).
    func nextDue(lastHandled: Double, calendar: Calendar = .current) -> Date? {
        guard lastHandled > 0 else { return nil }
        let last = calendar.startOfDay(for: Date(timeIntervalSince1970: lastHandled))
        guard let weekday, (1...7).contains(weekday) else {
            return calendar.date(byAdding: .day, value: 7, to: last)
        }
        for offset in Self.minDaysBetween...(Self.minDaysBetween + 7) {
            if let day = calendar.date(byAdding: .day, value: offset, to: last),
               calendar.component(.weekday, from: day) == weekday { return day }
        }
        return calendar.date(byAdding: .day, value: 7, to: last)
    }

    /// Ist der Abgleich fällig? Immer nach derselben Kalenderregel wie die Anzeige (`nextDue`, `daysUntilDue`): ab
    /// Tagesbeginn des nächsten Abgleichstags. GP-0222: Ohne festen Wochentag galten vorher genau 7 × 24 Stunden ab der
    /// Uhrzeit der letzten Erledigung; dann stand „heute fällig“, die Karte kam aber erst abends (und mit der
    /// Zeitumstellung eine Stunde verschoben).
    func isDue(lastHandled: Double, now: Date = .now, calendar: Calendar = .current) -> Bool {
        guard let next = nextDue(lastHandled: lastHandled, calendar: calendar) else { return true }
        return now >= next
    }

    /// Ganze Tage bis zum nächsten Abgleich (0 = heute fällig).
    func daysUntilDue(lastHandled: Double, now: Date = .now, calendar: Calendar = .current) -> Int {
        guard let next = nextDue(lastHandled: lastHandled, calendar: calendar) else { return 0 }
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: next).day ?? 0
        return max(days, 0)
    }
}
