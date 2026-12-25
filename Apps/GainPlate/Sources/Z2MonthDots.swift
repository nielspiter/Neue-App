import Foundation

/// GP-0107 (D277, Stufe 2): Monatsansicht im Kalender mit einem ruhigen Punkt je Tag mit Eintrag.
/// Reine Entscheidungen ohne Oberfläche: welche Tage einen Punkt bekommen, das Monatsraster, der Vorlesetext.
/// Nur vorhandene Daten (Einträge im Tagebuch), ohne Serie, ohne Wertung (eine Farbe, kein „gut/schlecht“) und ohne
/// Bezug zu einem Ziel: im Schutzfall sieht die Ansicht genauso aus, weil sie nie ein Ziel zeigt.
enum Z2MonthDots {
    /// Stufe 2 der neuen Oberfläche, nur über `NewSurface.isOn` und `SurfaceStyle.isStage2` (nie den Schlüssel roh).
    static func isStage2(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Was ein Tag im Raster zeigt.
    enum Mark: Equatable {
        /// Stufe 1: Stand-Zeichen sowie Plan- und Wiege-Punkt wie bisher.
        case legacy
        /// Stufe 2: ein ruhiger Punkt, weil es an dem Tag einen Eintrag gibt.
        case dot
        /// Stufe 2: kein Punkt, der Tag bleibt leer (keine Lücke wird hervorgehoben).
        case empty
    }

    static func mark(stage2: Bool, hasEntry: Bool) -> Mark {
        guard stage2 else { return .legacy }
        return hasEntry ? .dot : .empty
    }

    /// Tage des Monats (Tageszahlen 1…31), an denen mindestens ein Eintrag liegt. Mehrere Einträge am selben Tag
    /// zählen einmal; Einträge anderer Monate zählen nicht.
    static func daysWithEntries(dates: [Date], month: Date, calendar: Calendar = .current) -> Set<Int> {
        guard let interval = calendar.dateInterval(of: .month, for: month) else { return [] }
        var out: Set<Int> = []
        for date in dates where date >= interval.start && date < interval.end {
            out.insert(calendar.component(.day, from: date))
        }
        return out
    }

    /// Monatsraster: vorn leere Felder bis zum ersten Wochentag, dann alle Tage des Monats.
    static func grid(month: Date, calendar: Calendar = .current) -> [Date?] {
        guard let interval = calendar.dateInterval(of: .month, for: month) else { return [] }
        let first = interval.start
        let weekday = calendar.component(.weekday, from: first)
        let offset = (weekday - calendar.firstWeekday + 7) % 7
        let count = calendar.range(of: .day, in: .month, for: first)?.count ?? 30
        var out: [Date?] = Array(repeating: nil, count: offset)
        for index in 0..<count {
            out.append(calendar.date(byAdding: .day, value: index, to: first))
        }
        return out
    }

    /// Vorlesetext je Tag, z. B. „3. Dezember, Einträge vorhanden“. Nur Datum und Vorhandensein, nie ein Stand.
    static func label(date: Date, hasEntry: Bool, locale: Locale = .current, calendar: Calendar = .current) -> String {
        var style = Date.FormatStyle(calendar: calendar, timeZone: calendar.timeZone).locale(locale)
        style = style.day().month(.wide)
        let day = date.formatted(style)
        return String(format: T(hasEntry ? "z2.month.day.has" : "z2.month.day.none"), day)
    }
}
