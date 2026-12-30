import Foundation
import PhotoCore

/// Kalender für „Kam der Brief später an?“: ganze Wochen vom Briefdatum bis zum Ende der Frist.
struct ArrivalDays: Equatable {
    /// Mehr Wochen passen nicht auf die Seite; das Ende steht dann nur in der Legende.
    static let maxWeeks = 7

    let days: [Date]
    let letterDate: Date?
    /// `nil`, solange der Tag weder bekannt noch vorgeschlagen ist.
    let arrived: Date?
    let end: Date?
    let today: Date

    init(letterDate: Date?, arrived: Date?, end: Date?, today: Date, calendar base: Calendar = TextLanguage.calendar) {
        var calendar = base
        calendar.firstWeekday = 2
        calendar.minimumDaysInFirstWeek = 4
        self.letterDate = letterDate.map { calendar.startOfDay(for: $0) }
        self.arrived = arrived.map { calendar.startOfDay(for: $0) }
        self.end = end.map { calendar.startOfDay(for: $0) }
        self.today = calendar.startOfDay(for: today)
        guard let arrived = self.arrived ?? self.letterDate else {
            // Weder Briefdatum noch Tag: die letzten sieben Wochen bis heute zur Wahl.
            let from = calendar.date(byAdding: .day, value: -7 * (Self.maxWeeks - 1), to: self.today) ?? self.today
            let first = Self.monday(of: from, calendar)
            days = (0..<(Self.maxWeeks * 7)).compactMap { calendar.date(byAdding: .day, value: $0, to: first) }
            return
        }
        // Ohne Briefdatum zwei Wochen Rückblick, damit auch ein früherer Tag wählbar ist.
        let back = calendar.date(byAdding: .day, value: -14, to: arrived) ?? arrived
        let first = Self.monday(of: min(self.letterDate ?? back, arrived), calendar)
        let toArrival = Self.weeks(from: first, to: arrived, calendar)
        let toEnd = Self.weeks(from: first, to: max(self.end ?? arrived, arrived), calendar)
        let count = toEnd <= Self.maxWeeks ? toEnd : max(toArrival + 1, 4)
        days = (0..<(count * 7)).compactMap { calendar.date(byAdding: .day, value: $0, to: first) }
    }

    private static func monday(of day: Date, _ calendar: Calendar) -> Date {
        let weekday = calendar.component(.weekday, from: day)
        return calendar.date(byAdding: .day, value: -((weekday + 5) % 7), to: day) ?? day
    }

    private static func weeks(from first: Date, to day: Date, _ calendar: Calendar) -> Int {
        (calendar.dateComponents([.day], from: first, to: day).day ?? 0) / 7 + 1
    }

    var weeks: Int { days.count / 7 }

    func week(_ index: Int) -> [Date] { Array(days[(index * 7)..<(index * 7 + 7)]) }

    /// Ankommen kann ein Brief nur zwischen dem Briefdatum und heute.
    func isSelectable(_ day: Date) -> Bool { day <= today && day >= (letterDate ?? .distantPast) }

    /// Die Tage der laufenden Frist: ab dem Tag nach der Ankunft, solange sie nicht angegeben ist, ab dem Briefdatum, bis zum Ende.
    func isInPeriod(_ day: Date) -> Bool {
        guard let end, let start = arrived ?? letterDate else { return false }
        return day > start && day <= end
    }

    /// Erste und letzte Spalte (0 bis 6) des gelben Strichs in dieser Woche.
    func band(inWeek index: Int) -> ClosedRange<Int>? {
        let columns = week(index).enumerated().filter { isInPeriod($0.element) }.map(\.offset)
        guard let first = columns.first, let last = columns.last else { return nil }
        return first...last
    }
}
