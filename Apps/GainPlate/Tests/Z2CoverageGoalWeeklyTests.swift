import XCTest
import PhotoCore
@testable import GainPlate

/// DA-Z2-0003: Tests für `GoalWeekly.swift` (Zielfortschritt je Kalenderwoche) und die reinen Rechenteile von
/// `PeriodSummary` (Rundung und Mindestabdeckung). Ohne Mahlzeiten-Datenbank, ohne Oberfläche.
final class Z2CoverageGoalWeeklyTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        c.firstWeekday = 2
        return c
    }

    private func date(_ month: Int, _ day: Int, hour: Int = 12, year: Int = 2026) throws -> Date {
        try XCTUnwrap(cal.date(from: DateComponents(year: year, month: month, day: day, hour: hour)))
    }

    /// Aufbau von 60 auf 70 kg, Start Montag 2.11.2026.
    private func gainPlan(start: Double = 60, target: Double = 70) throws -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 25
        var p = GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year), "height": "180",
            "weight": "66", "target": "74", "edHistory": "no"
        ]), now: Date(timeIntervalSince1970: 0))
        p.startWeight = start
        p.targetWeight = target
        p.startDate = try date(11, 2, hour: 0)
        return p
    }

    func testOneBarPerWeekWithWeighInLastWeighInOfTheWeekWins() throws {
        let plan = try gainPlan()
        let trend: [(date: Date, kg: Double)] = [
            (try date(11, 4), 61), (try date(11, 6), 61.5),   // Woche ab 2.11.: letzte Wiegung zählt
            (try date(11, 17), 63),                            // Woche ab 16.11.
            (try date(11, 23, hour: 10), 64)                   // Woche ab 23.11.
        ]
        let points = GoalWeekly.points(plan: plan, trend: trend, from: try date(11, 2), now: try date(11, 23), calendar: cal)
        XCTAssertEqual(points.count, 3, "Die Woche ab 9.11. hat keine Wiegung und keinen Balken")
        XCTAssertEqual(points.map(\.kg), [61.5, 63, 64])
        XCTAssertEqual(points[0].progress, 0.15, accuracy: 0.000_001)
        XCTAssertEqual(points[1].progress, 0.30, accuracy: 0.000_001)
        XCTAssertEqual(points[2].progress, 0.40, accuracy: 0.000_001)
        XCTAssertNil(points[0].change)
        XCTAssertEqual(try XCTUnwrap(points[1].change), 0.15, accuracy: 0.000_001)
        XCTAssertEqual(try XCTUnwrap(points[2].change), 0.10, accuracy: 0.000_001)
        XCTAssertEqual(points[0].weekStart, cal.startOfDay(for: try date(11, 2)))
        XCTAssertEqual(points[1].weekStart, cal.startOfDay(for: try date(11, 16)))
    }

    func testNoBarWithoutWeighInsAndNoNegativeProgress() throws {
        let plan = try gainPlan()
        XCTAssertTrue(GoalWeekly.points(plan: plan, trend: [], from: try date(11, 2), now: try date(11, 23), calendar: cal).isEmpty)
        // Unter dem Startgewicht: Anteil 0, nie negativ.
        let below = GoalWeekly.points(plan: plan, trend: [(try date(11, 4), 58)], from: try date(11, 2),
                                      now: try date(11, 10), calendar: cal)
        XCTAssertEqual(below.count, 1)
        XCTAssertEqual(below[0].progress, 0)
        // Über dem Ziel: höchstens 100 %.
        let above = GoalWeekly.points(plan: plan, trend: [(try date(11, 4), 75)], from: try date(11, 2),
                                      now: try date(11, 10), calendar: cal)
        XCTAssertEqual(above[0].progress, 1)
    }

    func testIgnoresFutureAndInvalidWeighIns() throws {
        let plan = try gainPlan()
        let trend: [(date: Date, kg: Double)] = [
            (try date(11, 4), 0),                // Gewicht 0 ist keine Wiegung
            (try date(11, 5), -3),
            (try date(11, 30), 69)               // nach „jetzt“
        ]
        let points = GoalWeekly.points(plan: plan, trend: trend, from: try date(11, 2), now: try date(11, 10), calendar: cal)
        XCTAssertTrue(points.isEmpty)
    }

    func testStartsAtThePlanStartEvenIfAskedFromEarlier() throws {
        let plan = try gainPlan()
        let trend: [(date: Date, kg: Double)] = [(try date(10, 20), 59), (try date(11, 4), 61)]
        let points = GoalWeekly.points(plan: plan, trend: trend, from: try date(1, 1), now: try date(11, 10), calendar: cal)
        XCTAssertEqual(points.count, 1, "Die Wiegung vor dem Planstart gehört in keine Woche des Plans")
        XCTAssertEqual(points[0].kg, 61)
    }

    func testNoChartWithoutAWayToGo() throws {
        let holding = try gainPlan(start: 70, target: 70)
        XCTAssertTrue(GoalWeekly.points(plan: holding, trend: [(try date(11, 4), 70)], from: try date(11, 2),
                                        now: try date(11, 10), calendar: cal).isEmpty)
        // Ziel unter dem Start im Aufbau: kein Weg, kein Diagramm.
        let wrongWay = try gainPlan(start: 70, target: 65)
        XCTAssertTrue(GoalWeekly.points(plan: wrongWay, trend: [(try date(11, 4), 68)], from: try date(11, 2),
                                        now: try date(11, 10), calendar: cal).isEmpty)
    }

    func testLosingCountsDownwardsFromTheStartWeight() throws {
        var plan = try gainPlan(start: 80, target: 70)
        plan.currentPhase = .lose
        let points = GoalWeekly.points(plan: plan, trend: [(try date(11, 4), 78)], from: try date(11, 2),
                                       now: try date(11, 10), calendar: cal)
        XCTAssertEqual(points.count, 1)
        XCTAssertEqual(points[0].progress, 0.2, accuracy: 0.000_001)
    }

    // MARK: PeriodSummary (reine Rechenteile)

    private func summary(days: Int, logged: Int, avgKcal: Double = 2000) -> PeriodSummary {
        PeriodSummary(days: days, loggedDays: logged, avgKcal: avgKcal, avgProtein: 100, avgTarget: 2400,
                      reachedDays: 0, likelyDays: 0, hasEstimates: false)
    }

    func testRoundedAverageGoesInStepsOfFifty() {
        XCTAssertEqual(summary(days: 7, logged: 7, avgKcal: 2024).roundedAvgKcal, 2000)
        XCTAssertEqual(summary(days: 7, logged: 7, avgKcal: 2026).roundedAvgKcal, 2050)
        XCTAssertEqual(summary(days: 7, logged: 7, avgKcal: 0).roundedAvgKcal, 0)
    }

    func testComparisonWithTargetNeedsHalfOfTheDays() {
        XCTAssertFalse(summary(days: 7, logged: 0).comparesWithTarget)
        XCTAssertFalse(summary(days: 7, logged: 3).comparesWithTarget)
        XCTAssertTrue(summary(days: 7, logged: 4).comparesWithTarget)
        XCTAssertFalse(summary(days: 30, logged: 14).comparesWithTarget)
        XCTAssertTrue(summary(days: 30, logged: 15).comparesWithTarget)
        XCTAssertEqual(PeriodSummary.budgetBand, 0.1)
    }
}
