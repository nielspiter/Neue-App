import Foundation

/// GP-0388: Jedes Datum, das die App als Text zeigt, läuft hierüber: gregorianisch (`Calendar.app`) und in der Sprache,
/// die in der App gewählt ist. Ohne eigene Wahl bleibt die Sprache des iPhones, wie bisher.
extension Date {
    func shown(_ style: Date.FormatStyle, device: Calendar = .current) -> String {
        var own: Date.FormatStyle = style
        own.calendar = Calendar.app(device: device)
        // Eine ausdrücklich gesetzte Sprache des Stils gilt weiter.
        if style.locale == Locale.autoupdatingCurrent, AppLanguage.chosen() != nil {
            own.locale = AppLanguage.locale
        }
        return formatted(own)
    }

    func shown(date: Date.FormatStyle.DateStyle, time: Date.FormatStyle.TimeStyle) -> String {
        shown(Date.FormatStyle(date: date, time: time))
    }
}
