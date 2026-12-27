import Foundation
import UserNotifications
import PhotoCore

/// Lokale Erinnerungen (nur auf dem iPhone): zwei Tage vor dem frühesten Beginn der Periode, Beginn der fruchtbaren Tage, Pille täglich.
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

    enum Kind: Sendable { case period, fertile, pill }

    /// Was auf dem Sperrbildschirm steht. Eine Quelle für die Mitteilung und ihre Vorschau unter „Ich“.
    func text(_ kind: Kind) -> (title: String, body: String) {
        if discreet { return ("Calendula", kind == .pill ? T("rem.neutral.daily") : T("rem.neutral.body")) }
        switch kind {
        case .period: return (T("rem.period.title"), T("rem.period.body"))
        case .fertile: return (T("rem.fertile.title"), T("rem.fertile.body"))
        case .pill: return (T("rem.pill.title"), T("rem.pill.body"))
        }
    }

    /// Vorschau: die erste eingeschaltete Erinnerung.
    var preview: (title: String, body: String) {
        text(!periodSoon && fertile ? .fertile : !periodSoon && pill ? .pill : .period)
    }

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
        // Vor dem frühesten Tag, nicht vor dem mittleren: Sonst käme sie bei schwankenden Zyklen zu spät.
        if periodSoon, let first = forecast.startWindow?.lowerBound ?? forecast.nextStart {
            let date = at9(CycleMath.add(-2, to: first))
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

    /// Bestehende Mitteilungen ersetzen, auch schon angezeigte: Nach einem Eintrag stimmen sie nicht mehr. Fragt nie nach der Erlaubnis (das macht der Schalter unter „Ich“).
    @MainActor
    static func schedule(_ request: Request) async {
        removeAll()
        let plan = request.plan
        guard request.allowed, plan.isAnyOn, !request.settings.paused else { return }
        let d = plan.dates(for: request.forecast, settings: request.settings, showsFertile: request.showsFertile)
        if let at = d.period, !Task.isCancelled {
            let text = plan.text(.period)
            await Reminders.scheduleOnce(id: ids[0], at: at, title: text.title, body: text.body)
        }
        if let at = d.fertile, !Task.isCancelled {
            let text = plan.text(.fertile)
            await Reminders.scheduleOnce(id: ids[1], at: at, title: text.title, body: text.body)
        }
        if plan.pill, !Task.isCancelled {
            let text = plan.text(.pill)
            await Reminders.scheduleDaily(id: ids[2], hour: plan.pillHour, minute: plan.pillMinute, title: text.title, body: text.body)
        }
    }

    /// Geplante und schon angezeigte Mitteilungen entfernen.
    static func removeAll() {
        Reminders.cancel(ids)
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: ids)
    }
}
