import SwiftUI

extension Date.FormatStyle {
    /// Immer gregorianisch. Ohne Vorgabe nimmt iOS den Kalender des iPhones, und bei Region Saudi-Arabien stünde beim Termin ein
    /// islamisches Datum, das nicht zur gerechneten Woche passt.
    var gregorian: Date.FormatStyle {
        var style = self
        style.calendar = CalendarDay.calendar
        return style
    }
}
