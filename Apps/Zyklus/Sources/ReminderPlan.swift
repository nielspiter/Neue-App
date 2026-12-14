import Foundation
import PhotoCore

/// Lokale Erinnerungen (nur auf dem iPhone): Periode in 2 Tagen, fruchtbare Tage (geschätzt), Pille täglich.
struct ReminderPlan: Codable, Equatable, Sendable {
    var periodSoon = true
    var fertile = false
    var pill = false
    var pillHour = 20
    var pillMinute = 0

    private static let key = "reminderPlan"
    static let ids = ["zyklus.period", "zyklus.fertile", "zyklus.pill"]

    static func load(_ defaults: UserDefaults = .standard) -> ReminderPlan {
        guard let d = defaults.data(forKey: key), let p = try? JSONDecoder().decode(ReminderPlan.self, from: d) else { return ReminderPlan() }
        return p
    }

    func save(_ defaults: UserDefaults = .standard) {
        if let d = try? JSONEncoder().encode(self) { defaults.set(d, forKey: Self.key) }
    }

    /// Zeitpunkte nach der aktuellen Vorausschau (9:00 Uhr). Ohne Vorausschau oder pausiert: keine.
    func dates(for forecast: Forecast, settings: CycleSettings, now: Date = .now) -> (period: Date?, fertile: Date?) {
        guard !settings.paused else { return (nil, nil) }
        func at9(_ d: Date) -> Date { CycleMath.calendar.date(bySettingHour: 9, minute: 0, second: 0, of: d) ?? d }
        let p = forecast.nextStart.map { at9(CycleMath.add(-2, to: $0)) }.flatMap { $0 > now ? $0 : nil }
        let f = forecast.fertile.map { at9($0.lowerBound) }.flatMap { $0 > now && settings.showFertile && FertileWindow.enabled ? $0 : nil }
        return (periodSoon ? p : nil, fertile ? f : nil)
    }

    func schedule(forecast: Forecast, settings: CycleSettings) async {
        Reminders.cancel(Self.ids)
        guard periodSoon || fertile || pill else { return }
        guard await Reminders.requestPermission() else { return }
        let d = dates(for: forecast, settings: settings)
        if let p = d.period { await Reminders.scheduleOnce(id: Self.ids[0], at: p, title: T("rem.period.title"), body: T("rem.period.body")) }
        if let f = d.fertile { await Reminders.scheduleOnce(id: Self.ids[1], at: f, title: T("rem.fertile.title"), body: T("rem.fertile.body")) }
        if pill { await Reminders.scheduleDaily(id: Self.ids[2], hour: pillHour, minute: pillMinute, title: T("rem.pill.title"), body: T("rem.pill.body")) }
    }
}
