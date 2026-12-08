import XCTest
import PhotoCore
@testable import GainPlate

/// F13-Listen-weg (Masterplan Nr. 1, E10): keine Vitamin- und Mineralstoff-Liste auf „Plan fertig“.
/// Im Detail eines Lebensmittels bleiben die Werte hinter „Weitere Nährwerte“ (eine Ebene tiefer, GP-0131).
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

    func testFoodDetailKeepsMicrosOneLevelDeeper() throws {
        let source = try String(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/FoodLookupSection.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("Z2MoreNutrientsLink {"), "Detail: Werte hinter „Weitere Nährwerte“")
    }
}
