import Foundation

/// GP-0261 (Store-Bilder 5 und 7 aus `docs/store-bilder-plan.md`, Auftrag Koordinator 8.12.): zwei Startschalter nur für
/// Bildschirmfotos. `-shotCalendarZoom week|month|year` öffnet auf „Heute“ (Stufe 2) gleich den Kalender in diesem Zoom;
/// `-scrollTo body` holt im Fortschritt die Körperwerte-Karte ins Bild (wie `-scrollTo energy`, D72). Ohne Startargument
/// ändert sich nichts. Reine Entscheidungen, damit Tests sie ohne Bildschirm prüfen.
enum Z2StoreShots {
    static let calendarZoomKey = "shotCalendarZoom"
    static let bodyScrollID = "body"
    static let energyScrollID = "energy"
    /// GP-0370: „Weitere Auswertungen“ am Ende von Fortschritt; „Geplant“ auf Heute.
    static let areasScrollID = "areas"
    static let plannedScrollID = "planned"
    /// GP-0371: „Kalorien im Monat“ im Fortschritt.
    static let monthScrollID = "month"

    /// Zoom für den Kalender aus dem Startargument; unbekannte Werte und kein Argument = kein Kalender.
    static func calendarZoom(_ raw: String?) -> Z2CalendarZoom.Zoom? {
        raw.flatMap { Z2CalendarZoom.Zoom(rawValue: $0) }
    }

    static func calendarZoom(defaults: UserDefaults = .standard) -> Z2CalendarZoom.Zoom? {
        calendarZoom(defaults.string(forKey: calendarZoomKey))
    }

    /// GP-0371: `-shotRemindersBlocked YES` zeigt die Seite „Erinnerungen“, wie sie mit gesperrten Mitteilungen aussieht.
    static func remindersBlocked(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: "shotRemindersBlocked") }

    static func showsMoreWays(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: "shotMoreWays") }

    /// GP-0371: `-shotAskDelete YES` öffnet im Profil die Rückfrage „Alle Daten löschen“ (löscht nichts).
    static func asksDelete(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: "shotAskDelete") }

    /// GP-0371: `-shotDaysAgo 1` wählt auf „Heute“ gleich einen früheren Tag (Beleg, dass ein Eintrag dort landet).
    static let daysAgoKey = "shotDaysAgo"

    static func chosenDay(defaults: UserDefaults = .standard, now: Date = .now, calendar: Calendar = .current) -> Date? {
        let days: Int = defaults.integer(forKey: daysAgoKey)
        guard days > 0 else { return nil }
        return calendar.date(byAdding: .day, value: -days, to: calendar.startOfDay(for: now))
    }

    /// Karte im Fortschritt, zu der `-scrollTo` springt; nur bekannte Ziele.
    static func progressScrollID(_ target: String?) -> String? {
        guard let target, [energyScrollID, bodyScrollID, areasScrollID, monthScrollID].contains(target) else { return nil }
        return target
    }
}
