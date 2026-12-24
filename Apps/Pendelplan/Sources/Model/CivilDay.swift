import Foundation

/// Ein Kalendertag ohne Uhrzeit und ohne Zeitzone. Alle Plan-Rechnungen laufen auf Tagen, damit
/// Sommerzeit und Zeitzonen nie einen Tag verschieben.
struct CivilDay: Codable, Hashable, Comparable, Sendable, CustomStringConvertible {
    let year: Int
    let month: Int
    let day: Int

    init(_ year: Int, _ month: Int, _ day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    /// Tag aus einer fortlaufenden Nummer (0 = 1.1.1970).
    init(ordinal: Int) {
        // Nach Howard Hinnant, "civil_from_days".
        let z = ordinal + 719_468
        let era = (z >= 0 ? z : z - 146_096) / 146_097
        let doe = z - era * 146_097
        let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146_096) / 365
        let y = yoe + era * 400
        let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
        let mp = (5 * doy + 2) / 153
        let d = doy - (153 * mp + 2) / 5 + 1
        let m = mp < 10 ? mp + 3 : mp - 9
        self.init(m <= 2 ? y + 1 : y, m, d)
    }

    /// Gregorianischer Kalender in der Zeitzone des iPhones. Bewusst nicht `Calendar.current`: Wer sein iPhone auf den
    /// buddhistischen oder japanischen Kalender gestellt hat, bekäme sonst ein anderes Jahr und damit einen falschen Plan.
    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return calendar
    }

    /// Tag eines Datums im angegebenen Kalender.
    init(_ date: Date, calendar: Calendar = CivilDay.calendar) {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        self.init(parts.year ?? 1970, parts.month ?? 1, parts.day ?? 1)
    }

    /// Liest "YYYY-MM-DD".
    init?(iso: String) {
        let parts = iso.trimmingCharacters(in: .whitespaces).split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3, (1...12).contains(parts[1]), (1...31).contains(parts[2]) else { return nil }
        guard parts[2] <= CivilDay.daysIn(month: parts[1], year: parts[0]) else { return nil }
        self.init(parts[0], parts[1], parts[2])
    }

    /// Fortlaufende Nummer (0 = 1.1.1970), nach Howard Hinnant, "days_from_civil".
    var ordinal: Int {
        let y = month <= 2 ? year - 1 : year
        let era = (y >= 0 ? y : y - 399) / 400
        let yoe = y - era * 400
        let mp = month > 2 ? month - 3 : month + 9
        let doy = (153 * mp + 2) / 5 + day - 1
        let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
        return era * 146_097 + doe - 719_468
    }

    /// Wochentag nach ISO: 1 = Montag … 7 = Sonntag.
    var isoWeekday: Int {
        let mod = ((ordinal % 7) + 7) % 7 // 0 = Donnerstag
        return (mod + 3) % 7 + 1
    }

    var isWeekend: Bool { isoWeekday >= 6 }

    func adding(days: Int) -> CivilDay { CivilDay(ordinal: ordinal + days) }

    func days(until other: CivilDay) -> Int { other.ordinal - ordinal }

    var iso: String { String(format: "%04d-%02d-%02d", year, month, day) }
    var description: String { iso }

    /// Kompakt für Kalenderdateien: "YYYYMMDD".
    var compact: String { String(format: "%04d%02d%02d", year, month, day) }

    static func < (lhs: CivilDay, rhs: CivilDay) -> Bool { lhs.ordinal < rhs.ordinal }

    static func daysIn(month: Int, year: Int) -> Int {
        switch month {
        case 2: return isLeap(year) ? 29 : 28
        case 4, 6, 9, 11: return 30
        default: return 31
        }
    }

    static func isLeap(_ year: Int) -> Bool { (year % 4 == 0 && year % 100 != 0) || year % 400 == 0 }

    static var today: CivilDay { CivilDay(Date()) }

    var firstOfMonth: CivilDay { CivilDay(year, month, 1) }
    var lastOfMonth: CivilDay { CivilDay(year, month, CivilDay.daysIn(month: month, year: year)) }

    /// Erster Tag des Folgemonats.
    var nextMonth: CivilDay { month == 12 ? CivilDay(year + 1, 1, 1) : CivilDay(year, month + 1, 1) }
    var previousMonth: CivilDay { month == 1 ? CivilDay(year - 1, 12, 1) : CivilDay(year, month - 1, 1) }

    /// Datum um `minutes` nach Mitternacht dieses Tages im angegebenen Kalender.
    func date(minutes: Int = 0, calendar: Calendar = CivilDay.calendar) -> Date {
        var parts = DateComponents()
        parts.year = year
        parts.month = month
        parts.day = day
        parts.hour = minutes / 60
        parts.minute = minutes % 60
        return calendar.date(from: parts) ?? Date(timeIntervalSince1970: TimeInterval(ordinal) * 86_400)
    }
}

/// Geschlossener Bereich von Tagen.
struct DayRange: Codable, Hashable, Sendable {
    var start: CivilDay
    var end: CivilDay

    init(_ start: CivilDay, _ end: CivilDay) {
        self.start = min(start, end)
        self.end = max(start, end)
    }

    static func month(_ year: Int, _ month: Int) -> DayRange {
        let first = CivilDay(year, month, 1)
        return DayRange(first, first.lastOfMonth)
    }

    static func year(_ year: Int) -> DayRange { DayRange(CivilDay(year, 1, 1), CivilDay(year, 12, 31)) }

    var count: Int { start.days(until: end) + 1 }
    func contains(_ day: CivilDay) -> Bool { day >= start && day <= end }
    var days: [CivilDay] { (0..<count).map { start.adding(days: $0) } }

    /// Gemeinsame Tage zweier Bereiche, nil wenn es keine gibt.
    func intersection(_ other: DayRange) -> DayRange? {
        let first = max(start, other.start)
        let last = min(end, other.end)
        return first <= last ? DayRange(first, last) : nil
    }
}
