import Foundation

// Ohne App-Bezug: Diese Datei wird auch vom Prüfprogramm für die E-Rechnung übersetzt (qa/e-rechnung-pruefen.sh).

extension Calendar {
    /// Rechnungen zählen immer gregorianisch, auch wenn das iPhone einen anderen Kalender führt: Sonst hieße die erste Rechnung in
    /// Bangkok „RE-2569-001“. Zeitzone und Wochenbeginn bleiben die des iPhones.
    static var inApp: Calendar {
        let device = Calendar.current
        guard device.identifier != .gregorian else { return device }
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = device.locale
        calendar.timeZone = device.timeZone
        calendar.firstWeekday = device.firstWeekday
        return calendar
    }
}

extension FormatStyle where Self == Date.FormatStyle {
    /// Datum in Worten und Ziffern mit dem Kalender der App; die Sprache setzt weiter `.locale(…)`.
    static var inApp: Date.FormatStyle { Date.FormatStyle(calendar: .inApp) }
}
