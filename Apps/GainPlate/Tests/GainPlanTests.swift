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

    func testOlderAnswerWithoutNewFieldsStillDecodes() throws {
        let json = #"{"is_food":true,"meal_name":"Toast","items":[],"total":{"kcal":200,"protein_g":5,"carbs_g":30,"fat_g":5},"confidence":"high","gain_tip":"","note":""}"#
        let analysis = try JSONDecoder().decode(MealAnalysis.self, from: Data(json.utf8))
        XCTAssertFalse(analysis.mixedDish)
        XCTAssertEqual(analysis.hiddenFat, "possible")
    }

    func testRangeIsWiderWhenUnsureOrMixed() {
        let sure = MealEstimate.range(kcal: 700, confidence: .high, mixedDish: false)
        let unsure = MealEstimate.range(kcal: 700, confidence: .low, mixedDish: false)
        let mixed = MealEstimate.range(kcal: 700, confidence: .high, mixedDish: true)
        XCTAssertLessThan(sure.low, 700)
        XCTAssertGreaterThan(sure.high, 700)
        XCTAssertGreaterThan(unsure.high - unsure.low, sure.high - sure.low)
        XCTAssertGreaterThan(mixed.high - mixed.low, sure.high - sure.low)
        // Auf 10 kcal gerundet: keine Scheingenauigkeit.
        XCTAssertEqual(sure.low.truncatingRemainder(dividingBy: 10), 0)
        XCTAssertEqual(sure.high.truncatingRemainder(dividingBy: 10), 0)
    }

    func testHiddenFatAddsOilCalories() {
        XCTAssertEqual(HiddenFat.none.extraKcal, 0)
        XCTAssertEqual(HiddenFat.little.extraKcal, 90)
        XCTAssertEqual(HiddenFat.lot.extraFat, 20)
    }

    func testFillUpSuggestionsFitTheGap() {
        let ideas = FillUpFood.suggestions(remainingKcal: 500, remainingProtein: 10, appetite: nil)
        XCTAssertFalse(ideas.isEmpty)
        XCTAssertLessThanOrEqual(ideas.count, 3)
        XCTAssertTrue(ideas.allSatisfy { $0.kcal <= 650 })
        XCTAssertTrue(FillUpFood.suggestions(remainingKcal: 40, remainingProtein: 0, appetite: nil).isEmpty)
        // Gleiche Lücke, gleiche Vorschläge.
        XCTAssertEqual(ideas, FillUpFood.suggestions(remainingKcal: 500, remainingProtein: 10, appetite: nil))
    }

    func testSmallAppetitePrefersEasyFoods() {
        let ideas = FillUpFood.suggestions(remainingKcal: 900, remainingProtein: 40, appetite: "hard")
        XCTAssertTrue(ideas.allSatisfy(\.easy))
    }

    func testPlanKeepsAppetiteAnswer() {
        let plan = GainPlan.make(from: answers(["weight": "60", "height": "175", "appetite": "hard"]))
        XCTAssertEqual(plan.appetite, "hard")
    }
}
