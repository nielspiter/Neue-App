import XCTest
import SwiftUI
import PhotoCore
@testable import GainPlate

/// DA-Z2-0008: Randfälle der Wochenleiste (`NewTodayWeek`): Jahreswechsel, Sommerzeit in Europe/Berlin, erster Wochentag
/// 1 gegen 2, deutsche und englische Kürzel. Alle Kalender mit festem Zeitraum (Europe/Berlin), nicht dem des Geräts.
@MainActor
final class Z2RandfallWeekStripTests: XCTestCase {
    private let berlin = TimeZone(identifier: "Europe/Berlin")!

    private func calendar(locale: String, firstWeekday: Int) -> Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = berlin
        c.locale = Locale(identifier: locale)
        c.firstWeekday = firstWeekday
        c.minimumDaysInFirstWeek = 1
        return c
    }

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12, _ min: Int = 0, calendar: Calendar) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min)) ?? Date()
    }

    /// „2026-12-28“ je Tag, in der Zeitzone des Kalenders.
    private func ymd(_ days: [Date], _ calendar: Calendar) -> [String] {
        days.map {
            let c = calendar.dateComponents([.year, .month, .day], from: $0)
            return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
        }
    }

    private func assertMidnightAndConsecutive(_ days: [Date], _ calendar: Calendar, file: StaticString = #filePath,
                                              line: UInt = #line) {
        XCTAssertEqual(days.count, 7, file: file, line: line)
        for day in days {
            XCTAssertEqual(day, calendar.startOfDay(for: day), "Tagesbeginn", file: file, line: line)
        }
        for index in 1..<days.count {
            XCTAssertEqual(calendar.dateComponents([.day], from: days[index - 1], to: days[index]).day, 1,
                           file: file, line: line)
        }
    }

    private func meal(at when: Date) -> Meal {
        let item = MealItem(name: "Reis", grams: 200, kcal: 400, protein: 20, carbs: 60, fat: 8)
        return Meal(date: when, name: "Reis", kcal: 400, protein: 20, carbs: 60, fat: 8, confidence: "high",
                    items: [item], origin: .own)
    }

    // MARK: Jahreswechsel

    func testYearChangeMondayFirstFromBothWeekStarts() {
        // Donnerstag 31.12.2026: Woche Mo 28.12. bis So 3.1.2027, egal ob das Gerät mit Sonntag oder Montag beginnt.
        let expected = ["2026-12-28", "2026-12-29", "2026-12-30", "2026-12-31", "2027-01-01", "2027-01-02", "2027-01-03"]
        for firstWeekday in [1, 2] {
            let c = calendar(locale: "de_DE", firstWeekday: firstWeekday)
            let days = NewTodayWeek.stripDays(containing: date(2026, 12, 31, calendar: c), stage2: true, calendar: c)
            XCTAssertEqual(ymd(days, c), expected, "firstWeekday \(firstWeekday)")
            assertMidnightAndConsecutive(days, c)
        }
    }

    func testYearChangeSameWeekFromNewYearsDayAndFromMonday() {
        let c = calendar(locale: "de_DE", firstWeekday: 2)
        let a = NewTodayWeek.stripDays(containing: date(2027, 1, 1, calendar: c), stage2: true, calendar: c)
        let b = NewTodayWeek.stripDays(containing: date(2026, 12, 28, 0, 0, calendar: c), stage2: true, calendar: c)
        let last = NewTodayWeek.stripDays(containing: date(2027, 1, 3, 23, 59, calendar: c), stage2: true, calendar: c)
        XCTAssertEqual(a, b)
        XCTAssertEqual(a, last)
        XCTAssertEqual(ymd(a, c).first, "2026-12-28")
        XCTAssertEqual(ymd(a, c).last, "2027-01-03")
    }

    func testYearChangeStage1KeepsDeviceWeekStart() {
        let sundayFirst = calendar(locale: "en_US", firstWeekday: 1)
        let days = NewTodayWeek.stripDays(containing: date(2026, 12, 31, calendar: sundayFirst), stage2: false,
                                          calendar: sundayFirst)
        XCTAssertEqual(ymd(days, sundayFirst),
                       ["2026-12-27", "2026-12-28", "2026-12-29", "2026-12-30", "2026-12-31", "2027-01-01", "2027-01-02"])
        let mondayFirst = calendar(locale: "de_DE", firstWeekday: 2)
        let monday = NewTodayWeek.stripDays(containing: date(2026, 12, 31, calendar: mondayFirst), stage2: false,
                                            calendar: mondayFirst)
        XCTAssertEqual(ymd(monday, mondayFirst).first, "2026-12-28")
    }

    func testYearChangeWhenWeekEndsExactlyOnDecember31() {
        // Sonntag 31.12.2023 ist der letzte Tag der Woche Mo 25.12. bis So 31.12.
        let c = calendar(locale: "de_DE", firstWeekday: 2)
        let days = NewTodayWeek.stripDays(containing: date(2023, 12, 31, 23, 30, calendar: c), stage2: true, calendar: c)
        XCTAssertEqual(ymd(days, c).first, "2023-12-25")
        XCTAssertEqual(ymd(days, c).last, "2023-12-31")
        // Montag 1.1.2024 beginnt die nächste Woche.
        let next = NewTodayWeek.stripDays(containing: date(2024, 1, 1, 0, 5, calendar: c), stage2: true, calendar: c)
        XCTAssertEqual(ymd(next, c).first, "2024-01-01")
    }

    func testYearChangeLabelsAndDotsAcrossNewYear() {
        let c = calendar(locale: "de_DE", firstWeekday: 2)
        let days = NewTodayWeek.stripDays(containing: date(2026, 12, 31, calendar: c), stage2: true, calendar: c)
        XCTAssertEqual(days.map { NewTodayWeek.weekdayLabel($0, calendar: c) },
                       ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"])
        let meals = [meal(at: date(2026, 12, 31, 23, 59, calendar: c)), meal(at: date(2027, 1, 1, 0, 0, calendar: c))]
        XCTAssertEqual(NewTodayWeek.entryDots(for: days, meals: meals, calendar: c),
                       [false, false, false, true, true, false, false])
    }

    // MARK: Sommerzeit (Europe/Berlin)

    func testSpringDstWeekHasSevenDistinctMidnights() {
        // Sommerzeit beginnt So 29.3.2026 (23-Stunden-Tag).
        let c = calendar(locale: "de_DE", firstWeekday: 2)
        let days = NewTodayWeek.stripDays(containing: date(2026, 3, 26, calendar: c), stage2: true, calendar: c)
        XCTAssertEqual(ymd(days, c),
                       ["2026-03-23", "2026-03-24", "2026-03-25", "2026-03-26", "2026-03-27", "2026-03-28", "2026-03-29"])
        assertMidnightAndConsecutive(days, c)
        XCTAssertEqual(Set(days).count, 7)
        XCTAssertEqual(days[6].timeIntervalSince(days[5]), 24 * 3600, accuracy: 0.5)
        let next = NewTodayWeek.stripDays(containing: date(2026, 3, 30, calendar: c), stage2: true, calendar: c)
        XCTAssertEqual(next[0].timeIntervalSince(days[6]), 23 * 3600, accuracy: 0.5, "der 29.3. hat 23 Stunden")
    }

    func testSpringDstSundayFirstWeekStartsOnTheShortDay() {
        let c = calendar(locale: "en_US", firstWeekday: 1)
        let days = NewTodayWeek.stripDays(containing: date(2026, 3, 29, 3, 30, calendar: c), stage2: false, calendar: c)
        XCTAssertEqual(ymd(days, c).first, "2026-03-29")
        XCTAssertEqual(ymd(days, c).last, "2026-04-04")
        assertMidnightAndConsecutive(days, c)
        XCTAssertEqual(days[1].timeIntervalSince(days[0]), 23 * 3600, accuracy: 0.5)
    }

    func testAutumnDstWeekHasSevenDistinctMidnights() {
        // Winterzeit beginnt So 25.10.2026 (25-Stunden-Tag).
        let c = calendar(locale: "de_DE", firstWeekday: 2)
        let days = NewTodayWeek.stripDays(containing: date(2026, 10, 21, calendar: c), stage2: true, calendar: c)
        XCTAssertEqual(ymd(days, c),
                       ["2026-10-19", "2026-10-20", "2026-10-21", "2026-10-22", "2026-10-23", "2026-10-24", "2026-10-25"])
        assertMidnightAndConsecutive(days, c)
        XCTAssertEqual(Set(days).count, 7)
        XCTAssertEqual(days[6].timeIntervalSince(days[5]), 24 * 3600, accuracy: 0.5)
        let after = NewTodayWeek.stripDays(containing: date(2026, 10, 26, calendar: c), stage2: true, calendar: c)
        XCTAssertEqual(after[0].timeIntervalSince(days[6]), 25 * 3600, accuracy: 0.5)
    }

    func testAutumnDstSundayFirstWeekStartsOnTheLongDay() {
        let c = calendar(locale: "en_US", firstWeekday: 1)
        let days = NewTodayWeek.stripDays(containing: date(2026, 10, 28, calendar: c), stage2: false, calendar: c)
        XCTAssertEqual(ymd(days, c).first, "2026-10-25")
        XCTAssertEqual(ymd(days, c).last, "2026-10-31")
        assertMidnightAndConsecutive(days, c)
        XCTAssertEqual(days[1].timeIntervalSince(days[0]), 25 * 3600, accuracy: 0.5)
    }

    func testDstChangeDayStaysSameWeekFromEarlyAndLateHours() {
        let c = calendar(locale: "de_DE", firstWeekday: 2)
        let early = NewTodayWeek.stripDays(containing: date(2026, 3, 29, 0, 30, calendar: c), stage2: true, calendar: c)
        let late = NewTodayWeek.stripDays(containing: date(2026, 3, 29, 23, 59, calendar: c), stage2: true, calendar: c)
        XCTAssertEqual(early, late)
        XCTAssertEqual(ymd(early, c).first, "2026-03-23")
        let earlyAutumn = NewTodayWeek.stripDays(containing: date(2026, 10, 25, 0, 30, calendar: c), stage2: true, calendar: c)
        let lateAutumn = NewTodayWeek.stripDays(containing: date(2026, 10, 25, 23, 59, calendar: c), stage2: true, calendar: c)
        XCTAssertEqual(earlyAutumn, lateAutumn)
        XCTAssertEqual(ymd(earlyAutumn, c).first, "2026-10-19")
    }

    func testEntryDotsOnDstChangeDays() {
        let c = calendar(locale: "de_DE", firstWeekday: 2)
        let spring = NewTodayWeek.stripDays(containing: date(2026, 3, 29, calendar: c), stage2: true, calendar: c)
        // 23:30 am Samstag zählt zum Samstag, 0:30 und 23:30 am Sonntag zum Sonntag.
        let springMeals = [meal(at: date(2026, 3, 28, 23, 30, calendar: c)), meal(at: date(2026, 3, 29, 0, 30, calendar: c)),
                           meal(at: date(2026, 3, 29, 23, 30, calendar: c))]
        XCTAssertEqual(NewTodayWeek.entryDots(for: spring, meals: springMeals, calendar: c),
                       [false, false, false, false, false, true, true])
        XCTAssertEqual(NewTodayWeek.entryDots(for: spring, meals: [springMeals[2]], calendar: c),
                       [false, false, false, false, false, false, true])

        let autumn = NewTodayWeek.stripDays(containing: date(2026, 10, 25, calendar: c), stage2: true, calendar: c)
        // Die Stunde 2:00 bis 3:00 gibt es zweimal; beide Zeitpunkte liegen am Sonntag.
        let first = Date(timeIntervalSince1970: autumn[6].timeIntervalSince1970 + 2.5 * 3600)
        let second = Date(timeIntervalSince1970: autumn[6].timeIntervalSince1970 + 3.5 * 3600)
        XCTAssertEqual(NewTodayWeek.entryDots(for: autumn, meals: [meal(at: first), meal(at: second)], calendar: c),
                       [false, false, false, false, false, false, true])
        let nextMonday = date(2026, 10, 26, 0, 0, calendar: c)
        XCTAssertEqual(NewTodayWeek.entryDots(for: autumn, meals: [meal(at: nextMonday)], calendar: c),
                       Array(repeating: false, count: 7))
    }

    // MARK: Erster Wochentag und Sprache

    func testStage2IgnoresFirstWeekdayButStage1FollowsIt() {
        let sunday = calendar(locale: "de_DE", firstWeekday: 1)
        let monday = calendar(locale: "de_DE", firstWeekday: 2)
        let day = date(2026, 12, 2, calendar: sunday)
        let s2a = NewTodayWeek.stripDays(containing: day, stage2: true, calendar: sunday)
        let s2b = NewTodayWeek.stripDays(containing: day, stage2: true, calendar: monday)
        XCTAssertEqual(s2a, s2b)
        let s1a = NewTodayWeek.stripDays(containing: day, stage2: false, calendar: sunday)
        let s1b = NewTodayWeek.stripDays(containing: day, stage2: false, calendar: monday)
        XCTAssertNotEqual(s1a, s1b)
        XCTAssertEqual(ymd(s1a, sunday).first, "2026-11-29")
        XCTAssertEqual(ymd(s1b, monday).first, "2026-11-30")
    }

    func testMondayFirstDoesNotChangeTheOriginalCalendar() {
        let c = calendar(locale: "en_US", firstWeekday: 1)
        let m = NewTodayWeek.mondayFirst(c)
        XCTAssertEqual(m.firstWeekday, 2)
        XCTAssertEqual(m.minimumDaysInFirstWeek, 4)
        XCTAssertEqual(c.firstWeekday, 1)
        XCTAssertEqual(m.timeZone, berlin)
        XCTAssertEqual(m.locale?.identifier, "en_US")
    }

    func testLabelsOverYearChangeInGermanAndEnglishWithBothWeekStarts() {
        for firstWeekday in [1, 2] {
            let de = calendar(locale: "de_DE", firstWeekday: firstWeekday)
            let en = calendar(locale: "en_US", firstWeekday: firstWeekday)
            let day = date(2026, 12, 31, calendar: de)
            XCTAssertEqual(NewTodayWeek.stripDays(containing: day, stage2: true, calendar: de)
                .map { NewTodayWeek.weekdayLabel($0, calendar: de) }, ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"])
            XCTAssertEqual(NewTodayWeek.stripDays(containing: day, stage2: true, calendar: en)
                .map { NewTodayWeek.weekdayLabel($0, calendar: en) },
                           ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"])
        }
    }

    func testLabelsForSundayFirstStage1Order() {
        let de = calendar(locale: "de_DE", firstWeekday: 1)
        let days = NewTodayWeek.stripDays(containing: date(2026, 12, 2, calendar: de), stage2: false, calendar: de)
        XCTAssertEqual(days.map { NewTodayWeek.weekdayLabel($0, calendar: de) },
                       ["So", "Mo", "Di", "Mi", "Do", "Fr", "Sa"])
    }

    func testLabelNeverContainsDotOrSpace() {
        let de = calendar(locale: "de_DE", firstWeekday: 2)
        let days = NewTodayWeek.stripDays(containing: date(2026, 12, 2, calendar: de), stage2: true, calendar: de)
        for day in days {
            let label = NewTodayWeek.weekdayLabel(day, calendar: de)
            XCTAssertFalse(label.isEmpty)
            XCTAssertFalse(label.contains("."))
            XCTAssertFalse(label.contains(" "))
        }
    }

    func testEntryDotsEmptyDaysAndNoDuplicates() {
        let c = calendar(locale: "de_DE", firstWeekday: 2)
        XCTAssertEqual(NewTodayWeek.entryDots(for: [], meals: [meal(at: date(2026, 12, 2, calendar: c))], calendar: c), [])
        let days = NewTodayWeek.stripDays(containing: date(2026, 12, 2, calendar: c), stage2: true, calendar: c)
        let twice = [meal(at: date(2026, 12, 2, 8, calendar: c)), meal(at: date(2026, 12, 2, 20, calendar: c))]
        XCTAssertEqual(NewTodayWeek.entryDots(for: days, meals: twice, calendar: c),
                       [false, false, true, false, false, false, false])
    }
}
