import Foundation
import UserNotifications
import PhotoCore

/// Lokale Erinnerungen (nur auf dem iPhone): zwei Tage vor der Periode, Beginn der fruchtbaren Tage, Pille täglich.
/// Alle sind anfangs aus; erst beim Einschalten fragt die App nach der Erlaubnis für Mitteilungen.
struct ReminderPlan: Codable, Equatable, Sendable {
    var periodSoon = false
    var fertile = false
    var pill = false
    var pillHour = 20
    var pillMinute = 0
    /// Auf dem Sperrbildschirm steht nur „Calendula“ mit einem neutralen Satz.
    var discreet = true

    static let key = "reminderPlan"
    static let ids = ["zyklus.period", "zyklus.fertile", "zyklus.pill"]

    init(periodSoon: Bool = false, fertile: Bool = false, pill: Bool = false, pillHour: Int = 20, pillMinute: Int = 0,
         discreet: Bool = true) {
        self.periodSoon = periodSoon
        self.fertile = fertile
        self.pill = pill
        self.pillHour = pillHour
        self.pillMinute = pillMinute
        self.discreet = discreet
    }

    /// Fehlende Felder (ältere Fassung) nehmen die Vorgabe, statt alle Einstellungen zu verwerfen.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        periodSoon = try c.decodeIfPresent(Bool.self, forKey: .periodSoon) ?? false
        fertile = try c.decodeIfPresent(Bool.self, forKey: .fertile) ?? false
        pill = try c.decodeIfPresent(Bool.self, forKey: .pill) ?? false
        pillHour = try c.decodeIfPresent(Int.self, forKey: .pillHour) ?? 20
        pillMinute = try c.decodeIfPresent(Int.self, forKey: .pillMinute) ?? 0
        discreet = try c.decodeIfPresent(Bool.self, forKey: .discreet) ?? true
    }

    enum CodingKeys: String, CodingKey { case periodSoon, fertile, pill, pillHour, pillMinute, discreet }

    var isAnyOn: Bool { periodSoon || fertile || pill }

    static func load(_ defaults: UserDefaults = .standard) -> ReminderPlan {
        guard let d = defaults.data(forKey: key), let p = try? JSONDecoder().decode(ReminderPlan.self, from: d) else { return ReminderPlan() }
        return p
    }

    func save(_ defaults: UserDefaults = .standard) {
        if let d = try? JSONEncoder().encode(self) { defaults.set(d, forKey: Self.key) }
    }

    /// Zeitpunkte nach der aktuellen Vorausschau (9:00 Uhr). Ohne Vorausschau oder pausiert: keine.
    /// `showsFertile`: Die App zeigt gerade fruchtbare Tage (nicht ausgeblendet, keine Pille).
    func dates(for forecast: Forecast, settings: CycleSettings, showsFertile: Bool = true,
               now: Date = .now) -> (period: Date?, fertile: Date?) {
        guard !settings.paused else { return (nil, nil) }
        func at9(_ d: Date) -> Date { CycleMath.calendar.date(bySettingHour: 9, minute: 0, second: 0, of: d) ?? d }
        var periodDate: Date?
        if periodSoon, let next = forecast.nextStart {
            let date = at9(CycleMath.add(-2, to: next))
            if date > now { periodDate = date }
        }
        var fertileDate: Date?
        if fertile, showsFertile, settings.showFertile, FertileWindow.enabled,
           let window = CycleMath.upcomingFertile(forecast, today: now)?.window {
            let date = at9(window.lowerBound)
            if date > now { fertileDate = date }
        }
        return (periodDate, fertileDate)
    }

    /// Alles, wovon die Mitteilungen abhängen. Ändert sich etwas davon, plant `RootView` neu.
    struct Request: Equatable, Sendable {
        var plan: ReminderPlan
        var settings: CycleSettings
        var forecast: Forecast
        var showsFertile: Bool
        var language: String
        var allowed: Bool
        var today: Date
    }

    /// Bestehende Mitteilungen ersetzen. Fragt nie nach der Erlaubnis (das macht der Schalter unter „Ich“).
    @MainActor
    static func schedule(_ request: Request) async {
        Reminders.cancel(ids)
        let plan = request.plan
        guard request.allowed, plan.isAnyOn, !request.settings.paused else { return }
        let d = plan.dates(for: request.forecast, settings: request.settings, showsFertile: request.showsFertile)
        let neutral = T("rem.neutral.body")
        if let at = d.period, !Task.isCancelled {
            await Reminders.scheduleOnce(id: ids[0], at: at, title: plan.discreet ? "Calendula" : T("rem.period.title"),
                                         body: plan.discreet ? neutral : T("rem.period.body"))
        }
        if let at = d.fertile, !Task.isCancelled {
            await Reminders.scheduleOnce(id: ids[1], at: at, title: plan.discreet ? "Calendula" : T("rem.fertile.title"),
                                         body: plan.discreet ? neutral : T("rem.fertile.body"))
        }
        if plan.pill, !Task.isCancelled {
            await Reminders.scheduleDaily(id: ids[2], hour: plan.pillHour, minute: plan.pillMinute,
                                          title: plan.discreet ? "Calendula" : T("rem.pill.title"),
                                          body: plan.discreet ? T("rem.neutral.daily") : T("rem.pill.body"))
        }
    }

    /// Geplante und schon angezeigte Mitteilungen entfernen (beim Löschen aller Daten).
    static func removeAll() {
        Reminders.cancel(ids)
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: ids)
    }
}
