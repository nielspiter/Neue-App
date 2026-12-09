import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0302 „Ziel neu berechnen“: vorausgefüllt, dieselbe Rechnung wie der Fragebogen, Bereich mit Datum, eigene
/// Einstellungen und Starttag bleiben, keine Wiegung.
@MainActor
final class Z2Gp0302RecalculateTests: XCTestCase {
    private var year: Int { Calendar.current.component(.year, from: .now) }

    private func answers(goal: String = "muscle", activity: String = "medium") -> OnboardingAnswers {
        OnboardingAnswers(values: [
            "goal": goal, "sex": "male", "birthYear": String(year - 30), "height": "180",
            "weight": "70", "target": "76", "activity": activity, "trainingDays": "3"
        ])
    }

    private func plan(_ a: OnboardingAnswers, start: Date = Date(timeIntervalSince1970: 1_760_000_000)) -> GainPlan {
        GainPlan.make(from: NewQuestionnaire.planAnswers(a), now: start)
    }

    private func defaults() -> UserDefaults {
        let suite = "gp302-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        return d
    }

    func testPrefilledFromPlanAndLatestWeight() {
        let a = answers()
        let input = Z2Recalculate.current(plan: plan(a), answers: a, latestKg: 72.5)
        XCTAssertEqual(input.goal, .gain)
        XCTAssertEqual(input.sex, .male)
        XCTAssertEqual(input.birthYear, year - 30)
        XCTAssertEqual(input.heightCm, 180)
        XCTAssertEqual(input.weightKg, 72.5)
        XCTAssertEqual(input.activity, "medium")
        XCTAssertEqual(Z2Recalculate.current(plan: plan(a), answers: a, latestKg: nil).weightKg, 70, "ohne Wiegung: Startgewicht")
    }

    func testSameCalculationAsQuestionnaire() {
        let a = answers()
        let old = plan(a)
        var input = Z2Recalculate.current(plan: old, answers: a, latestKg: nil)
        input.weightKg = 74
        let preview = Z2Recalculate.preview(input, plan: old, answers: a, protection: false)
        let direct = P8Questionnaire.adjust(GainPlan.make(from: NewQuestionnaire.planAnswers(preview.answers),
                                                          now: old.startDate), answers: preview.answers)
        XCTAssertEqual(preview.plan?.kcalTarget, direct.kcalTarget, "eine Rechnung, keine zweite")
        XCTAssertEqual(preview.plan?.activityFactor, direct.activityFactor)
        XCTAssertEqual(preview.needKcal, GoalModes.maintenanceKcal(plan: preview.plan!, currentKg: 74))
    }

    func testActivityRaisesNeed() {
        let a = answers()
        let old = plan(a)
        var input = Z2Recalculate.current(plan: old, answers: a, latestKg: nil)
        let medium = Z2Recalculate.preview(input, plan: old, answers: a, protection: false)
        input.activity = "high"
        let high = Z2Recalculate.preview(input, plan: old, answers: a, protection: false)
        XCTAssertGreaterThan(high.needKcal, medium.needKcal)
        XCTAssertGreaterThan(high.plan?.kcalTarget ?? 0, medium.plan?.kcalTarget ?? 0)
    }

    func testHoldSwitchesGoalAndKeepsStart() {
        let a = answers()
        var old = plan(a)
        old.trainingWeekdays = [2, 4]
        var input = Z2Recalculate.current(plan: old, answers: a, latestKg: 73)
        input.goal = .hold
        let preview = Z2Recalculate.preview(input, plan: old, answers: a, protection: false)
        XCTAssertEqual(preview.plan?.goal, .maintain)
        XCTAssertEqual(preview.range?.goal, .hold)
        XCTAssertLessThan(preview.plan?.kcalTarget ?? .infinity, old.kcalTarget)
        XCTAssertEqual(preview.plan?.startDate, old.startDate, "Starttag bleibt")
        XCTAssertEqual(preview.plan?.startWeight, old.startWeight, "Gewicht ist keine Wiegung und kein Neustart")
        XCTAssertEqual(preview.plan?.trainingWeekdays, [2, 4], "eigene Einstellungen bleiben")
    }

    func testLoseBlockedWhileNotReleased() {
        let a = answers()
        let old = plan(a)
        var input = Z2Recalculate.current(plan: old, answers: a, latestKg: nil)
        input.goal = .lose
        let preview = Z2Recalculate.preview(input, plan: old, answers: a, protection: false, loseOffered: false)
        XCTAssertTrue(preview.loseBlocked)
        XCTAssertNotEqual(preview.range?.goal, .lose)
    }

    func testRejections() {
        let a = answers()
        let old = plan(a)
        var input = Z2Recalculate.current(plan: old, answers: a, latestKg: nil)
        input.weightKg = 30
        XCTAssertEqual(Z2Recalculate.preview(input, plan: old, answers: a, protection: false).rejection, .weightOutOfRange)
        input.weightKg = 70
        input.birthYear = year - 10
        let young = Z2Recalculate.preview(input, plan: old, answers: a, protection: false)
        XCTAssertEqual(young.rejection, .underAge)
        XCTAssertNil(young.plan)
    }

    func testRangeHistoryKeepsOldDays() {
        let d = defaults()
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let old = Z2TargetRange.Range(goal: .gain, need: 2_500, low: 2_800, high: 3_300, raisedByFloor: false)
        let new = Z2TargetRange.Range(goal: .hold, need: 2_600, low: 2_300, high: 2_900, raisedByFloor: false)
        let change = cal.date(from: DateComponents(year: 2026, month: 12, day: 9, hour: 15))!
        Z2RangeHistory.record(new, since: change, previous: old, defaults: d, calendar: cal)
        let list = Z2RangeHistory.load(defaults: d)
        XCTAssertEqual(list.count, 2)
        let dayBefore = cal.date(from: DateComponents(year: 2026, month: 12, day: 8, hour: 20))!
        XCTAssertEqual(Z2RangeHistory.pastRange(on: dayBefore, in: list, calendar: cal)?.low, 2_800)
        XCTAssertNil(Z2RangeHistory.pastRange(on: change, in: list, calendar: cal), "ab dem Tag gilt der aktuelle Bereich")
        // Zweite Änderung am selben Tag ersetzt die erste.
        Z2RangeHistory.record(old, since: change, previous: new, defaults: d, calendar: cal)
        XCTAssertEqual(Z2RangeHistory.load(defaults: d).count, 2)
    }

    func testMonthUsesOldRangeBeforeChange() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let newRange = Z2TargetRange.Range(goal: .hold, need: 2_500, low: 2_200, high: 2_800, raisedByFloor: false)
        let first = cal.date(from: DateComponents(year: 2026, month: 12, day: 1))!
        let second = cal.date(from: DateComponents(year: 2026, month: 12, day: 2))!
        let today = cal.date(from: DateComponents(year: 2026, month: 12, day: 3, hour: 12))!
        let history = [Z2RangeHistory.Entry(since: .distantPast, goal: "gain", need: 2_500, low: 2_800, high: 3_300),
                       Z2RangeHistory.Entry(since: second, goal: "hold", need: 2_500, low: 2_200, high: 2_800)]
        let byDay = Z2ProgressBoard.eatenByDay([(first, 3_000), (second, 3_000)], calendar: cal)
        let days = Z2ProgressBoard.monthDays(month: first, eatenByDay: byDay, range: newRange, today: today,
                                             history: history, calendar: cal)
        XCTAssertEqual(days[0].position, .inside, "alter Tag mit altem Bereich")
        XCTAssertEqual(days[1].position, .above, "ab der Änderung der neue Bereich")
    }

    func testExplanationNumbers() {
        XCTAssertEqual(Z2Recalculate.sexTerm(.male), 5)
        XCTAssertEqual(Z2Recalculate.sexTerm(.female), -161)
        let a = answers()
        let old = plan(a)
        let input = Z2Recalculate.current(plan: old, answers: a, latestKg: nil)
        let preview = Z2Recalculate.preview(input, plan: old, answers: a, protection: false)
        let age = Double(preview.plan?.age ?? 0)
        XCTAssertEqual(preview.bmrKcal, 10 * 70 + 6.25 * 180 - 5 * age + 5, accuracy: 0.01)
    }

    func testPresetsAtOnePlace() {
        XCTAssertEqual(Z2TargetRange.suggestion(for: .gain, needKcal: 2_500, preset: .research), .init(lower: 130, upper: 380),
                       "5 % und 15 % von 2.500, auf 10 gerundet")
        XCTAssertEqual(Z2TargetRange.suggestion(for: .lose, needKcal: 2_500, preset: .research), .init(lower: -700, upper: -400))
        XCTAssertEqual(Z2TargetRange.suggestion(for: .hold, needKcal: 2_500, preset: .owner), .init(lower: -300, upper: 300))
        XCTAssertTrue(Z2TargetRange.needsUpperWarning(.init(lower: 0, upper: 510), needKcal: 2_500, preset: .research))
        XCTAssertFalse(Z2TargetRange.needsUpperWarning(.init(lower: 0, upper: 500), needKcal: 2_500, preset: .research))
        XCTAssertFalse(Z2TargetRange.needsUpperWarning(.init(lower: 0, upper: 800), needKcal: 2_500, preset: .owner))
        let d = defaults()
        XCTAssertEqual(Z2TargetRange.preset(defaults: d), .research, "ab Werk die Recherche-Werte (Niels 9.12.)")
    }

    func testSaveRules() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let source = try String(contentsOf: root.appendingPathComponent("Sources/Z2Recalculate.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("GainPlan.make("), "Rechnung nur über den Fragebogen-Weg")
        XCTAssertFalse(source.contains("6.25"), "keine zweite Formel")
        XCTAssertFalse(source.contains("WeightEntry("), "Gewicht ist keine Wiegung")
        XCTAssertTrue(source.contains("WeeklyCheck.storageKey"), "Wochen-Abgleich beginnt neu")
        XCTAssertTrue(source.contains("SafetyNotice.save"), "Schutz-Meldung wie überall")
        let goal = try String(contentsOf: root.appendingPathComponent("Sources/Views/Z2GoalRangeView.swift"), encoding: .utf8)
        XCTAssertTrue(goal.contains("Z2RecalculateView()"))
    }
}
