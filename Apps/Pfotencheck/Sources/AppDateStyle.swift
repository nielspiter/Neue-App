import Foundation
import PhotoCore

/// Jedes Datum zählt gregorianisch, auch wenn das iPhone (z. B. Region Saudi-Arabien) einen anderen Kalender führt:
/// Sonst hieße der 30. Dezember auf der Bezahlseite „10. Radschab“.
extension Date.FormatStyle {
    var inAppCalendar: Date.FormatStyle {
        var style = self
        style.calendar = TextLanguage.calendar
        return style
    }
}

extension FormatStyle where Self == Date.FormatStyle {
    static var appDateTime: Date.FormatStyle { Date.FormatStyle.dateTime.inAppCalendar }
}
