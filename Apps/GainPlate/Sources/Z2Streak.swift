import Foundation
import PhotoCore

/// GP-0117 (Stufe 2, neue Oberfläche): Serie = Tage mit Eintrag, die zusammenhängen. Reine Entscheidungen ohne Oberfläche.
///
/// Überbrückungs-Regel (freundlich, ohne Kauf, ohne Druck):
/// - Gezählt werden nur Kalendertage mit mindestens einem Eintrag; mehrere Einträge am selben Tag zählen einmal.
/// - Ein einzelner Tag ohne Eintrag zwischen zwei Tagen mit Eintrag unterbricht die Serie nicht (er zählt aber nicht mit).
/// - Erst zwei Tage ohne Eintrag hintereinander beenden die Serie.
/// - Heute zählt als „noch offen“: Ist der letzte Eintrag von vorgestern, läuft die Serie noch (gestern wäre überbrückt,
///   sobald heute etwas dazukommt). Liegt er drei oder mehr Tage zurück, ist die Serie 0.
/// - Einträge in der Zukunft zählen nicht.
/// Ohne Lücken ist das Ergebnis gleich `Streaks.compute(...).current` (eine Wahrheit, nur um die Überbrückung erweitert).
enum Z2Streak {
    /// Stufe 2 der neuen Oberfläche, nur über `NewSurface.isOn` und `SurfaceStyle.isStage2` (nie den Schlüssel roh).
    static func isStage2(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Längste Lücke (Tage ohne Eintrag), die überbrückt wird.
    static let bridgeableGap = 1

    /// Symbol des Zählers (eigene Wahl aus Apples Satz).
    static let symbol = "leaf.fill"

    struct Result: Equatable {
        /// Tage mit Eintrag in der laufenden Serie.
        var days: Int
        /// Überbrückte Tage ohne Eintrag in der laufenden Serie.
        var bridged: Int
    }

    /// Tage (Tagesanfang im Kalender) mit mindestens einem Eintrag, ohne Tage nach heute. Eine Stelle für Serie und Wochenzeichen.
    private static func entryDays(dates: [Date], today: Date, calendar: Calendar) -> Set<Date> {
        Set(dates.map { calendar.startOfDay(for: $0) }.filter { $0 <= today })
    }

    /// Laufende Serie nach der Überbrückungs-Regel.
    static func result(dates: [Date], now: Date = .now, calendar: Calendar = .current) -> Result {
        let today: Date = calendar.startOfDay(for: now)
        let days: Set<Date> = entryDays(dates: dates, today: today, calendar: calendar)
        guard let latest = days.max() else { return Result(days: 0, bridged: 0) }
        let sinceLatest: Int = calendar.dateComponents([.day], from: latest, to: today).day ?? Int.max
        // Heute ist noch offen: bis zu `bridgeableGap` freie Tage vor heute halten die Serie.
        guard sinceLatest <= bridgeableGap + 1 else { return Result(days: 0, bridged: 0) }
        var count = 1
        var bridged = 0
        var cursor = latest
        while true {
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            if days.contains(previous) {
                count += 1
                cursor = previous
                continue
            }
            guard let beforeGap = calendar.date(byAdding: .day, value: -(bridgeableGap + 1), to: cursor),
                  days.contains(beforeGap) else { break }
            count += 1
            bridged += bridgeableGap
            cursor = beforeGap
        }
        return Result(days: count, bridged: bridged)
    }

    /// Kurzform: Tage mit Eintrag in der laufenden Serie.
    static func current(dates: [Date], now: Date = .now, calendar: Calendar = .current) -> Int {
        result(dates: dates, now: now, calendar: calendar).days
    }

    /// Zahl für die Serien-Abzeichen: in Stufe 2 mit Überbrückung (gleiche Zahl wie der Zähler), sonst wie bisher.
    static func badgeCount(dates: [Date], stage2: Bool, now: Date = .now, calendar: Calendar = .current) -> Int {
        stage2 ? current(dates: dates, now: now, calendar: calendar)
               : Streaks.compute(dates: dates, now: now, calendar: calendar).current
    }

    /// Zähler und Blatt nur in Stufe 2; im Schutzfall und in der Pause ganz aus (wie `DaysWithEntries.shown`).
    static func shows(stage2: Bool, plan: GainPlan?, gate: GateState) -> Bool {
        stage2 && Protection.showsStreak(plan: plan) && !gate.protection && !gate.paused
    }

    // MARK: Woche im Blatt

    enum DayMark: Equatable {
        /// Mindestens ein Eintrag.
        case entry
        /// Kein Eintrag, aber überbrückt (Serie läuft weiter).
        case bridged
        /// Heute ohne Eintrag: noch offen, keine Wertung.
        case open
        /// Vergangener Tag ohne Eintrag, nicht überbrückt.
        case none
        /// Tag liegt in der Zukunft.
        case future
    }

    /// Zeichen je Tag. Überbrückt ist ein vergangener freier Tag, wenn der Tag davor einen Eintrag hat und der Tag danach
    /// einen Eintrag hat oder heute (noch offen) ist.
    static func marks(for week: [Date], dates: [Date], now: Date = .now, calendar: Calendar = .current) -> [DayMark] {
        let today: Date = calendar.startOfDay(for: now)
        let days: Set<Date> = entryDays(dates: dates, today: today, calendar: calendar)
        return week.map { raw in
            let day = calendar.startOfDay(for: raw)
            if day > today { return .future }
            if days.contains(day) { return .entry }
            if day == today { return .open }
            guard let before = calendar.date(byAdding: .day, value: -1, to: day),
                  let after = calendar.date(byAdding: .day, value: 1, to: day) else { return .none }
            if days.contains(before) && (days.contains(after) || after == today) { return .bridged }
            return .none
        }
    }

    /// Vorlesetext je Tag (nur Datum und Zustand, keine Wertung).
    static func label(date: Date, mark: DayMark, locale: Locale = .current, calendar: Calendar = .current) -> String {
        var style = Date.FormatStyle(calendar: calendar, timeZone: calendar.timeZone).locale(locale)
        style = style.weekday(.wide).day().month(.wide)
        let name = date.formatted(style)
        let key: String
        switch mark {
        case .entry: key = "z2.streak.day.entry"
        case .bridged: key = "z2.streak.day.bridged"
        case .open: key = "z2.streak.day.open"
        case .none: key = "z2.streak.day.none"
        case .future: key = "z2.streak.day.future"
        }
        return String(format: T(key), name)
    }

    /// „1 Tag in Serie“ / „%d Tage in Serie“.
    static func countText(_ days: Int) -> String {
        days == 1 ? T("z2.streak.count.one") : T("z2.streak.count.other", days)
    }

    /// `-shotStreakSheet YES` (nur Bildschirmfotos): Blatt gleich offen.
    static var shotOpensSheet: Bool { UserDefaults.standard.bool(forKey: "shotStreakSheet") }
}
