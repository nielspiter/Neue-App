import XCTest
@testable import GainPlate

/// GP-0301 (Entscheidungen Niels 9.12. abends): harte Untergrenze, Hinweis nur nach oben, kein Abnehmen unter BMI 18,5,
/// laufender Tag neutral. Nur Logik.
final class Z2Gp0301HardLimitTests: XCTestCase {

    private let range = Z2TargetRange.Range(goal: .gain, need: 2_500, low: 2_800, high: 3_300, raisedByFloor: false)

    func testHardLowerIsZeroUnderProtection() {
        XCTAssertEqual(Z2TargetRange.hardLowerOffset(goal: .lose, needKcal: 2_500, floorKcal: 1_500, protection: true), 0)
    }

    func testHardLowerUsesDeficitOrFloor() {
        XCTAssertEqual(Z2TargetRange.hardLowerOffset(goal: .lose, needKcal: 3_000, floorKcal: 1_500, protection: false), -1_000,
                       "höchstens 1.000 unter dem Bedarf")
        XCTAssertEqual(Z2TargetRange.hardLowerOffset(goal: .lose, needKcal: 2_000, floorKcal: 1_500, protection: false), -500,
                       "nie unter die Mindestmenge")
        XCTAssertEqual(Z2TargetRange.hardLowerOffset(goal: .lose, needKcal: 1_400, floorKcal: 1_500, protection: false), 0,
                       "Bedarf unter der Mindestmenge: nie unter den Bedarf")
    }

    func testLimitedStopsAtHardLower() {
        let out = Z2TargetRange.limited(.init(lower: -900, upper: -800), hardLower: -500)
        XCTAssertEqual(out.lower, -500)
        XCTAssertEqual(out.upper, -500, "obere Grenze nie unter der unteren")
        let free = Z2TargetRange.limited(.init(lower: -300, upper: 400), hardLower: -500)
        XCTAssertEqual(free.lower, -300)
        XCTAssertEqual(free.upper, 400)
    }

    func testWarningOnlyUpward() {
        XCTAssertFalse(Z2TargetRange.needsUpperWarning(.init(lower: -1_000, upper: 0)), "nach unten kein Hinweis, dort ist es hart")
        XCTAssertTrue(Z2TargetRange.needsUpperWarning(.init(lower: 300, upper: 900)))
        XCTAssertFalse(Z2TargetRange.needsUpperWarning(.init(lower: 300, upper: 800)))
    }

    func testNoLoseBelowBmi185() {
        XCTAssertEqual(Z2TargetRange.effectiveGoal(.lose, protection: false, bmi: 18.4, loseOffered: true), .hold)
        XCTAssertEqual(Z2TargetRange.effectiveGoal(.lose, protection: false, bmi: 22, loseOffered: true), .lose)
        XCTAssertEqual(Z2TargetRange.effectiveGoal(.lose, protection: false, bmi: nil, loseOffered: true), .lose)
        XCTAssertEqual(Z2TargetRange.effectiveGoal(.gain, protection: false, bmi: 17, loseOffered: true), .gain,
                       "Zunehmen bleibt bei niedrigem BMI erlaubt")
    }

    func testNeutralTodayDefaultsOn() {
        let suite = "gp301-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        XCTAssertTrue(Z2TargetRange.neutralToday(defaults: d))
        d.set(false, forKey: Z2TargetRange.neutralTodayKey)
        XCTAssertFalse(Z2TargetRange.neutralToday(defaults: d))
    }

    func testStillToGo() {
        let toGo = Z2TargetRange.stillToGo(eaten: 2_000, in: range)
        XCTAssertEqual(toGo?.low, 800)
        XCTAssertEqual(toGo?.high, 1_300)
        XCTAssertNil(Z2TargetRange.stillToGo(eaten: 2_900, in: range), "im Bereich: nichts mehr unterwegs")
    }

    func testTodayNotRatedInMonthWhenNeutral() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let first = cal.date(from: DateComponents(year: 2026, month: 12, day: 1))!
        let today = cal.date(from: DateComponents(year: 2026, month: 12, day: 2, hour: 12))!
        let entries: [(date: Date, kcal: Double)] = [(first, 3_000), (today, 1_000)]
        let byDay = Z2ProgressBoard.eatenByDay(entries, calendar: cal)
        let neutral = Z2ProgressBoard.monthDays(month: first, eatenByDay: byDay, range: range, today: today,
                                                neutralToday: true, calendar: cal)
        XCTAssertEqual(neutral.count, 2)
        XCTAssertEqual(neutral[0].level, .core, "abgeschlossener Tag wird gewertet")
        XCTAssertEqual(neutral[1].eaten, 1_000, "heute zeigt seine Zahl")
        XCTAssertNil(neutral[1].level)
        XCTAssertNil(neutral[1].position)
        let rated = Z2ProgressBoard.monthDays(month: first, eatenByDay: byDay, range: range, today: today,
                                              neutralToday: false, calendar: cal)
        XCTAssertNotNil(rated[1].level)
    }

    func testRunningDayWiredInViews() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let today = try String(contentsOf: root.appendingPathComponent("Sources/Views/NewTodayView.swift"), encoding: .utf8)
        XCTAssertTrue(today.contains("isRunningDay: isToday && Z2TargetRange.neutralToday()"))
        let goal = try String(contentsOf: root.appendingPathComponent("Sources/Views/Z2GoalRangeView.swift"), encoding: .utf8)
        XCTAssertTrue(goal.contains("gp301.goal.locked"))
        XCTAssertFalse(goal.contains("gp300.goal.warning"), "alter Hinweis nach unten entfällt, dort ist es hart")
    }
}
