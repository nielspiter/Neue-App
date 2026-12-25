import Foundation

/// GP-0181 (GainPlate · Masterplan Nr. 1, E11): Kalender auf „Heute“ zum Hin- und Herbewegen und Zoomen Woche ↔ Monat ↔ Jahr.
/// Die Wochenleiste folgt dem gewählten Tag und lässt sich wochenweise verschieben; ein Kalender-Knopf im Kopf blendet
/// den ganzen Kalender ein (Woche, Monat, Jahr), Antippen eines Tages wählt ihn auf „Heute“.
/// Nur vorhandene Daten (Tage mit Einträgen als ruhiger Punkt, `Z2MonthDots`), ohne Wertung und ohne Ziel; im Schutzfall
/// sieht der Kalender gleich aus. Nie in die Zukunft über die laufende Woche hinaus. Reine Entscheidungen, ohne Oberfläche.
enum Z2CalendarZoom {
    enum Zoom: String, CaseIterable, Identifiable {
        case week, month, year
        var id: String { rawValue }
        var titleKey: String { "gp181.zoom." + rawValue }
    }

    /// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie den Schlüssel roh.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Kalender mit Montag zuerst (wie die Wochenleiste in Stufe 2).
    static func calendar(_ base: Calendar = .current) -> Calendar { NewTodayWeek.mondayFirst(base) }

    /// Tag um `weeks` Wochen verschoben (gleicher Wochentag). Nie später als `today`.
    static func shiftWeek(_ day: Date, by weeks: Int, today: Date, calendar: Calendar = .current) -> Date {
        let moved: Date = calendar.date(byAdding: .day, value: 7 * weeks, to: calendar.startOfDay(for: day)) ?? day
        let end: Date = calendar.startOfDay(for: today)
        return moved > end ? end : moved
    }

    /// Monat um `months` verschoben (erster Tag des Monats). Nie nach dem Monat von `today`.
    static func shiftMonth(_ month: Date, by months: Int, today: Date, calendar: Calendar = .current) -> Date {
        let start: Date = calendar.dateInterval(of: .month, for: month)?.start ?? month
        let moved: Date = calendar.date(byAdding: .month, value: months, to: start) ?? start
        let limit: Date = calendar.dateInterval(of: .month, for: today)?.start ?? today
        return moved > limit ? limit : moved
    }

    /// Jahr um `years` verschoben (erster Tag des Jahres). Nie nach dem Jahr von `today`.
    static func shiftYear(_ year: Date, by years: Int, today: Date, calendar: Calendar = .current) -> Date {
        let start: Date = calendar.dateInterval(of: .year, for: year)?.start ?? year
        let moved: Date = calendar.date(byAdding: .year, value: years, to: start) ?? start
        let limit: Date = calendar.dateInterval(of: .year, for: today)?.start ?? today
        return moved > limit ? limit : moved
    }

    /// Weiter vor geht nur bis zum heutigen Zeitraum.
    static func canGoForward(_ date: Date, zoom: Zoom, today: Date, calendar: Calendar = .current) -> Bool {
        let unit: Calendar.Component = zoom == .week ? .weekOfYear : (zoom == .month ? .month : .year)
        guard let a = calendar.dateInterval(of: unit, for: date), let b = calendar.dateInterval(of: unit, for: today) else {
            return false
        }
        return a.start < b.start
    }

    /// Die zwölf Monate eines Jahres (je erster Tag).
    static func months(ofYear year: Date, calendar: Calendar = .current) -> [Date] {
        guard let start = calendar.dateInterval(of: .year, for: year)?.start else { return [] }
        return (0..<12).compactMap { calendar.date(byAdding: .month, value: $0, to: start) }
    }

    /// Ein Tag ist wählbar, wenn er nicht nach heute liegt.
    static func isSelectable(_ day: Date, today: Date, calendar: Calendar = .current) -> Bool {
        calendar.startOfDay(for: day) <= calendar.startOfDay(for: today)
    }

    /// Wischen auf der Wochenleiste: ab dieser Strecke (pt) wird eine Woche weitergeblättert.
    static let swipeThreshold: Double = 40

    /// Richtung aus der Wischstrecke: −1 = Woche zurück (nach rechts gewischt), +1 = weiter, 0 = nichts.
    static func swipeWeeks(translation: Double) -> Int {
        if translation > swipeThreshold { return -1 }
        if translation < -swipeThreshold { return 1 }
        return 0
    }

    /// GP-0292 (Soll-Video 9.12.2026, Paket 2): Kalender klappt auf „Heute“ an Ort und Stelle auf. Ein Tipp auf den
    /// Kalender-Knopf geht Woche → Monat → Jahr → wieder Woche (zugeklappt).
    static func nextInline(_ zoom: Zoom) -> Zoom {
        switch zoom {
        case .week: return .month
        case .month: return .year
        case .year: return .week
        }
    }

    /// GP-0298 (Rückmeldung Niels 9.12., Teil 1): Das Kalender-Symbol klappt nur zwischen Woche und Monat; vom Jahr geht
    /// es wieder zu. Das Jahr erreicht man im Monat über die Überschrift (wie im iPhone-Kalender), falls eingeschaltet.
    static func toggled(_ zoom: Zoom) -> Zoom { zoom == .week ? .month : .week }

    /// Schalter für die Jahresansicht (Niels: „nur, wenn das Aufklappen sauber geht“). Ab Werk AUS (Koordinator 9.12.:
    /// Platz 1 beider Entwurfs-Sätze hat kein Jahr).
    static let yearKey = "gp.calendarYear"

    static func yearOn(defaults: UserDefaults = .standard) -> Bool {
        defaults.bool(forKey: yearKey)
    }

    /// Tipp auf die Überschrift: Monat → Jahr (nur mit Schalter), Jahr → Monat; die Woche bleibt Woche.
    static func headerTapped(_ zoom: Zoom, yearOn: Bool) -> Zoom {
        switch zoom {
        case .month: return yearOn ? .year : .month
        case .year: return .month
        case .week: return .week
        }
    }

    /// Aufgeklappt heißt: Monat oder Jahr; „Woche“ ist die bisherige Leiste.
    static func isExpanded(_ zoom: Zoom) -> Bool { zoom != .week }

    static let keys: [String] = ["gp181.title", "gp181.open", "gp181.open.hint", "gp181.zoom.week", "gp181.zoom.month",
                                 "gp181.zoom.year", "gp181.prev", "gp181.next", "gp181.today", "gp181.week.hint"]
}
