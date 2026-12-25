import XCTest
import PhotoCore
@testable import Haltungscheck

/// Die Stange (`LoadBar`) und alles, was mit ihr rechnet: dunkel das letzte Mal, orange was dazugekommen ist.
@MainActor
final class LoadBarTests: XCTestCase {
    private func workout(daysAgo: Double, _ liftID: String, kg: Double?, reps: Int = 8) -> Workout {
        let start = Date.now.addingTimeInterval(-daysAgo * 86_400)
        let sets = [LoggedSet(kg: kg, reps: reps, done: true)]
        return Workout(start: start, end: start.addingTimeInterval(3_600), title: "T", entries: [LoggedExercise(liftID: liftID, sets: sets)])
    }

    func testPlatesSplitOldAndNewWeight() {
        let plates = LoadBarMath.plates(load: 70, previous: 65, bar: 20)
        XCTAssertEqual(plates.filter { $0.tone == .base }.map(\.kg), [20, 2.5])
        XCTAssertEqual(plates.filter { $0.tone == .added }.map(\.kg), [2.5])
        XCTAssertTrue(LoadBarMath.plates(load: 65, previous: 70, bar: 20).allSatisfy { $0.tone == .base }, "Weniger als letztes Mal ist nie orange")
        XCTAssertTrue(LoadBarMath.plates(load: 0, previous: nil, bar: 20).isEmpty)
    }

    func testSmallestStepStillShowsAPlate() {
        let plates = LoadBarMath.plates(load: 21, previous: 20, bar: 0)
        XCTAssertEqual(plates.last, LoadPlate(kg: 1.25, tone: .added))
    }

    func testNeverMorePlatesThanFit() {
        XCTAssertLessThanOrEqual(LoadBarMath.plates(load: 600, previous: 580, bar: 20).count, LoadBarMath.mostPlates)
    }

    func testBendGrowsWithWeightAndStops() {
        XCTAssertLessThan(LoadBarMath.bend(kg: 40), LoadBarMath.bend(kg: 80))
        XCTAssertEqual(LoadBarMath.bend(kg: 120), LoadBarMath.bend(kg: 300), accuracy: 0.0001)
    }

    func testWorkoutsCompareWithTheBestBefore() {
        let first = workout(daysAgo: 7, "bench_press", kg: 60)
        let second = workout(daysAgo: 1, "bench_press", kg: 65)
        let lifted = LiftLoad.byWorkout([second, first])
        XCTAssertNil(lifted[first.id]?.first?.before)
        XCTAssertEqual(lifted[second.id]?.first?.before, 60)
        XCTAssertEqual(lifted[second.id]?.first?.isMore, true)
        XCTAssertEqual(WorkoutSummaryView.highlight(lifted[second.id] ?? [])?.liftID, "bench_press")
    }

    func testLadderKeepsOnlyTheLastSteps() {
        let points = (0..<9).map { (date: Date.now, kg: 50 + Double($0) * 2.5) }
        let steps = LiftLoad.steps(points, last: 6)
        XCTAssertEqual(steps.count, 6)
        XCTAssertEqual(steps.last?.kg, 70)
        XCTAssertEqual(steps.last?.before, 67.5)
        XCTAssertEqual(LoadLadder.level(50, in: [50, 70]), 0)
        XCTAssertEqual(LoadLadder.level(60, in: [60, 60]), 1)
    }

    func testRepRowOffersNeighboursOfLastTime() {
        XCTAssertEqual(AmountRow.values(around: 8, step: 1), [6, 7, 8, 9, 10])
        XCTAssertEqual(AmountRow.values(around: 1, step: 1), [1, 2, 3, 4, 5])
        XCTAssertTrue(AmountRow.shown(value: 20, anchor: 8, step: 1).contains(20))
    }

    func testWeeklyGoalPlates() {
        XCTAssertEqual(BarbellGoal.plates(done: 1, goal: 3).map(\.tone), [.base, .open, .open])
    }

    func testAdviceIsAlwaysOneLine() {
        XCTAssertEqual(AdviceText.line(advice: nil, offer: nil, measure: .weightReps, last: nil, easy: false), T("focus.first"))
        let last = LoggedSet(kg: 60, reps: 8, done: true)
        XCTAssertTrue(AdviceText.line(advice: nil, offer: nil, measure: .weightReps, last: last, easy: false).hasPrefix(T("focus.last")))
    }

    func testDatesAndPricesNeverBreak() {
        XCTAssertFalse(Date.now.dayMonth.contains(" "))
        XCTAssertFalse(SetPaywall.keepTogether("21,99 €").contains(" "))
    }

    func testWelcomeShowsOnceAndRisingWeights() {
        XCTAssertTrue(SetfolioRoot.showsWelcome(welcomed: false, shotQuestion: 0))
        XCTAssertFalse(SetfolioRoot.showsWelcome(welcomed: true, shotQuestion: 0))
        XCTAssertTrue(AppSettings.keys.contains(SetfolioRoot.welcomedKey))
        XCTAssertFalse(AppRecipe.questions.contains { $0.id == "welcome" })
        for unit in WeightUnit.allCases {
            let kg = WelcomeView.steps(unit: unit).map(\.kg)
            XCTAssertEqual(kg, kg.sorted())
        }
    }

    func testPaywallBarShowsTheFreeRoutines() {
        let fresh = SetPaywall.plates(own: [])
        XCTAssertEqual(fresh.count, 6)
        XCTAssertEqual(fresh.filter(\.isFree).count, FreeLimits.routines)
        // Eigene Routinen stehen vorn und kommen nicht doppelt vor.
        let own = SetPaywall.plates(own: ["Drücken", StarterPlan.all[0].title])
        XCTAssertEqual(own.first?.name, "Drücken")
        XCTAssertEqual(Set(own.map(\.name)).count, own.count)
        XCTAssertEqual(SetPaywall.plates(own: (1...9).map { "R\($0)" }).count, 6)
    }

    /// Kleine Hanteln: Mehr Gewicht heißt sichtbar größere Scheiben, auch bei gleicher größter Scheibe (70 und 90 kg).
    func testSmallBarsGrowWithTheWeight() {
        let masses = [30.0, 55, 70, 90].map { LoadBarMath.mass(bend: LoadBarMath.bend(kg: $0)) }
        XCTAssertEqual(masses, masses.sorted())
        XCTAssertEqual(Set(masses).count, masses.count)
        XCTAssertEqual(LoadBarMath.mass(bend: 1.1), 1, accuracy: 0.0001)
        XCTAssertTrue(LoadBarStyle.tile.grows && LoadBarStyle.row.grows && LoadBarStyle.step.grows)
        XCTAssertFalse(LoadBarStyle.large.grows || LoadBarStyle.goal.grows)
    }
}
