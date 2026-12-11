import XCTest
import PhotoCore
@testable import GainPlate

/// F13-ganz-weg (Masterplan Nr. 1, E10): keine Vitamin- und Mineralstoff-Liste in Stufe 2, weder auf „Plan fertig“
/// noch im Detail eines Lebensmittels.
final class Z2Gp0193VitaminListsTests: XCTestCase {
    func testPlanRevealShowsNoMicroList() {
        XCTAssertFalse(Z2PlanMicros.enabled)
        let d = UserDefaults(suiteName: "z2gp0193-" + UUID().uuidString)!
        let input = OnboardingAnswers(values: [
            "goal": NewQuestionnaire.buildRaw, "sex": "male", "birthYear": "1995", "height": "180", "weight": "70",
            "activity": "medium", "trainingDays": "4", "edHistory": "no", "target": "75"
        ])
        let plan = GainPlan.make(from: NewQuestionnaire.planAnswers(input))
        XCTAssertFalse(Z2PlanMicros.shows(plan: plan, on: true, defaults: d))
    }

    func testFoodDetailShowsNoMicrosInStage2() throws {
        let source = try String(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/FoodLookupSection.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("if Z2Vitamins.showsInFoodDetail { microSection }"), "Stufe 2: Liste nur über die Regel")
        XCTAssertFalse(Z2Vitamins.showsInFoodDetail, "F13 ganz weg: auch im Detail keine Liste")
    }
}
