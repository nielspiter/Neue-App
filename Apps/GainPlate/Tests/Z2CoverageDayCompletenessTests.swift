import XCTest
@testable import GainPlate

/// DA-Z2-0003: Tests für `DayCompleteness.swift` (Antwort „War der Tag vollständig?“, Schlüssel je Kalendertag,
/// Nachfrage für gestern). Eigene `UserDefaults`-Ablage je Test, nichts Gemeinsames.
final class Z2CoverageDayCompletenessTests: XCTestCase {
    private var suites: [String] = []

    override func tearDown() {
        suites.forEach { UserDefaults.standard.removePersistentDomain(forName: $0) }
        suites = []
        super.tearDown()
    }

    private func defaults() -> UserDefaults {
        let suite = "z2-daycomplete-\(UUID().uuidString)"
        suites.append(suite)
        return UserDefaults(suiteName: suite)!
    }

    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }

    private func date(_ month: Int, _ day: Int, hour: Int = 12) throws -> Date {
        try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour)))
    }

    // MARK: Schlüssel

    func testDayKeyIsZeroPaddedIsoLikeText() throws {
        XCTAssertEqual(DayCompleteness.dayKey(try date(3, 5), calendar: cal), "2026-03-05")
        XCTAssertEqual(DayCompleteness.dayKey(try date(12, 31), calendar: cal), "2026-12-31")
    }

    func testDayKeyFollowsTheCalendarsTimeZone() throws {
        // 5.3.2026 23:30 UTC ist in Berlin schon der 6.3.
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        let moment = try XCTUnwrap(utc.date(from: DateComponents(year: 2026, month: 3, day: 5, hour: 23, minute: 30)))
        XCTAssertEqual(DayCompleteness.dayKey(moment, calendar: utc), "2026-03-05")
        XCTAssertEqual(DayCompleteness.dayKey(moment, calendar: cal), "2026-03-06")
    }

    func testDayKeysSortLikeDates() throws {
        let keys = [try date(12, 1), try date(2, 9), try date(11, 30)].map { DayCompleteness.dayKey($0, calendar: cal) }
        XCTAssertEqual(keys.sorted(), ["2026-02-09", "2026-11-30", "2026-12-01"])
    }

    // MARK: Ablage

    func testEmptyStoreHasNoMarks() throws {
        let d = defaults()
        XCTAssertTrue(DayCompleteness.load(defaults: d).isEmpty)
        XCTAssertNil(DayCompleteness.mark(for: try date(11, 29), defaults: d, calendar: cal))
    }

    func testMarkStoresPerDayAndOverwrites() throws {
        let d = defaults()
        let a = try date(11, 28), b = try date(11, 29)
        DayCompleteness.mark(a, complete: true, defaults: d, calendar: cal)
        DayCompleteness.mark(b, complete: false, defaults: d, calendar: cal)
        XCTAssertEqual(DayCompleteness.mark(for: a, defaults: d, calendar: cal), true)
        XCTAssertEqual(DayCompleteness.mark(for: b, defaults: d, calendar: cal), false)
        DayCompleteness.mark(b, complete: true, defaults: d, calendar: cal)
        XCTAssertEqual(DayCompleteness.mark(for: b, defaults: d, calendar: cal), true)
        XCTAssertEqual(DayCompleteness.load(defaults: d).count, 2)
        // Eine andere Uhrzeit am selben Tag ist derselbe Eintrag.
        XCTAssertEqual(DayCompleteness.mark(for: try date(11, 29, hour: 3), defaults: d, calendar: cal), true)
    }

    func testSetWithNilRemovesTheAnswer() throws {
        let d = defaults()
        let day = try date(11, 29)
        DayCompleteness.mark(day, complete: false, defaults: d, calendar: cal)
        DayCompleteness.set(day, nil, defaults: d, calendar: cal)
        XCTAssertNil(DayCompleteness.mark(for: day, defaults: d, calendar: cal))
        XCTAssertTrue(DayCompleteness.load(defaults: d).isEmpty)
        DayCompleteness.set(key: "2026-11-29", true, defaults: d)
        XCTAssertEqual(DayCompleteness.load(defaults: d)["2026-11-29"], true)
        DayCompleteness.set(day, false, defaults: d, calendar: cal)
        XCTAssertEqual(DayCompleteness.load(defaults: d)["2026-11-29"], false)
    }

    func testIncompleteDaysOnlyContainTheNoAnswers() {
        let marks = ["2026-11-27": true, "2026-11-28": false, "2026-11-29": false]
        XCTAssertEqual(DayCompleteness.incompleteDays(marks), ["2026-11-28", "2026-11-29"])
        XCTAssertTrue(DayCompleteness.incompleteDays([:]).isEmpty)
        XCTAssertTrue(DayCompleteness.incompleteDays(["2026-11-27": true]).isEmpty)
    }

    // MARK: Nachfrage für gestern

    /// Heute ist Montag, 30.11.2026; gestern also Sonntag, der 29.11.
    private func ask(_ meals: [(date: Date, kcal: Double)], goal: Double = 2400, marks: [String: Bool] = [:],
                     protected: Bool = false) throws -> Date? {
        DayCompleteness.dayToAsk(meals: meals, target: { _ in goal }, marks: marks, protected: protected,
                                 now: try date(11, 30), calendar: cal)
    }

    func testAsksForYesterdayWhenLessThanHalfOfTheGoalWasLogged() throws {
        let result = try XCTUnwrap(try ask([(date: try date(11, 29), kcal: 1000)]))
        XCTAssertTrue(cal.isDate(result, inSameDayAs: try date(11, 29)))
    }

    func testSumsAllMealsOfYesterday() throws {
        let meals: [(date: Date, kcal: Double)] = [(date: try date(11, 29, hour: 8), kcal: 500),
                                                   (date: try date(11, 29, hour: 19), kcal: 600)]
        XCTAssertNotNil(try ask(meals), "1.100 kcal sind unter der Hälfte von 2.400")
        let more: [(date: Date, kcal: Double)] = meals + [(date: try date(11, 29, hour: 21), kcal: 100)]
        XCTAssertNil(try ask(more), "1.200 kcal sind genau die Hälfte: keine Nachfrage")
    }

    func testDoesNotAskWhenHalfOrMoreWasLogged() throws {
        XCTAssertNil(try ask([(date: try date(11, 29), kcal: 1200)]))
        XCTAssertNil(try ask([(date: try date(11, 29), kcal: 2500)]))
    }

    func testDoesNotAskWithoutEntriesYesterday() throws {
        XCTAssertNil(try ask([]))
        // Nur Einträge von heute und vorgestern zählen nicht.
        XCTAssertNil(try ask([(date: try date(11, 30, hour: 8), kcal: 100), (date: try date(11, 28), kcal: 100)]))
    }

    func testDoesNotAskTwiceOrInProtectionOrWithoutGoal() throws {
        let meals: [(date: Date, kcal: Double)] = [(date: try date(11, 29), kcal: 300)]
        XCTAssertNil(try ask(meals, marks: ["2026-11-29": true]))
        XCTAssertNil(try ask(meals, marks: ["2026-11-29": false]))
        XCTAssertNil(try ask(meals, protected: true))
        XCTAssertNil(try ask(meals, goal: 0))
        // Eine Antwort für einen anderen Tag ändert nichts.
        XCTAssertNotNil(try ask(meals, marks: ["2026-11-28": true]))
    }
}
