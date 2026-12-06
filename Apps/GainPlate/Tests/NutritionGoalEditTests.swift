import XCTest
import PhotoCore
@testable import GainPlate

/// Neue Oberfläche, Tagesziele: Die vier Werte gehen nach jeder Änderung auf (4/4/9), Grenzen wie im Profil.
final class NutritionGoalEditTests: XCTestCase {
    private typealias V = NutritionGoalEdit.Values
    private let start = V(kcal: 2800, protein: 140, carbs: 380, fat: 80)

    private func adds(_ v: V, file: StaticString = #filePath, line: UInt = #line) {
        let sum = v.protein * 4 + v.carbs * 4 + v.fat * 9
        XCTAssertLessThanOrEqual(abs(sum - v.kcal), 4, "Werte gehen nicht auf: \(v)", file: file, line: line)
    }

    func testKcalChangeMovesCarbs() {
        let v = NutritionGoalEdit.applying(.kcal, 3000, to: start)
        XCTAssertEqual(v.kcal, 3000)
        XCTAssertEqual(v.protein, 140)
        XCTAssertEqual(v.fat, 80)
        XCTAssertEqual(v.carbs, 430)
        adds(v)
    }

    func testProteinChangeMovesCarbs() {
        let v = NutritionGoalEdit.applying(.protein, 180, to: start)
        XCTAssertEqual(v.kcal, 2800)
        XCTAssertEqual(v.carbs, 340)
        adds(v)
    }

    func testCarbsAndFatChangeMoveKcal() {
        let c = NutritionGoalEdit.applying(.carbs, 400, to: start)
        XCTAssertEqual(c.kcal, 2880) // 140·4 + 400·4 + 80·9
        let f = NutritionGoalEdit.applying(.fat, 90, to: start)
        XCTAssertEqual(f.kcal, 2890) // 140·4 + 380·4 + 90·9
        adds(c); adds(f)
    }

    func testLimitsHold() {
        let low = NutritionGoalEdit.applying(.kcal, 200, to: start)
        XCTAssertEqual(low.kcal, ProgramRules.kcalRange.lowerBound)
        XCTAssertGreaterThanOrEqual(low.carbs, 0)
        adds(low)
        let high = NutritionGoalEdit.applying(.carbs, 5000, to: start)
        XCTAssertLessThanOrEqual(high.kcal, ProgramRules.kcalRange.upperBound)
        adds(high)
        let protein = NutritionGoalEdit.applying(.protein, 1000, to: start)
        XCTAssertEqual(protein.protein, 300)
    }

    func testTooLittleKcalLowersFatNotProtein() {
        let v = NutritionGoalEdit.applying(.kcal, 1500, to: V(kcal: 2800, protein: 300, carbs: 100, fat: 100))
        XCTAssertEqual(v.protein, 300)
        XCTAssertEqual(v.carbs, 0)
        XCTAssertLessThan(v.fat, 100)
        XCTAssertLessThanOrEqual(v.protein * 4 + v.fat * 9, 1500)
    }

    func testApplyWritesPlan() {
        let year = Calendar.current.component(.year, from: .now) - 25
        let plan = GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year), "height": "180", "weight": "65", "target": "75"
        ]))
        let next = NutritionGoalEdit.applying(.kcal, plan.kcalTarget + 200, to: NutritionGoalEdit.values(plan))
        let p = NutritionGoalEdit.apply(next, to: plan)
        XCTAssertEqual(p.kcalTarget, next.kcal)
        XCTAssertEqual(p.carbsTarget, next.carbs)
        XCTAssertEqual(NutritionGoalEdit.values(p), next)
    }

    /// D15: gespeicherte Tagesziele wirken sofort auf „Heute“ (gleicher Weg wie die App: Plan → DayTargets).
    func testSavedGoalsReachToday() {
        let year = Calendar.current.component(.year, from: .now) - 25
        let plan = GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year), "height": "180", "weight": "65", "target": "75"
        ]))
        // Ausgangswerte erst einmal ausgeglichen speichern (der Plan selbst muss nicht genau 4/4/9 aufgehen).
        let start = NutritionGoalEdit.apply(NutritionGoalEdit.applying(.kcal, plan.kcalTarget, to: NutritionGoalEdit.values(plan)),
                                            to: plan)
        let before = NewTodaySummary.make(plan: start, meals: [], day: .now)
        let next = NutritionGoalEdit.applying(.protein, start.proteinTarget + 20, to: NutritionGoalEdit.values(start))
        let after = NewTodaySummary.make(plan: NutritionGoalEdit.apply(next, to: start), meals: [], day: .now)
        XCTAssertEqual(after.targets.kcal, before.targets.kcal, accuracy: 0.5)
        XCTAssertEqual((after.targetAmount(.protein) ?? 0) - (before.targetAmount(.protein) ?? 0), 20, accuracy: 0.5)
        XCTAssertEqual((after.targetAmount(.carbs) ?? 0) - (before.targetAmount(.carbs) ?? 0), -20, accuracy: 0.5)
    }
}
