import Foundation

/// „Jetzt“ der App. Nur im Testbau verschiebbar (`-shotDate 2026-06-13`), damit Bildschirmfotos immer denselben Tag zeigen.
enum FangClock {
    static var now: Date {
        #if DEBUG
        if let text = UserDefaults.standard.string(forKey: "shotDate"), let day = day(text) { return day }
        #endif
        return Date()
    }

    /// „2026-06-13“ als 9:41 Uhr an diesem Tag (reine Logik, getestet).
    static func day(_ text: String, calendar: Calendar = WaterTime.calendar) -> Date? {
        let parts = text.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: 9, minute: 41))
    }
}
