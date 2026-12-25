import Foundation
import PhotoCore

/// Das „Jetzt“ der App. Mit Beispieldaten (`-seedDemo YES`, nur Testfassung) steht die Uhr fest, damit jedes Bildschirmfoto
/// dieselbe Woche zeigt.
enum AppClock {
    static var now: Date {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "seedDemo") { return demo }
        #endif
        return CoreClock.now
    }

    /// Donnerstag, 14. Januar 2027, 19:05 Uhr.
    static var demo: Date {
        Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: 14, hour: 19, minute: 5)) ?? CoreClock.now
    }

    static func isToday(_ date: Date) -> Bool { Calendar.current.isDate(date, inSameDayAs: now) }
}
