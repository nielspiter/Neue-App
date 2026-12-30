import Foundation
import PhotoCore

/// Das „Heute“ der App. In Testfassungen verschiebbar (`-shotDate 2027-09-11` oder `-qaDateOffset` des Kerns).
enum Heute {
    static var now: Date {
        #if DEBUG
        if let text = UserDefaults.standard.string(forKey: "shotDate"), let day = date(text) { return day }
        #endif
        return CoreClock.now
    }

    static var month: Int { TextLanguage.calendar.component(.month, from: now) }
    static var year: Int { TextLanguage.calendar.component(.year, from: now) }

    /// „2027-09-11“ als Mittag dieses Tages.
    static func date(_ text: String) -> Date? {
        let parts = text.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return TextLanguage.calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: 12))
    }
}

/// Zähler, der nach jeder Änderung an Mengen, Flächen oder Angaben steigt. Ansichten, die daraus rechnen,
/// lesen ihn mit `@AppStorage(Stand.key)` und zeichnen sich dann neu.
enum Stand {
    static let key = "rasen.stand"

    static func bump() {
        UserDefaults.standard.set(UserDefaults.standard.integer(forKey: key) + 1, forKey: key)
    }
}

/// Erster Tag mit der App. Monate davor sind im Rasenjahr leer, nicht „versäumt“.
enum FirstUse {
    static let key = "rasen.firstUse"

    static var date: Date {
        let seconds = UserDefaults.standard.double(forKey: key)
        return seconds > 0 ? Date(timeIntervalSince1970: seconds) : Heute.now
    }

    static func markIfNeeded() {
        if UserDefaults.standard.double(forKey: key) <= 0 { set(Heute.now) }
    }

    static func set(_ date: Date) { UserDefaults.standard.set(date.timeIntervalSince1970, forKey: key) }
}
