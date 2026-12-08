import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0210 (Masterplan Nr. 1, E14 „Phasen“): Die Soll-Kurve auf „Fortschritt“ folgt der Phase. Beim Halten bleibt sie ab
/// dem Phasenbeginn flach, beim Definieren folgt sie `checkedPacePerWeek` bis `defineUntil`; Karte und Wochen-Abgleich
/// sagen damit dasselbe. Fester Zeitpunkt und feste Zeitzone.
final class Z2Gp0210PlanPhasesTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return c
    }
    private let start = Date(timeIntervalSince1970: 1_800_000_000)
    private func day(_ n: Int) -> Date { cal.date(byAdding: .day, value: n, to: cal.startOfDay(for: start))! }

    private func plan() -> GainPlan {
        let input = OnboardingAnswers(values: [
            "goal": NewQuestionnaire.buildRaw, "sex": "male", "birthYear": "1995", "height": "180", "weight": "70",
            "activity": "medium", "trainingDays": "4", "edHistory": "no", "target": "75"
        ])
        var p = P8Questionnaire.adjust(GainPlan.make(from: NewQuestionnaire.planAnswers(input), now: start), answers: input)
        p.startDate = start
        return p
    }

    func testMaintainKeepsTheCurveFlatFromThePhaseStart() {
        var p = plan()
        XCTAssertGreaterThan(p.weeklyGainKg, 0)
        let atSwitch = Z2PlanCourse.sollKg(plan: p, at: day(28), calendar: cal)
        p.currentPhase = .maintain
        p.phaseSince = day(28)
        XCTAssertEqual(p.checkedPacePerWeek, 0)
        XCTAssertEqual(Z2PlanCourse.sollKg(plan: p, at: day(28), calendar: cal), atSwitch, accuracy: 0.001)
        XCTAssertEqual(Z2PlanCourse.sollKg(plan: p, at: day(35), calendar: cal), atSwitch, accuracy: 0.001)
        XCTAssertEqual(Z2PlanCourse.sollKg(plan: p, at: day(70), calendar: cal), atSwitch, accuracy: 0.001)
        // Vor dem Phasenbeginn bleibt der Aufbau-Weg.
        XCTAssertEqual(Z2PlanCourse.sollKg(plan: p, at: day(7), calendar: cal), p.startWeight + p.weeklyGainKg, accuracy: 0.001)
    }

    func testFlatTrendOnTheHoldValueIsOnPlan() throws {
        var p = plan()
        let hold = Z2PlanCourse.sollKg(plan: p, at: day(28), calendar: cal)
        p.currentPhase = .maintain
        p.phaseSince = day(28)
        let weights: [(date: Date, kg: Double)] = (28...70).map { (date: day($0).addingTimeInterval(7 * 3600), kg: hold) }
        let model = try XCTUnwrap(Z2PlanCourse.model(plan: p, weights: weights, showsNumbers: true, now: day(70), calendar: cal))
        XCTAssertEqual(Z2PlanCourse.gapLine(model.gapToday), T("gp182.gap.on"))
    }

    func testDefineFollowsTheCheckedPaceUntilItsEnd() {
        var p = plan()
        let atSwitch = Z2PlanCourse.sollKg(plan: p, at: day(28), calendar: cal)
        p.currentPhase = .define
        p.phaseSince = day(28)
        p.defineDeficit = DefineRules.defaultDeficit
        p.defineUntil = day(56)
        let pace = p.checkedPacePerWeek
        XCTAssertLessThan(pace, 0)
        XCTAssertEqual(Z2PlanCourse.sollKg(plan: p, at: day(42), calendar: cal), atSwitch + pace * 2, accuracy: 0.001)
        XCTAssertEqual(Z2PlanCourse.sollKg(plan: p, at: day(56), calendar: cal), atSwitch + pace * 4, accuracy: 0.001)
        // Nach dem Ende der Phase bleibt die Linie auf dem Endwert.
        XCTAssertEqual(Z2PlanCourse.sollKg(plan: p, at: day(84), calendar: cal), atSwitch + pace * 4, accuracy: 0.001)
    }

    func testGainWithoutPhaseIsUnchanged() {
        let p = plan()
        for n in [0, 7, 30, 200] {
            XCTAssertEqual(Z2PlanCourse.sollKg(plan: p, at: day(n), calendar: cal),
                           Z2PlanCourse.planPathKg(plan: p, at: day(n), calendar: cal), accuracy: 0.0001)
        }
        var back = p
        back.currentPhase = .gain
        back.phaseSince = day(28)
        XCTAssertEqual(Z2PlanCourse.sollKg(plan: back, at: day(70), calendar: cal),
                       Z2PlanCourse.planPathKg(plan: back, at: day(70), calendar: cal), accuracy: 0.0001)
    }

    func testModelMarksThePhaseStartAndPutsTheKinkOnTheLine() throws {
        var p = plan()
        let hold = Z2PlanCourse.sollKg(plan: p, at: day(30), calendar: cal)
        p.currentPhase = .maintain
        p.phaseSince = day(30)
        let weights: [(date: Date, kg: Double)] = (0...60).map { (date: day($0).addingTimeInterval(7 * 3600), kg: 70) }
        let model = try XCTUnwrap(Z2PlanCourse.model(plan: p, weights: weights, showsNumbers: true, now: day(60), calendar: cal))
        XCTAssertEqual(model.phaseStart, day(30))
        let kink = try XCTUnwrap(model.soll.first { $0.date == day(30) }, "Knickpunkt fehlt auf der Soll-Linie")
        XCTAssertEqual(kink.kg, hold, accuracy: 0.001)
        XCTAssertEqual(model.soll.map(\.date), model.soll.map(\.date).sorted())
        // Ohne Phase kein Strich.
        let plain = try XCTUnwrap(Z2PlanCourse.model(plan: plan(), weights: weights, showsNumbers: true, now: day(60), calendar: cal))
        XCTAssertNil(plain.phaseStart)
    }
}
