import Foundation

// Ohne App-Bezug: Diese Datei wird auch vom Prüfprogramm für die E-Rechnung übersetzt (qa/e-rechnung-pruefen.sh).

extension Calendar {
    /// Rechnungen zählen immer gregorianisch, auch wenn das iPhone einen anderen Kalender führt: Sonst hieße die erste Rechnung in
    /// Bangkok „RE-2569-001“. Zeitzone und Wochenbeginn bleiben die des iPhones.
    static var inApp: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = .current
        calendar.timeZone = .current
        let days: [Locale.Weekday] = [.sunday, .monday, .tuesday, .wednesday, .thursday, .friday, .saturday]
        if let first = days.firstIndex(of: Locale.current.firstDayOfWeek) { calendar.firstWeekday = first + 1 }
        return calendar
    }
}

extension FormatStyle where Self == Date.FormatStyle {
    /// Datum in Worten und Ziffern mit dem Kalender der App; die Sprache setzt weiter `.locale(…)`.
    static var inApp: Date.FormatStyle { Date.FormatStyle(calendar: .inApp) }
}
