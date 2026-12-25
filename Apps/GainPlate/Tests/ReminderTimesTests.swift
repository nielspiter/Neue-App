import XCTest
@testable import GainPlate

/// Eigene Uhrzeiten und Pause der Erinnerungen (Soll G-A20).
final class ReminderTimesTests: XCTestCase {
    private let suite = "ReminderTimesTests"
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    func testFactoryTimesStayAsBefore() {
        XCTAssertEqual(ReminderTimes.lunch(defaults), 13 * 60)
        XCTAssertEqual(ReminderTimes.dinner(defaults), 19 * 60 + 30)
        XCTAssertEqual(ReminderTimes.weighDay(defaults), 2)
        XCTAssertEqual(ReminderTimes.weighHour(defaults), 8)
        XCTAssertFalse(ReminderTimes.isPaused(defaults))
    }

    func testOwnTimesAreKeptAndBadValuesFallBack() {
        ReminderTimes.setMinutes(12 * 60 + 15, key: ReminderTimes.lunchKey, defaults)
        XCTAssertEqual(ReminderTimes.lunch(defaults), 735)
        XCTAssertEqual(ReminderTimes.parts(735).hour, 12)
        XCTAssertEqual(ReminderTimes.parts(735).minute, 15)
        defaults.set(9, forKey: ReminderTimes.weighDayKey)
        XCTAssertEqual(ReminderTimes.weighDay(defaults), 2)
        defaults.set(30, forKey: ReminderTimes.weighHourKey)
        XCTAssertEqual(ReminderTimes.weighHour(defaults), 8)
    }

    func testTimeRoundTripsThroughThePicker() {
        let date = ReminderTimes.date(fromMinutes: 18 * 60 + 45)
        XCTAssertEqual(ReminderTimes.minutes(from: date), 18 * 60 + 45)
    }

    func testPauseEndsInTheMorningAndCanBeLifted() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Vienna")!
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 2, hour: 21))!
        let tomorrow = ReminderTimes.pauseEnd(.untilTomorrow, now: now, calendar: calendar)
        XCTAssertEqual(calendar.dateComponents([.day, .hour], from: tomorrow), DateComponents(day: 3, hour: 5))
        let week = ReminderTimes.pauseEnd(.week, now: now, calendar: calendar)
        XCTAssertEqual(calendar.dateComponents([.day, .hour], from: week), DateComponents(day: 9, hour: 5))

        ReminderTimes.pause(.week, now: .now, defaults)
        XCTAssertTrue(ReminderTimes.isPaused(defaults))
        XCTAssertFalse(ReminderTimes.isPaused(now: .now.addingTimeInterval(9 * 86_400), defaults))
        ReminderTimes.resume(defaults)
        XCTAssertNil(ReminderTimes.pausedUntil(defaults))
    }

    func testKeysTravelWithBackupAndAreDeletedWithAllData() {
        XCTAssertTrue(ReminderTimes.allKeys.allSatisfy { $0.hasPrefix("gain.") })
        XCTAssertEqual(Set(ReminderTimes.allKeys).count, 5)
    }

    func testRemindersComeBackAfterThePauseWithoutOpeningTheApp() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Vienna")!
        let end = calendar.date(from: DateComponents(year: 2026, month: 12, day: 9, hour: 5))!
        let dates = MealReminders.afterPauseDates(from: end, minutes: [13 * 60, 19 * 60 + 30], calendar: calendar)
        XCTAssertEqual(dates.count, MealReminders.afterPauseMealIDs.count)
        XCTAssertEqual(calendar.dateComponents([.day, .hour, .minute], from: dates[0]), DateComponents(day: 9, hour: 13, minute: 0))
        XCTAssertEqual(calendar.dateComponents([.day, .hour, .minute], from: dates[1]), DateComponents(day: 9, hour: 19, minute: 30))
        XCTAssertTrue(dates.allSatisfy { $0 == .distantPast || $0 >= end })
        XCTAssertLessThanOrEqual(MealReminders.afterPauseMealIDs.count + MealReminders.afterPauseWeightIDs.count + 3, 64)
        // Pause-Ende nach der Mittagszeit: Mittag am ersten Tag entfällt.
        let late = calendar.date(from: DateComponents(year: 2026, month: 12, day: 9, hour: 15))!
        XCTAssertEqual(MealReminders.afterPauseDates(from: late, minutes: [13 * 60, 19 * 60 + 30], calendar: calendar)[0], .distantPast)
        XCTAssertEqual(MealReminders.afterPauseWeighDates(from: end, calendar: calendar).count, 2)
    }

    func testTextsExistInBothLanguages() {
        for key in ["rem6.lunch", "rem6.dinner", "rem6.weighDay", "rem6.weighHour", "rem6.pause", "rem6.pause.day",
                    "rem6.pause.week", "rem6.resume", "rem6.paused", "rem6.pause.footer"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }
}
