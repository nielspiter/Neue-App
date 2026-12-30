import Foundation
import PhotoCore

/// Daten in der Sprache der App und immer gregorianisch: Ohne Kalenderangabe stünde auf Geräten mit Region Saudi-Arabien ein islamisches Datum.
enum DayText {
    private static func style(_ locale: Locale) -> Date.FormatStyle { Date.FormatStyle(locale: locale, calendar: TextLanguage.calendar) }

    /// „30. Dez.“
    static func short(_ date: Date, locale: Locale = TextLanguage.dates) -> String {
        date.formatted(style(locale).day().month(.abbreviated))
    }

    /// „30. Dezember“
    static func long(_ date: Date, locale: Locale = TextLanguage.dates) -> String {
        date.formatted(style(locale).day().month(.wide))
    }

    /// „Mittwoch, 30. Dezember“
    static func weekday(_ date: Date, locale: Locale = TextLanguage.dates) -> String {
        date.formatted(style(locale).weekday(.wide).day().month(.wide))
    }
}
