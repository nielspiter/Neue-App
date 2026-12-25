import Foundation
import PhotoCore

/// Das „Jetzt“ der App. Für automatische Bildschirmfotos im Testbau lässt es sich festhalten
/// (`-shotNow 2026-12-10T09:41:00`), damit Datum, Woche und Zähler zu den Beispielwerten passen. Sonst die echte Zeit.
enum AppClock {
    static let fixed: Date? = {
        #if DEBUG
        return UserDefaults.standard.string(forKey: "shotNow").flatMap(parse)
        #else
        return nil
        #endif
    }()

    static var now: Date { fixed ?? CoreClock.now }

    /// Zeitpunkt einer `TimelineView` in der Zeit der App.
    static func at(_ date: Date) -> Date { fixed ?? (CoreClock.offsetDays == 0 ? date : CoreClock.now) }

    static func parse(_ text: String) -> Date? {
        let format = DateFormatter()
        format.calendar = Calendar(identifier: .gregorian)
        format.locale = Locale(identifier: "en_US_POSIX")
        format.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        return format.date(from: text)
    }
}
