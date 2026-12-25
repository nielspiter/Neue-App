import XCTest
import PhotoCore
@testable import GainPlate

/// Pakete P4 und P5 der neuen Oberfläche: Wochenleiste, Tageswechsel und die fünf Wege des Blatts „Eintragen“.
@MainActor
final class NewSurfaceP4P5Tests: XCTestCase {
    private func calendar(_ id: String) -> Calendar {
        var c = Locale(identifier: id).calendar
        c.timeZone = TimeZone(identifier: "UTC") ?? .current
        return c
    }

    private func date(_ y: Int, _ m: Int, _ d: Int, hour: Int = 12, calendar: Calendar) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: hour)) ?? Date()
    }

    private func meal(at when: Date) -> Meal {
        let item = MealItem(name: "Reis", grams: 200, kcal: 400, protein: 20, carbs: 60, fat: 8)
        return Meal(date: when, name: "Reis", kcal: 400, protein: 20, carbs: 60, fat: 8, confidence: "high",
                    items: [item], origin: .own)
    }

    func testWeekHasSevenDaysAndContainsToday() {
        let cal = calendar("de_DE")
        let now = date(2026, 12, 5, calendar: cal)
        let days = NewTodayWeek.days(containing: now, calendar: cal)
        XCTAssertEqual(days.count, 7)
        XCTAssertTrue(days.contains { cal.isDate($0, inSameDayAs: now) })
        for i in 1..<7 {
            XCTAssertEqual(cal.dateComponents([.day], from: days[i - 1], to: days[i]).day, 1)
        }
    }

    func testWeekStartsOnLocaleFirstWeekday() {
        let de = calendar("de_DE")
        let us = calendar("en_US")
        // 5.12.2026 ist ein Samstag.
        let deDays = NewTodayWeek.days(containing: date(2026, 12, 5, calendar: de), calendar: de)
        XCTAssertEqual(de.component(.weekday, from: deDays[0]), 2)
        XCTAssertEqual(de.component(.day, from: deDays[0]), 30)
        let usDays = NewTodayWeek.days(containing: date(2026, 12, 5, calendar: us), calendar: us)
        XCTAssertEqual(us.component(.weekday, from: usDays[0]), 1)
        XCTAssertEqual(us.component(.day, from: usDays[0]), 29)
    }

    func testHasEntriesMarksOnlyDaysWithMeals() {
        let cal = calendar("de_DE")
        let monday = date(2026, 11, 30, calendar: cal)
        let meals = [meal(at: monday)]
        XCTAssertTrue(NewTodayWeek.hasEntries(monday, meals: meals, calendar: cal))
        XCTAssertFalse(NewTodayWeek.hasEntries(date(2026, 12, 1, calendar: cal), meals: meals, calendar: cal))
    }

    func testChosenDaySwitchesSummary() {
        let cal = calendar("de_DE")
        let today = date(2026, 12, 5, calendar: cal)
        let monday = date(2026, 11, 30, calendar: cal)
        let meals = [meal(at: monday), meal(at: monday)]
        XCTAssertEqual(NewTodayWeek.chosenDay(nil, today: today, calendar: cal), cal.startOfDay(for: today))
        let chosen = NewTodayWeek.chosenDay(monday, today: today, calendar: cal)
        XCTAssertEqual(chosen, cal.startOfDay(for: monday))
        let todaySummary = NewTodaySummary.make(plan: nil, meals: meals, day: today, calendar: cal)
        let mondaySummary = NewTodaySummary.make(plan: nil, meals: meals, day: chosen, calendar: cal)
        XCTAssertEqual(todaySummary.mealCount, 0)
        XCTAssertEqual(mondaySummary.mealCount, 2)
        XCTAssertEqual(mondaySummary.eaten.kcal, 800, accuracy: 0.001)
    }

    func testEntryChoiceOrderAndMapping() {
        XCTAssertEqual(NewEntryChoice.allCases, [.photo, .barcode, .search, .saved, .training, .weight])
        XCTAssertEqual(NewEntryChoice.photo.action, .scan)
        XCTAssertEqual(NewEntryChoice.barcode.action, .quickAdd(.barcode))
        XCTAssertEqual(NewEntryChoice.search.action, .quickAdd(.search))
        XCTAssertEqual(NewEntryChoice.training.action, .exercise)
        XCTAssertEqual(NewEntryChoice.weight.action, .weight)
        XCTAssertEqual(NewEntryChoice.barcode.quickAddStart, .barcode)
        XCTAssertEqual(NewEntryChoice.search.quickAddStart, .search)
        XCTAssertNil(NewEntryChoice.photo.quickAddStart)
    }

    func testEntryChoiceProtectionHidesTrainingAndWeight() {
        XCTAssertEqual(NewEntryChoice.visible(exerciseOffered: true, weightOffered: true), NewEntryChoice.allCases)
        XCTAssertEqual(NewEntryChoice.visible(exerciseOffered: false, weightOffered: false), [.photo, .barcode, .search, .saved])
    }
}
