import Foundation
import PhotoCore

/// Die Uhr der App. Im Laden immer die echte Zeit; nur für Bildschirmfotos (Testbau, `-seedDemo YES` oder `-shotDate 2026-11-30`)
/// steht sie fest auf 9:41 Uhr, damit Wochentage, Fristen und Summen auf jedem Bild gleich sind.
enum WegClock {
    static var now: Date {
        #if DEBUG
        if let fixed { return fixed }
        #endif
        return Date()
    }

    static func isToday(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
        calendar.isDate(date, inSameDayAs: now)
    }

    #if DEBUG
    private static let fixed: Date? = {
        let defaults = UserDefaults.standard
        let wish: String? = defaults.string(forKey: "shotDate")
        guard wish != nil || defaults.bool(forKey: "seedDemo") else { return nil }
        let parts: [Int] = (wish ?? "2026-12-22").split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return Calendar.current.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: 9, minute: 41))
    }()
    #endif
}

/// Schalter nur für Bildschirmfotos; außerhalb des Testbaus immer aus.
enum WegShot {
    /// Die Leiste „Rückgängig“ bleibt stehen (`-shotHold YES`).
    static var holdsUndo: Bool { flag("shotHold") }
    /// Seite gleich am Ende zeigen (`-shotEnd YES`).
    static var showsEnd: Bool { flag("shotEnd") }

    /// Vorbelegter Text oder Stand (`-shotOdo 84346`).
    static func number(_ key: String) -> Double? {
        #if DEBUG
        let value = UserDefaults.standard.double(forKey: key)
        return value > 0 ? value : nil
        #else
        return nil
        #endif
    }

    private static func flag(_ key: String) -> Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: key)
        #else
        return false
        #endif
    }
}
