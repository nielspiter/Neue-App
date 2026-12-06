import XCTest
import SwiftUI
import PhotoCore
@testable import GainPlate

/// D195 (GP-0020): Wochenleiste Stufe 2 – Montag zuerst, deutsche Kürzel, Punkte für Tage mit Einträgen, gerundete Zahlen.
@MainActor
final class Z2WeekStripTests: XCTestCase {
    private func calendar(_ id: String) -> Calendar {
        var c = Locale(identifier: id).calendar
        c.timeZone = TimeZone(identifier: "UTC") ?? .current
        return c
    }

    private func date(_ y: Int, _ m: Int, _ d: Int, calendar: Calendar) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: 12)) ?? Date()
    }

    private func meal(at when: Date) -> Meal {
        let item = MealItem(name: "Reis", grams: 200, kcal: 400, protein: 20, carbs: 60, fat: 8)
        return Meal(date: when, name: "Reis", kcal: 400, protein: 20, carbs: 60, fat: 8, confidence: "high",
                    items: [item], origin: .own)
    }

    func testStage2StartsOnMondayEvenWhenDeviceCalendarStartsOnSunday() {
        let us = calendar("en_US")
        XCTAssertEqual(us.firstWeekday, 1)
        // Samstag 5.12.2026
        let days = NewTodayWeek.stripDays(containing: date(2026, 12, 5, calendar: us), stage2: true, calendar: us)
        XCTAssertEqual(days.count, 7)
        let m = NewTodayWeek.mondayFirst(us)
        XCTAssertEqual(m.component(.weekday, from: days[0]), 2)
        XCTAssertEqual(m.component(.weekday, from: days[6]), 1)
        XCTAssertEqual(m.component(.day, from: days[0]), 30)
    }

    func testStage1KeepsDeviceWeekStart() {
        let us = calendar("en_US")
        let days = NewTodayWeek.stripDays(containing: date(2026, 12, 5, calendar: us), stage2: false, calendar: us)
        XCTAssertEqual(us.component(.weekday, from: days[0]), 1)
    }

    func testStage2MondayOnGermanCalendarAndSundayInclusion() {
        let de = calendar("de_DE")
        // Sonntag 6.12.2026 gehört noch zur Woche ab Montag 30.11.
        let days = NewTodayWeek.stripDays(containing: date(2026, 12, 6, calendar: de), stage2: true, calendar: de)
        XCTAssertEqual(de.component(.day, from: days[0]), 30)
        XCTAssertEqual(de.component(.day, from: days[6]), 6)
    }

    func testGermanWeekdayLabels() {
        let de = calendar("de_DE")
        let days = NewTodayWeek.stripDays(containing: date(2026, 12, 2, calendar: de), stage2: true, calendar: de)
        XCTAssertEqual(days.map { NewTodayWeek.weekdayLabel($0, calendar: de) },
                       ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"])
    }

    func testEnglishWeekdayLabels() {
        let en = calendar("en_US")
        let days = NewTodayWeek.stripDays(containing: date(2026, 12, 2, calendar: en), stage2: true, calendar: en)
        XCTAssertEqual(days.map { NewTodayWeek.weekdayLabel($0, calendar: en) },
                       ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"])
    }

    func testEntryDotsOnlyForDaysWithEntries() {
        let de = calendar("de_DE")
        let days = NewTodayWeek.stripDays(containing: date(2026, 12, 2, calendar: de), stage2: true, calendar: de)
        let meals = [meal(at: date(2026, 12, 1, calendar: de)), meal(at: date(2026, 12, 6, calendar: de))]
        XCTAssertEqual(NewTodayWeek.entryDots(for: days, meals: meals, calendar: de),
                       [false, true, false, false, false, false, true])
        XCTAssertEqual(NewTodayWeek.entryDots(for: days, meals: [], calendar: de), Array(repeating: false, count: 7))
    }

    func testGoalProgressStaysAvailableForRing() {
        let de = calendar("de_DE")
        let day = date(2026, 12, 1, calendar: de)
        XCTAssertEqual(NewTodayWeek.progress(day, plan: nil, meals: [], calendar: de), 0)
    }

    func testRoundedNumbersOnlyInStage2() {
        XCTAssertEqual(SurfaceStyle.stage1.numberDesign, .default)
        XCTAssertEqual(SurfaceStyle.stage2.numberDesign, .rounded)
    }
}
