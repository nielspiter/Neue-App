import XCTest
@testable import GainPlate

/// GP-0291 (Soll-Video 9.12.2026, Paket 3): „Heute“ als Kalorien-Bilanz. Regeln ohne Bildschirm: Lage zum Soll mit den
/// bisherigen Grenzen, Verbrauch ohne Doppelzählung, Test-Schalter für A/B/C, Wasser und Zusatz-Nährwerte ab Werk aus.
final class Z2Gp0291BalanceTests: XCTestCase {

    private func defaults() -> UserDefaults {
        let suite = "gp291-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        return d
    }

    private func summary(eaten kcal: Double, goal: Double, budget: Bool = false, estimate: Bool = false) -> NewTodaySummary {
        var targets = DayTargets.make(plan: nil, on: Date(timeIntervalSince1970: 1_765_000_000))
        targets.kcal = goal
        return NewTodaySummary(eaten: Nutrients(kcal: kcal, protein: 120, carbs: 200, fat: 60), targets: targets,
                               left: .open(max(goal - kcal, 0)), hasEstimates: estimate, mealCount: 2, isBudget: budget)
    }

    func testStateUsesExistingThresholds() {
        // Zunehmen: im Ziel von 95 % bis 115 %.
        XCTAssertEqual(Z2Balance.state(eaten: 2_000, goal: 2_500, isBudget: false), .under)
        XCTAssertEqual(Z2Balance.state(eaten: 2_375, goal: 2_500, isBudget: false), .inTarget)
        XCTAssertEqual(Z2Balance.state(eaten: 2_875, goal: 2_500, isBudget: false), .inTarget)
        XCTAssertEqual(Z2Balance.state(eaten: 2_900, goal: 2_500, isBudget: false), .over)
        // Budget: im Ziel nur bis 105 %.
        XCTAssertEqual(Z2Balance.state(eaten: 2_700, goal: 2_500, isBudget: true), .over)
        XCTAssertEqual(Z2Balance.state(eaten: 2_600, goal: 2_500, isBudget: true), .inTarget)
        // Ohne Soll nie „im Ziel“.
        XCTAssertEqual(Z2Balance.state(eaten: 500, goal: 0, isBudget: false), .under)
    }

    func testDeltaIsGoalMinusEatenAndBurnedDoesNotChangeIt() {
        let values = Z2Balance.values(summary: summary(eaten: 1_800, goal: 2_500), exercises: [], healthBurned: 400,
                                      steps: 8_000, showsKcal: true)
        XCTAssertEqual(values.delta, 700, accuracy: 0.001, "Verbrauch wird nicht aufs Soll gerechnet (E10)")
        XCTAssertEqual(values.burned, 400)
        XCTAssertEqual(values.steps, 8_000)
    }

    func testBurnedPrefersHealthAndFallsBackToExercises() {
        let run = ExerciseEntry(kind: .running, minutes: 30, intensity: .moderate, kcal: 300)
        let walk = ExerciseEntry(kind: .walking, minutes: 20, intensity: .light, kcal: 80)
        let withHealth = Z2Balance.values(summary: summary(eaten: 1_000, goal: 2_000), exercises: [run, walk],
                                          healthBurned: 520, steps: nil, showsKcal: true)
        XCTAssertEqual(withHealth.burned, 520, "Apple Health enthält die Trainings schon, nicht doppelt zählen")
        XCTAssertEqual(withHealth.activities.count, 2)
        let withoutHealth = Z2Balance.values(summary: summary(eaten: 1_000, goal: 2_000), exercises: [run, walk],
                                             healthBurned: nil, steps: nil, showsKcal: true)
        XCTAssertEqual(withoutHealth.burned, 380)
        let none = Z2Balance.values(summary: summary(eaten: 1_000, goal: 2_000), exercises: [], healthBurned: nil,
                                    steps: nil, showsKcal: true)
        XCTAssertNil(none.burned)
    }

    func testNoKcalWhenNumbersAreHidden() {
        let run = ExerciseEntry(kind: .running, minutes: 30, intensity: .moderate, kcal: 300)
        let values = Z2Balance.values(summary: summary(eaten: 1_000, goal: 2_000), exercises: [run], healthBurned: 500,
                                      steps: nil, showsKcal: false)
        XCTAssertNil(values.burned)
        XCTAssertNil(values.activities.first?.kcal)
        XCTAssertEqual(values.activities.first?.minutes, 30)
    }

    func testEstimatesAreRoundedLikeEverywhere() {
        let values = Z2Balance.values(summary: summary(eaten: 1_234, goal: 2_000, estimate: true), exercises: [],
                                      healthBurned: nil, steps: nil, showsKcal: true)
        XCTAssertEqual(values.eaten, ApproxDisplay.kcal(1_234))
        XCTAssertTrue(values.hasEstimates)
    }

    func testDeltaTextAlwaysHasWords() {
        let under = Z2Balance.values(summary: summary(eaten: 1_000, goal: 2_000), exercises: [], healthBurned: nil,
                                     steps: nil, showsKcal: true)
        XCTAssertFalse(Z2Balance.deltaText(under).isEmpty)
        let over = Z2Balance.values(summary: summary(eaten: 3_000, goal: 2_000, budget: true), exercises: [],
                                    healthBurned: nil, steps: nil, showsKcal: true)
        XCTAssertNotEqual(Z2Balance.deltaText(under), Z2Balance.deltaText(over))
        XCTAssertEqual(over.state.symbol, "arrow.up.right")
        XCTAssertFalse(Z2Balance.accessibilityText(over).isEmpty)
    }

    func testVariantSwitchDefaultsToA() {
        let d = defaults()
        XCTAssertEqual(Z2Balance.variant(defaults: d), .a)
        d.set("b", forKey: Z2Balance.variantKey)
        XCTAssertEqual(Z2Balance.variant(defaults: d), .b)
        d.set("x", forKey: Z2Balance.variantKey)
        XCTAssertEqual(Z2Balance.variant(defaults: d), .a)
    }

    func testExtrasHiddenByDefaultButSwitchable() {
        let d = defaults()
        XCTAssertTrue(Z2Balance.hidesExtras(defaults: d))
        d.set(false, forKey: Z2Balance.hidesExtrasKey)
        XCTAssertFalse(Z2Balance.hidesExtras(defaults: d))
    }

    func testShareIsBounded() {
        let values = Z2Balance.values(summary: summary(eaten: 9_000, goal: 2_000), exercises: [], healthBurned: nil,
                                      steps: nil, showsKcal: true)
        XCTAssertEqual(values.share, 1.5)
    }
}
