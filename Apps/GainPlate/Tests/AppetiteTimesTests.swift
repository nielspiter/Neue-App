import XCTest
@testable import GainPlate

/// Persönliche Appetit-Zeiten (Soll G-A21).
final class AppetiteTimesTests: XCTestCase {
    private let suite = "AppetiteTimesTests"
    private var defaults: UserDefaults!
    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return c
    }()

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    private func at(day: Int, _ hour: Int, _ minute: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    func testOnlyOnTheLittleAppetitePathAndNeverInProtection() {
        XCTAssertTrue(AppetiteTimes.applies(CareStatus(littleAppetite: true)))
        XCTAssertFalse(AppetiteTimes.applies(CareStatus()))
        XCTAssertFalse(AppetiteTimes.applies(CareStatus(protection: true, littleAppetite: true)))
    }

    func testOneAnswerPerMealThatCanBeChangedOrRemoved() {
        let meal = at(day: 1, 12, 10)
        AppetiteTimes.set(true, for: meal, defaults)
        AppetiteTimes.set(false, for: meal, defaults)
        XCTAssertEqual(AppetiteTimes.load(defaults).count, 1)
        XCTAssertEqual(AppetiteTimes.answer(for: meal, defaults), false)
        AppetiteTimes.set(nil, for: meal, defaults)
        XCTAssertNil(AppetiteTimes.answer(for: meal, defaults))
        XCTAssertTrue(AppetiteTimes.storageKey.hasPrefix("gain."))
    }

    func testSuggestsTheMiddleOfEasyMealsRoundedToAQuarterHour() {
        let entries = [at(day: 1, 11, 50), at(day: 2, 12, 5), at(day: 3, 11, 40), at(day: 4, 12, 30)]
            .map { AppetiteEntry(mealDate: $0, easy: true) }
            + [AppetiteEntry(mealDate: at(day: 5, 14, 0), easy: false)]
        let result = AppetiteTimes.suggestions(entries, current: [.lunch: 13 * 60, .dinner: 19 * 60 + 30],
                                               now: at(day: 6, 9, 0), calendar: calendar)
        XCTAssertEqual(result, [AppetiteTimes.Suggestion(slot: .lunch, minutes: 12 * 60, count: 4)])
    }

    func testNoSuggestionWithTooFewAnswersOldAnswersOrCloseToTheSetTime() {
        let now = at(day: 30, 9, 0)
        let few = [at(day: 28, 18, 0), at(day: 29, 18, 0)].map { AppetiteEntry(mealDate: $0, easy: true) }
        XCTAssertTrue(AppetiteTimes.suggestions(few, current: [.lunch: 780, .dinner: 1170], now: now, calendar: calendar).isEmpty)
        let old = [at(day: 1, 18, 0), at(day: 1, 18, 5), at(day: 1, 18, 10)].map { AppetiteEntry(mealDate: $0, easy: true) }
        XCTAssertTrue(AppetiteTimes.suggestions(old, current: [.lunch: 780, .dinner: 1170], now: now, calendar: calendar).isEmpty)
        let close = [at(day: 27, 19, 20), at(day: 28, 19, 30), at(day: 29, 19, 40)].map { AppetiteEntry(mealDate: $0, easy: true) }
        XCTAssertTrue(AppetiteTimes.suggestions(close, current: [.lunch: 780, .dinner: 1170], now: now, calendar: calendar).isEmpty)
    }

    func testTextsExistInBothLanguages() {
        for key in ["app6.question", "app6.none", "app6.easy", "app6.hard", "app6.footer", "app6.suggest.header",
                    "app6.suggest.lunch", "app6.suggest.dinner", "app6.apply", "app6.suggest.footer"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }
}
