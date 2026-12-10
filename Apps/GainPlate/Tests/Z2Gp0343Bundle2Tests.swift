import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0343 (Bündel 2 der Ablauf-Runde 10.12.2026): Wochen-Abgleich nie unter den Bedarf (Paket D, auch ohne Sollbereich).
final class Z2Gp0343Bundle2Tests: XCTestCase {
    private var year: Int { Calendar.current.component(.year, from: .now) }

    private func gainPlan() -> GainPlan {
        GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year - 25), "height": "182",
            "weight": "66", "target": "74", "edHistory": "no"
        ]), now: Date(timeIntervalSince1970: 0), rangeSurplus: false)
    }

    /// Wiegungen über 21 Tage mit `perWeek` kg je Woche ab 66 kg, jeder Tag im Tagebuch.
    private func check(_ plan: GainPlan, perWeek: Double, rangeOn: Bool, now: Date = .now) -> WeeklyCheck? {
        let weights: [(date: Date, kg: Double)] = stride(from: 21, through: 0, by: -7).map { d in
            (date: now.addingTimeInterval(Double(-d) * 86_400), kg: 66 + perWeek * Double(21 - d) / 7)
        }
        let meals: [Date] = (0...21).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: now) }
        return WeeklyCheck.evaluate(plan: plan, weights: weights, mealDates: meals, anticipates: false,
                                    rangeOn: rangeOn, now: now)
    }

    // MARK: Paket D: Untergrenze des Wochen-Abgleichs

    func testLowestWeeklyTargetPerGoal() {
        let plan = gainPlan()
        let need = GoalModes.maintenanceKcal(plan: plan, currentKg: 69, expenditureMid: nil)
        XCTAssertEqual(Z2TargetRange.lowestWeeklyTarget(plan: plan, currentKg: 69), need, "Zunehmen: nie unter den Bedarf")
        let held = GoalModes.startMaintaining(plan, maintenanceKcal: need)
        XCTAssertTrue(held.isMaintaining)
        XCTAssertEqual(Z2TargetRange.lowestWeeklyTarget(plan: held, currentKg: 69), need - 200, "Halten: höchstens 200 darunter")
        var losing = plan
        losing.currentPhase = .lose
        XCTAssertNil(Z2TargetRange.lowestWeeklyTarget(plan: losing, currentKg: 69), "Abnehmen: eigene Regeln")
        var defining = plan
        defining.currentPhase = .define
        XCTAssertNil(Z2TargetRange.lowestWeeklyTarget(plan: defining, currentKg: 69), "Definieren: eigene Regeln")
    }

    func testGainNeverLoweredBelowNeedOldAndNewSurface() throws {
        var plan = gainPlan()
        // Gewicht steigt 1 kg je Woche: der Abgleich will 200 kcal weniger. Letzte Wiegung 69 kg.
        let need = GoalModes.maintenanceKcal(plan: plan, currentKg: 69, expenditureMid: nil)
        plan.kcalTarget = need + 100
        let off = try XCTUnwrap(check(plan, perWeek: 1.0, rangeOn: false))
        XCTAssertEqual(off.kind, .lower)
        XCTAssertEqual(off.newTarget, need, "alte Oberfläche: nur bis zum Bedarf")
        XCTAssertEqual(off.deltaKcal, -100)
        let on = try XCTUnwrap(check(plan, perWeek: 1.0, rangeOn: true))
        XCTAssertGreaterThanOrEqual(on.newTarget, need, "neue Oberfläche mit Sollbereich: ebenso nie darunter")
        // Weit über dem Bedarf: der volle Schritt bleibt.
        plan.kcalTarget = need + 600
        let far = try XCTUnwrap(check(plan, perWeek: 1.0, rangeOn: false))
        XCTAssertEqual(far.deltaKcal, -WeeklyCheck.maxLower)
        // Schon unter dem Bedarf: nicht weiter senken, aber auch nicht von selbst anheben.
        plan.kcalTarget = need - 100
        let below = try XCTUnwrap(check(plan, perWeek: 1.0, rangeOn: false))
        XCTAssertEqual(below.kind, .keep)
        XCTAssertEqual(below.newTarget, plan.kcalTarget)
    }

    func testHoldNeverLoweredMoreThan200BelowNeed() throws {
        let need = GoalModes.maintenanceKcal(plan: gainPlan(), currentKg: 69, expenditureMid: nil)
        var held = GoalModes.startMaintaining(gainPlan(), maintenanceKcal: need)
        held.kcalTarget = need - 100
        for rangeOn in [false, true] {
            let c = try XCTUnwrap(check(held, perWeek: 1.0, rangeOn: rangeOn))
            XCTAssertGreaterThanOrEqual(c.newTarget, need - 200, "rangeOn \(rangeOn)")
        }
        let off = try XCTUnwrap(check(held, perWeek: 1.0, rangeOn: false))
        XCTAssertEqual(off.kind, .lower)
        XCTAssertEqual(off.newTarget, need - 200)
    }

    func testRaiseUnchangedByLimit() throws {
        let plan = gainPlan()
        let raise = try XCTUnwrap(check(plan, perWeek: 0, rangeOn: false))
        XCTAssertEqual(raise.kind, .raise)
        XCTAssertEqual(Z2TargetRange.weeklyLimited(plan.kcalTarget + 250, plan: plan, currentKg: 66), plan.kcalTarget + 250)
    }
}
