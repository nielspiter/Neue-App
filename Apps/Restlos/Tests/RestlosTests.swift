import XCTest
@testable import Restlos

final class RestlosTests: XCTestCase {
    func testDemoDecodes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFridge", withExtension: "json"))
        let analysis = try JSONDecoder().decode(FridgeAnalysis.self, from: Data(contentsOf: url))
        XCTAssertTrue(analysis.isFoodScene)
        XCTAssertEqual(analysis.recipes.count, 3)
        XCTAssertFalse(analysis.recipes[0].steps.isEmpty)
        XCTAssertTrue(analysis.ingredients.contains { $0.useWithinDays <= 2 })
    }

    func testOldAnswerWithoutShelfLifeStillDecodes() throws {
        let json = #"{"name":"Milch","amount":"1 l"}"#.data(using: .utf8)!
        let item = try JSONDecoder().decode(Ingredient.self, from: json)
        XCTAssertEqual(item.category, "other")
        XCTAssertEqual(item.useWithinDays, 5)
        XCTAssertEqual(item.estValue, 0)
    }

    func testUrgency() {
        XCTAssertEqual(Pantry.urgency(daysLeft: -1), .expired)
        XCTAssertEqual(Pantry.urgency(daysLeft: 0), .today)
        XCTAssertEqual(Pantry.urgency(daysLeft: 2), .soon)
        XCTAssertEqual(Pantry.urgency(daysLeft: 3), .fine)
    }

    func testMatching() {
        XCTAssertTrue(Pantry.matches("Eier", "eier"))
        XCTAssertTrue(Pantry.matches("Reis", "Reis vom Vortag"))
        XCTAssertTrue(Pantry.matches("Möhren", "mohren"))
        XCTAssertFalse(Pantry.matches("Feta", "Zucchini"))
        XCTAssertFalse(Pantry.matches("", "Zucchini"))
    }

    func testMergeDoesNotDuplicateAndKeepsEarlierDate() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let existing = PantryItem(name: "Feta", amount: "1 Packung", category: "dairy",
                                  useBy: now.addingTimeInterval(86_400), estValue: 1.2, addedAt: now)
        let result = Pantry.merge([
            Ingredient(name: "feta", amount: "1/2 Packung", category: "dairy", useWithinDays: 5, estValue: 1),
            Ingredient(name: "Spinat", amount: "", category: "produce", useWithinDays: 2, estValue: 1.5)
        ], into: [existing], now: now)
        XCTAssertEqual(result.refreshed, 1)
        XCTAssertEqual(result.new.map(\.name), ["Spinat"])
        XCTAssertEqual(existing.useBy, now.addingTimeInterval(86_400))
        XCTAssertEqual(existing.amount, "1/2 Packung")
    }

    func testBalance() {
        let a = PantryItem(name: "A", amount: "", category: "other", useBy: .now, estValue: 2)
        a.usedAt = .now
        let b = PantryItem(name: "B", amount: "", category: "other", useBy: .now, estValue: 1)
        b.discardedAt = .now
        let c = PantryItem(name: "C", amount: "", category: "other", useBy: .now, estValue: 5)
        let balance = Pantry.balance([a, b, c])
        XCTAssertEqual(balance.usedCount, 1)
        XCTAssertEqual(balance.wastedCount, 1)
        XCTAssertEqual(balance.usedValue, 2)
        XCTAssertEqual(balance.rescueRate, 0.5)
    }

    func testTimerMinutes() {
        XCTAssertEqual(Pantry.timerMinutes(in: "In der Pfanne 4 Minuten anbraten."), 4)
        XCTAssertEqual(Pantry.timerMinutes(in: "Bake for 20 minutes."), 20)
        XCTAssertEqual(Pantry.timerMinutes(in: "8-10 Min. köcheln lassen"), 8)
        XCTAssertNil(Pantry.timerMinutes(in: "Zucchini würfeln."))
        XCTAssertNil(Pantry.timerMinutes(in: "Ofen auf 200 Grad vorheizen."))
    }

    func testAllergyCheck() {
        let idea = RecipeIdea(title: "Omelett", minutes: 10, difficulty: "easy", servings: 1, uses: ["Eier", "Feta"],
                              missing: [], steps: ["Eier verquirlen."], kcalPerServing: 300)
        XCTAssertEqual(Set(AllergyCheck.hits(in: idea, allergies: ["eggs", "lactose", "nuts"])), ["eggs", "lactose"])
        let soup = RecipeIdea(title: "Bohnen-Eintopf", minutes: 20, difficulty: "easy", servings: 2, uses: ["Bohnen"],
                              missing: [], steps: ["Kurz einweichen."], kcalPerServing: 300)
        XCTAssertTrue(AllergyCheck.hits(in: soup, allergies: ["eggs"]).isEmpty, "'einweichen' ist kein Ei")
    }

    func testGrouping() {
        let a = RecipeIdea(title: "A", minutes: 1, difficulty: "easy", servings: 1, uses: [], missing: ["x", "y"], steps: [], kcalPerServing: 0)
        let b = RecipeIdea(title: "B", minutes: 1, difficulty: "easy", servings: 1, uses: [], missing: [], steps: [], kcalPerServing: 0)
        let c = RecipeIdea(title: "C", minutes: 1, difficulty: "easy", servings: 1, uses: [], missing: ["x"], steps: [], kcalPerServing: 0)
        let g = [a, b, c].groupedByMissing()
        XCTAssertEqual(g.complete.map(\.title), ["B"])
        XCTAssertEqual(g.needsShopping.map(\.title), ["C", "A"])
    }

    func testKcalShownAsRange() {
        let idea = RecipeIdea(title: "Pfanne", minutes: 15, difficulty: "easy", servings: 2, uses: [], missing: [], steps: [], kcalPerServing: 523)
        XCTAssertEqual(idea.kcalRange.low, 410)
        XCTAssertEqual(idea.kcalRange.high, 630)
        let none = RecipeIdea(title: "?", minutes: 1, difficulty: "easy", servings: 1, uses: [], missing: [], steps: [], kcalPerServing: 0)
        XCTAssertEqual(none.kcalText, T("recipe.kcal.unknown"))
    }

    func testDietCheckCatchesAnimalProducts() {
        let salad = RecipeIdea(title: "Gurkensalat", minutes: 10, difficulty: "easy", servings: 2,
                               uses: ["Gurke", "Joghurt", "Dill"], missing: [], steps: [], kcalPerServing: 120)
        XCTAssertEqual(DietCheck.conflicts(in: salad, diet: "vegan"), ["Joghurt"])
        XCTAssertTrue(DietCheck.conflicts(in: salad, diet: "vegetarian").isEmpty)
        XCTAssertTrue(DietCheck.conflicts(in: salad, diet: "all").isEmpty)
        let plant = RecipeIdea(title: "Bowl", minutes: 10, difficulty: "easy", servings: 1,
                               uses: ["Haferdrink", "Sojajoghurt", "Petersilie, gehackt", "Gemüsebrühe"], missing: [], steps: [], kcalPerServing: 300)
        XCTAssertTrue(DietCheck.conflicts(in: plant, diet: "vegan").isEmpty)
        let ham = RecipeIdea(title: "Nudeln", minutes: 10, difficulty: "easy", servings: 1,
                             uses: ["Nudeln", "Schinken"], missing: [], steps: [], kcalPerServing: 500)
        XCTAssertEqual(DietCheck.conflicts(in: ham, diet: "vegetarian"), ["Schinken"])
        // Tierprodukt nur in den Schritten wird auch gefunden.
        let soup = RecipeIdea(title: "Suppe", minutes: 20, difficulty: "easy", servings: 2,
                              uses: ["Kartoffeln", "Lauch"], missing: [],
                              steps: ["Gemüse kochen", "Mit einem Schuss Sahne verfeinern"], kcalPerServing: 250)
        XCTAssertFalse(DietCheck.conflicts(in: soup, diet: "vegan").isEmpty)
        XCTAssertTrue(DietCheck.conflicts(in: soup, diet: "vegetarian").isEmpty)
    }

    func testStaplesParsing() {
        XCTAssertEqual(Staples.parse("Salz, Öl,, salz\nReis "), ["Salz", "Öl", "Reis"])
        XCTAssertTrue(Staples.parse("  ").isEmpty)
    }
}
