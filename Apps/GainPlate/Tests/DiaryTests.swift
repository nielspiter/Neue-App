import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Tagebuch (Stufe 1E): Zeitleiste nach Stunden, „Zu gestern?“ nach Mitternacht, Tag als Summe eintragen.
final class DiaryTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        c.firstWeekday = 2
        return c
    }

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 0, _ min: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min)) ?? .distantPast
    }

    private func plan(ed: String) -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 25
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year), "height": "180",
            "weight": "65", "target": "75", "edHistory": ed
        ]))
    }

    // MARK: Zeitleiste

    func testHourBucketsKeepOrderAndGroupByHour() {
        let dates = [date(2026, 12, 2, 8, 5), date(2026, 12, 2, 8, 50), date(2026, 12, 2, 13, 0), date(2026, 12, 2, 1, 30)]
        let buckets = DiaryTimeline.buckets(dates: dates, calendar: calendar)
        XCTAssertEqual(buckets[8], [0, 1])
        XCTAssertEqual(buckets[13], [2])
        XCTAssertEqual(buckets[1], [3])
        XCTAssertNil(buckets[9])
    }

    func testHoursShowRangeAndEveryHourWithEntries() {
        let range = DiaryTimeline.clampedRange(start: 6, end: 23)
        XCTAssertEqual(range, 6...23)
        let hours = DiaryTimeline.hours(range: range, entryHours: [1, 8, 8])
        XCTAssertEqual(hours.first, 1)
        XCTAssertEqual(hours.count, 19)
        XCTAssertEqual(hours.last, 23)
        // Vertauschte oder zu große Werte werden repariert.
        XCTAssertEqual(DiaryTimeline.clampedRange(start: 22, end: 7), 7...22)
        XCTAssertEqual(DiaryTimeline.clampedRange(start: -3, end: 40), 0...23)
    }

    func testPlusOfAnHourGivesThatHourOnTheDay() {
        let target = DiaryTimeline.date(on: date(2026, 12, 2, 17, 40), hour: 9, calendar: calendar)
        XCTAssertEqual(target, date(2026, 12, 2, 9, 0))
    }

    func testRestWithoutNegativeNumbers() {
        XCTAssertEqual(DiaryTimeline.rest(target: 2800, total: 2000, noNegative: true), 800)
        XCTAssertEqual(DiaryTimeline.rest(target: 2800, total: 3000, noNegative: true), 0)
        XCTAssertEqual(DiaryTimeline.rest(target: 2800, total: 3000, noNegative: false), -200)
    }

    // MARK: Tagesleiste

    func testWeekRunsMondayToSundayAndNeverPastToday() {
        let week = DiaryWeek.days(containing: date(2026, 12, 2, 15), calendar: calendar)
        XCTAssertEqual(week.count, 7)
        XCTAssertEqual(week.first, date(2026, 11, 30))
        XCTAssertEqual(week.last, date(2026, 12, 6))
        let now = date(2026, 12, 2, 10)
        XCTAssertEqual(DiaryWeek.shift(date(2026, 11, 30), weeks: 1, now: now, calendar: calendar), date(2026, 12, 2))
        XCTAssertEqual(DiaryWeek.shift(date(2026, 12, 2), weeks: -1, now: now, calendar: calendar), date(2026, 11, 25))
        XCTAssertEqual(DiaryWeek.fillShare(total: 3500, target: 2800), 1)
        XCTAssertEqual(DiaryWeek.fillShare(total: 1400, target: 2800), 0.5, accuracy: 0.001)
        XCTAssertEqual(DiaryWeek.fillShare(total: 1400, target: 0), 0)
    }

    // MARK: Verschieben

    func testAfterMidnightMovesToEndOfYesterday() {
        XCTAssertTrue(DiaryMove.suggestsYesterday(date(2026, 12, 2, 0, 30), calendar: calendar))
        XCTAssertTrue(DiaryMove.suggestsYesterday(date(2026, 12, 2, 2, 59), calendar: calendar))
        XCTAssertFalse(DiaryMove.suggestsYesterday(date(2026, 12, 2, 3, 0), calendar: calendar))
        XCTAssertFalse(DiaryMove.suggestsYesterday(date(2026, 12, 2, 23, 0), calendar: calendar))
        let moved = DiaryMove.toYesterday(date(2026, 12, 2, 1, 15), calendar: calendar)
        XCTAssertEqual(moved, date(2026, 12, 1, 23, 59))
        XCTAssertFalse(calendar.isDate(moved, inSameDayAs: date(2026, 12, 2)))
    }

    // MARK: Tag als Summe

    func testDaySummaryEntryFlags() {
        let day = date(2026, 11, 28, 18)
        let normal = DaySummaryEntry(day: day, kcal: 2400, protein: 110)
        XCTAssertTrue(normal.isValid)
        XCTAssertTrue(normal.completeMark)
        let meal = normal.makeMeal(calendar: calendar)
        XCTAssertTrue(meal.isDaySummary)
        XCTAssertFalse(meal.isFastingDay)
        XCTAssertEqual(meal.origin, .own)
        XCTAssertFalse(meal.isEstimate)
        XCTAssertEqual(meal.kcal, 2400)
        XCTAssertEqual(meal.protein, 110)
        XCTAssertEqual(meal.date, date(2026, 11, 28, 12))

        // Fastentag: auch mit 0 kcal speicherbar und vollständig (zählt im Abgleich als bekannter niedriger Tag).
        let fasting = DaySummaryEntry(day: day, kcal: 0, fasting: true)
        XCTAssertTrue(fasting.isValid)
        XCTAssertTrue(fasting.completeMark)
        XCTAssertTrue(fasting.makeMeal(calendar: calendar).isFastingDay)

        // Unvollständig: zählt im Abgleich nicht. Ohne Zahl und ohne Fastentag nicht speicherbar.
        let incomplete = DaySummaryEntry(day: day, kcal: 900, incomplete: true)
        XCTAssertFalse(incomplete.completeMark)
        XCTAssertFalse(DaySummaryEntry(day: day, kcal: 0).isValid)
        XCTAssertFalse(DaySummaryEntry(day: day, kcal: -5, fasting: true).isValid)
    }

    func testSummaryDaysInWeeklyCheck() {
        let defaults = UserDefaults(suiteName: "DiaryTests-\(UUID().uuidString)") ?? .standard
        let fastingDay = date(2026, 11, 26, 12)
        let incompleteDay = date(2026, 11, 27, 12)
        DayCompleteness.mark(fastingDay, complete: DaySummaryEntry(day: fastingDay, kcal: 0, fasting: true).completeMark,
                             defaults: defaults, calendar: calendar)
        DayCompleteness.mark(incompleteDay, complete: DaySummaryEntry(day: incompleteDay, kcal: 800, incomplete: true).completeMark,
                             defaults: defaults, calendar: calendar)
        let marks = DayCompleteness.load(defaults: defaults)
        let excluded = DayCompleteness.incompleteDays(marks)
        // Beide Tage sind eingetragen; nur der unvollständige fällt aus dem Abgleich.
        let logged = WeeklyCheck.loggedDays([fastingDay, incompleteDay], from: date(2026, 11, 25), to: date(2026, 11, 29),
                                            excluding: excluded, calendar: calendar)
        XCTAssertEqual(logged, 1)
        // Schon beantwortet: „War gestern vollständig?“ fragt nicht noch einmal.
        XCTAssertNil(DayCompleteness.dayToAsk(meals: [(date: fastingDay, kcal: 0)], target: { _ in 2800 }, marks: marks,
                                              protected: false, now: date(2026, 11, 27, 9), calendar: calendar))
    }

    func testFastingOptionHiddenWithEatingDisorderHistory() {
        XCTAssertTrue(DaySummaryEntry.offersFasting(plan: plan(ed: "no")))
        XCTAssertFalse(DaySummaryEntry.offersFasting(plan: plan(ed: "yes")))
        XCTAssertTrue(DaySummaryEntry.offersFasting(plan: nil))
    }

    func testDaySummariesNeverShowAsFrequentMeals() {
        let now = Date()
        let summaries = (1...3).map { offset -> Meal in
            let meal = DaySummaryEntry(day: now.addingTimeInterval(Double(-offset) * 86_400), kcal: 2000).makeMeal()
            return meal
        }
        XCTAssertTrue(summaries.frequent.isEmpty)
    }
}
