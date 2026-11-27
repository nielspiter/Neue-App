import XCTest
import PhotoCore
@testable import GainPlate

final class GainPlanTests: XCTestCase {
    private func answers(_ values: [String: String]) -> OnboardingAnswers {
        OnboardingAnswers(values: values)
    }

    func testTypicalMalePlan() {
        let year = Calendar.current.component(.year, from: .now) - 25
        let plan = GainPlan.make(from: answers([
            "goal": "muscle", "sex": "male", "birthYear": String(year), "height": "180",
            "weight": "65", "target": "72", "activity": "medium", "trainingDays": "4"
        ]))
        // Grundumsatz 10*65 + 6.25*180 - 5*25 + 5 = 1655; * 1.55 = 2565; + 300 = ~2870
        XCTAssertEqual(plan.kcalTarget, 2870, accuracy: 20)
        XCTAssertEqual(plan.proteinTarget, 117)
        XCTAssertEqual(plan.weeklyGainKg, 0.25)
        XCTAssertEqual(plan.weeksToGoal, 28)
        XCTAssertFalse(plan.lowBMI)
        XCTAssertFalse(plan.edCaution)
    }

    func testTargetBelowCurrentIsRaised() {
        let plan = GainPlan.make(from: answers(["weight": "70", "target": "60", "height": "175"]))
        XCTAssertEqual(plan.targetWeight, 73)
    }

    func testTargetCappedAtHealthyBMI() {
        let plan = GainPlan.make(from: answers(["weight": "60", "target": "120", "height": "170"]))
        XCTAssertLessThanOrEqual(GainPlan.bmi(weight: plan.targetWeight, heightCm: 170), 27.01)
    }

    func testLowBMIAndEDFlags() {
        let plan = GainPlan.make(from: answers(["weight": "45", "height": "175", "edHistory": "skip"]))
        XCTAssertTrue(plan.lowBMI)
        XCTAssertTrue(plan.edCaution)
    }

    func testMacrosAddUp() {
        let plan = GainPlan.make(from: answers(["weight": "70", "height": "178", "sex": "female"]))
        let kcalFromMacros = plan.proteinTarget * 4 + plan.carbsTarget * 4 + plan.fatTarget * 9
        XCTAssertEqual(kcalFromMacros, plan.kcalTarget, accuracy: 15)
    }

    func testMealAnalysisDecodesProxyFormat() throws {
        let url = Bundle(for: Self.self).url(forResource: "DemoMeal", withExtension: "json")
            ?? Bundle.main.url(forResource: "DemoMeal", withExtension: "json")
        let data = try Data(contentsOf: try XCTUnwrap(url))
        let analysis = try JSONDecoder().decode(MealAnalysis.self, from: data)
        XCTAssertTrue(analysis.isFood)
        XCTAssertEqual(analysis.items.count, 4)
        XCTAssertEqual(analysis.total.kcal, analysis.items.reduce(0) { $0 + $1.kcal }, accuracy: 1)
    }
}
