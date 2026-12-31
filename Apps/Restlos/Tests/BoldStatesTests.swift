import Foundation
import PhotoCore
import XCTest
@testable import Restlos

/// Neue Gestaltung: „Kein Rezept passt zu dir“ und „Gerettet“ ohne Gerettetes.
@MainActor
final class BoldStatesTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func recipe(_ title: String, uses: [String], animal: [String] = [], allergens: [String] = []) -> RecipeIdea {
        RecipeIdea(title: title, minutes: 10, difficulty: "easy", servings: 2, uses: uses, missing: [], steps: [], kcalPerServing: 300,
                   animalProducts: animal, allergens: allergens)
    }

    private func item(_ name: String, _ days: Int) -> PantryItem {
        let useBy: Date = TextLanguage.calendar.date(byAdding: .day, value: days, to: now) ?? now
        return PantryItem(name: name, amount: "", category: "produce", useBy: useBy, estValue: 1, addedAt: now)
    }

    // MARK: Kein Rezept passt

    func testReasonsNameDietAndAllergyOnce() {
        let recipes: [RecipeIdea] = [recipe("Reispfanne", uses: ["Reis", "Eier", "Feta"], animal: ["Eier", "Feta"]),
                                     recipe("Omelett", uses: ["Eier"], animal: ["Eier"]),
                                     recipe("Pasta", uses: ["Zucchini"], allergens: ["gluten"])]
        let found: [String] = HiddenReasons.found(recipes, diet: "vegan", allergies: ["gluten"], language: "de")
        XCTAssertTrue(found.contains("Eier"))
        XCTAssertTrue(found.contains("Feta"))
        XCTAssertTrue(found.contains(T("q.allergies.gluten")))
        XCTAssertEqual(Set(found.map { $0.lowercased() }).count, found.count, "nichts doppelt")
        XCTAssertEqual(HiddenReasons.found(recipes, diet: nil, allergies: [], language: "de"), [])
    }

    func testMarksOnlyWhatTheNameShows() {
        let recipes: [RecipeIdea] = [recipe("Reispfanne", uses: ["Reis", "Eier", "Feta"], animal: ["Eier", "Feta"])]
        func isOut(_ name: String, _ diet: String?) -> Bool {
            HiddenReasons.leavesOut(name, recipes: recipes, diet: diet, allergies: [], language: "de")
        }
        XCTAssertTrue(isOut("Eier", "vegan"))
        XCTAssertTrue(isOut("Feta", "vegan"))
        XCTAssertFalse(isOut("Zucchini", "vegan"))
        XCTAssertFalse(isOut("Eier", "vegetarian"))
    }

    func testProfileLineAndTitle() {
        XCTAssertEqual(HiddenReasons.profile(diet: "vegan", allergies: []), T("q.diet.vegan"))
        XCTAssertEqual(HiddenReasons.profile(diet: "vegan", allergies: ["gluten"]),
                       T("q.diet.vegan") + ", " + T("result.refresh.without", T("q.allergies.gluten")))
        XCTAssertEqual(HiddenReasons.title(count: 1), T("hidden.title.one"))
        XCTAssertTrue(HiddenReasons.title(count: 3).contains("3"))
    }

    /// Die Startwerte für das Bildschirmfoto blenden wirklich alle Beispiel-Rezepte aus.
    func testExampleForThePictureHidesEverything() throws {
        let demo = try XCTUnwrap(DemoData.analysis())
        XCTAssertTrue(ResultPlan(demo, diet: "vegan", allergies: ["gluten"]).allHidden)
    }

    // MARK: Noch nichts gerettet

    /// Das Dringendste zuerst, höchstens drei; Abgelaufenes, Gegessenes und Weggeworfenes wird nie vorgeschlagen.
    func testFirstRescueStartsWithTheMostUrgent() {
        let eaten: PantryItem = item("Reis", 0)
        eaten.usedAt = now
        let wasted: PantryItem = item("Brot", 0)
        wasted.discardedAt = now
        let all: [PantryItem] = [item("Eier", 9), item("Joghurt", -1), eaten, wasted, item("Feta", 1), item("Spinat", 0), item("Zucchini", 2)]
        XCTAssertEqual(FirstRescue.items(all, now: now).map(\.name), ["Spinat", "Feta", "Zucchini"])
        XCTAssertEqual(FirstRescue.items([item("Joghurt", -2)], now: now).count, 0)
    }

    func testDayWords() {
        XCTAssertTrue(FirstRescue.dayText(0).hasPrefix(T("timeline.today")))
        XCTAssertTrue(FirstRescue.dayText(1).hasPrefix(T("timeline.tomorrow")))
        XCTAssertEqual(FirstRescue.dayText(4), T("days.n", 4))
    }

    /// Der Startwert zählt nur zusammen mit den Beispieldaten.
    func testPictureSwitchNeedsExampleData() throws {
        let suite: String = "restlos.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("none", forKey: "shotRescued")
        XCTAssertFalse(FirstRescue.isShot(defaults))
        defaults.set(true, forKey: "seedDemo")
        XCTAssertTrue(FirstRescue.isShot(defaults))
    }
}
