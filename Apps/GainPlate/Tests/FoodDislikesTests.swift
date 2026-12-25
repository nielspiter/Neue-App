import XCTest
@testable import GainPlate

/// Abneigungen gegen einzelne Zutaten (G-A19): meiden, aber nie einen Platz leeren.
final class FoodDislikesTests: XCTestCase {
    func testDislikedIngredientIsAvoidedWhileOthersRemain() {
        let options = WeekPlan.options(slot: .lunch, appetite: nil, excluding: [], disliked: ["lentils", "rice"])
        XCTAssertFalse(options.isEmpty)
        XCTAssertTrue(options.allSatisfy { !$0.containsDisliked(["lentils", "rice"]) })
    }

    func testDislikesNeverEmptyASlot() {
        let everything = FoodDislikes.choices
        for slot in PlanDish.Slot.allCases {
            XCTAssertFalse(WeekPlan.options(slot: slot, appetite: nil, excluding: [], disliked: everything).isEmpty)
        }
    }

    func testStorageKeepsOnlyKnownIngredientsAndHasNames() {
        XCTAssertEqual(FoodDislikes.decode("lentils,unbekannt,tofu"), ["lentils", "tofu"])
        XCTAssertEqual(FoodDislikes.encode(["tofu", "lentils"]), "lentils,tofu")
        XCTAssertFalse(FoodDislikes.choices.contains("oil"))
        XCTAssertTrue(FoodDislikes.storageKey.hasPrefix("gain."))
        for id in FoodDislikes.choices { XCTAssertNotEqual(PlanText.ingredientName(id), id, id) }
        XCTAssertNotEqual(T("dislike.footer"), "dislike.footer")
    }
}
