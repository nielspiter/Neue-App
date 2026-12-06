import XCTest
@testable import GainPlate

/// GP-0021 (D196): Tests für `DaysWithEntries` („Tage mit Einträgen: 5 von 7“ statt Serie). Ohne Oberfläche und ohne Netz.
final class Z2CoverageDaysWithEntriesTests: XCTestCase {
    private var calendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        return cal
    }

    /// Mittwoch, 2. Dezember 2026, 15:00 UTC.
    private var now: Date { Date(timeIntervalSince1970: 1_796_223_600) }

    private func day(_ back: Int, hour: Int = 9) -> Date {
        let start = calendar.startOfDay(for: now)
        let d = calendar.date(byAdding: .day, value: -back, to: start)!
        return calendar.date(byAdding: .hour, value: hour, to: d)!
    }

    func testNoEntriesIsZero() {
        XCTAssertEqual(DaysWithEntries.count(dates: [], now: now, calendar: calendar), 0)
    }

    func testCountsDistinctDaysNotEntries() {
        let dates = [day(0, hour: 8), day(0, hour: 12), day(0, hour: 19), day(1)]
        XCTAssertEqual(DaysWithEntries.count(dates: dates, now: now, calendar: calendar), 2)
    }

    func testFiveOfSevenWithGaps() {
        let dates = [day(0), day(1), day(3), day(4), day(6)]
        XCTAssertEqual(DaysWithEntries.count(dates: dates, now: now, calendar: calendar), 5)
    }

    func testSkippedDayDoesNotResetToZero() {
        // Heute und gestern leer: die Tage davor zählen weiter (anders als eine Serie).
        let dates = [day(2), day(3), day(4)]
        XCTAssertEqual(DaysWithEntries.count(dates: dates, now: now, calendar: calendar), 3)
    }

    func testWindowIsExactlySevenDaysIncludingToday() {
        XCTAssertEqual(DaysWithEntries.count(dates: [day(6, hour: 0)], now: now, calendar: calendar), 1)
        XCTAssertEqual(DaysWithEntries.count(dates: [day(7, hour: 23)], now: now, calendar: calendar), 0)
    }

    func testAllSevenDaysIsSeven() {
        let dates = (0..<7).map { day($0) }
        XCTAssertEqual(DaysWithEntries.count(dates: dates, now: now, calendar: calendar), 7)
    }

    func testFutureEntriesDoNotCount() {
        let future = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now))!
        XCTAssertEqual(DaysWithEntries.count(dates: [future, day(0)], now: now, calendar: calendar), 1)
    }

    func testLateNightEntryBelongsToItsOwnDay() {
        let late = calendar.date(byAdding: .minute, value: 23 * 60 + 59, to: calendar.startOfDay(for: now))!
        XCTAssertEqual(DaysWithEntries.count(dates: [late], now: now, calendar: calendar), 1)
    }

    // MARK: Schutz

    func testShownWithoutProtection() {
        let value = DaysWithEntries.shown(dates: [day(0), day(2)], plan: nil, gate: GateState(), now: now, calendar: calendar)
        XCTAssertEqual(value, 2)
    }

    func testHiddenInProtectionCase() {
        let value = DaysWithEntries.shown(dates: [day(0)], plan: nil, gate: GateState(protection: true),
                                          now: now, calendar: calendar)
        XCTAssertNil(value)
    }

    func testHiddenDuringPause() {
        let value = DaysWithEntries.shown(dates: [day(0)], plan: nil, gate: GateState(paused: true),
                                          now: now, calendar: calendar)
        XCTAssertNil(value)
    }

    func testSummaryCarriesCountAndHidesInProtection() {
        let meal = Meal(date: day(0), name: "Test", kcal: 500, protein: 20, carbs: 50, fat: 10)
        let normal = NewProgressSummary.make(plan: nil, weights: [], meals: [meal], gate: GateState(), now: now, calendar: calendar)
        XCTAssertEqual(normal.recentEntryDays, 1)
        let protected = NewProgressSummary.make(plan: nil, weights: [], meals: [meal], gate: GateState(protection: true),
                                                now: now, calendar: calendar)
        XCTAssertNil(protected.recentEntryDays)
    }
}
