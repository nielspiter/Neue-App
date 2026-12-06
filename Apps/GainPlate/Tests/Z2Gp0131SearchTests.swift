import XCTest
@testable import GainPlate

/// GP-0131 (Inventar Nr. 57, 61, 62): Vorschläge in der Suche, Portionen als Bruch oder Dezimalzahl – nur Stufe 2.
final class Z2Gp0131SearchTests: XCTestCase {
    private func defaults(stage2: Bool, newSurface: Bool = true) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0131b-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    func testOnlyStage2OfNewSurface() {
        XCTAssertTrue(Z2SearchExtras.isOn(defaults: defaults(stage2: true)))
        XCTAssertFalse(Z2SearchExtras.isOn(defaults: defaults(stage2: false)))
        XCTAssertFalse(Z2SearchExtras.isOn(defaults: defaults(stage2: true, newSurface: false)))
    }

    // MARK: Nr. 57 Vorschläge

    func testEverySuggestionExistsWithServing() {
        let all = BasicFoods.load()
        XCTAssertFalse(all.isEmpty, "Tabelle BasicFoods.json fehlt")
        let ids = Set(all.map(\.id))
        for id in Z2SearchExtras.suggestionIDs {
            XCTAssertTrue(ids.contains(id), "Vorschlag \(id) fehlt in der Tabelle")
            XCTAssertGreaterThan(all.first { $0.id == id }?.serving ?? 0, 0, "\(id) ohne Portion")
        }
        let picked = Z2SearchExtras.suggestions(from: all, diet: nil)
        XCTAssertEqual(picked.count, Z2SearchExtras.suggestionLimit)
        XCTAssertEqual(picked.map(\.id), Array(Z2SearchExtras.suggestionIDs.prefix(Z2SearchExtras.suggestionLimit)))
    }

    func testSuggestionsFollowDiet() {
        let all = BasicFoods.load()
        let vegan = Z2SearchExtras.suggestions(from: all, diet: "vegan")
        XCTAssertFalse(vegan.isEmpty)
        for food in vegan { XCTAssertTrue(BasicFoods.fits(food.group, diet: "vegan"), food.id) }
        XCTAssertFalse(vegan.contains { $0.id == "egg" })
        XCTAssertFalse(vegan.contains { $0.id == "chickenbreastcooked" })
    }

    func testNoTableNoSuggestions() {
        XCTAssertEqual(Z2SearchExtras.suggestions(from: [], diet: nil), [])
    }

    func testSuggestionDetailUsesDataValues() throws {
        let banana = try XCTUnwrap(BasicFoods.load().first { $0.id == "banana" }).product(language: "de")
        let kcal = Int(banana.amount(grams: banana.defaultGrams).kcal)
        let detail = Z2SearchExtras.suggestionDetail(banana)
        XCTAssertTrue(detail.contains("\(kcal) kcal"), detail)
        XCTAssertTrue(detail.contains(banana.amountText(banana.defaultGrams)), detail)
        XCTAssertFalse(detail.contains("ca."), "Werte aus der Tabelle sind keine Schätzung")
    }

    // MARK: Nr. 62 Portionen

    func testServingsAndGrams() {
        XCTAssertNil(Z2SearchExtras.servings(grams: nil, serving: 30))
        XCTAssertNil(Z2SearchExtras.servings(grams: 60, serving: nil))
        XCTAssertNil(Z2SearchExtras.servings(grams: 60, serving: 0))
        XCTAssertEqual(Z2SearchExtras.servings(grams: 45, serving: 30), 1.5)
        XCTAssertEqual(Z2SearchExtras.grams(servings: 1.5, serving: 30), 45)
        XCTAssertEqual(Z2SearchExtras.grams(servings: 1.0 / 3.0, serving: 30), 10)
        XCTAssertEqual(Z2SearchExtras.grams(servings: 99, serving: 10), 200, "höchstens 20 Portionen")
        XCTAssertEqual(Z2SearchExtras.grams(servings: -1, serving: 10), 0)
    }

    func testSplitAndFractionText() {
        XCTAssertEqual(Z2SearchExtras.split(1.5).whole, 1)
        XCTAssertEqual(Z2SearchExtras.split(1.5).fraction, 0.5)
        XCTAssertEqual(Z2SearchExtras.split(2.95).whole, 3)
        XCTAssertEqual(Z2SearchExtras.split(2.95).fraction, 0)
        XCTAssertEqual(Z2SearchExtras.text(1.5, mode: .fraction), "1 ½")
        XCTAssertEqual(Z2SearchExtras.text(0.25, mode: .fraction), "¼")
        XCTAssertEqual(Z2SearchExtras.text(2, mode: .fraction), "2")
        XCTAssertEqual(Z2SearchExtras.text(2.0 / 3.0, mode: .fraction), "⅔")
        XCTAssertEqual(Z2SearchExtras.text(0, mode: .fraction), "0")
        XCTAssertEqual(Z2SearchExtras.text(1.5, mode: .decimal, locale: Locale(identifier: "de_DE")), "1,5")
        XCTAssertEqual(Z2SearchExtras.text(1.5, mode: .decimal, locale: Locale(identifier: "en_US")), "1.5")
        XCTAssertEqual(Z2SearchExtras.servings(whole: 2, fraction: 0.74), 2.75)
        XCTAssertEqual(Z2SearchExtras.servings(whole: -3, fraction: 0), 0)
    }

    func testTapTargets() {
        XCTAssertGreaterThanOrEqual(Z2SearchExtras.minTap, 44)
    }

    func testTextsInBothLanguages() throws {
        for language in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                    subdirectory: nil, localization: language), language)
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
            for key in Z2SearchExtras.keys {
                let text = try XCTUnwrap(table[key], "\(language): \(key)")
                XCTAssertFalse(text.isEmpty, "\(language): \(key)")
            }
        }
    }
}
