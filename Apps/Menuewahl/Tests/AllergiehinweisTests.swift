import XCTest
@testable import Menuewahl

/// „Enthält“, „möglich“ oder „unklar“ je Gericht, mit dem Wort der Karte.
final class AllergiehinweisTests: XCTestCase {
    private func dish(_ name: String, contains: [String] = [], watchOut: [String] = []) -> TopDish {
        TopDish(rank: 1, dish: name, originalName: name, price: 9.5, fitScore: 90, why: "", tags: [], kcalLow: 400, kcalHigh: 600, protein: "high",
                orderTips: [], orderPhrase: "", orderPhraseTranslation: "", watchOut: watchOut, contains: contains, printedDescription: "", codes: [])
    }

    private func menu(_ top: [TopDish] = [], fits: [DishFit] = [], legend: [Kuerzel] = []) -> MenuAnalysis {
        MenuAnalysis(isMenu: true, restaurant: RestaurantInfo(name: "A", cuisine: "", menuLanguage: "de"), currency: "EUR", top: top, avoid: [],
                     allergenNote: "", tip: "", dishesRead: fits.map(\.name), dishFits: fits, legend: legend)
    }

    private func profile(_ restrictions: Restriction..., others: [String] = []) -> DinerProfile {
        DinerProfile(goal: .balanced, restrictions: restrictions, otherAllergies: others)
    }

    private func hints(_ name: String, _ person: DinerProfile, in analysis: MenuAnalysis? = nil) -> [Allergiehinweis] {
        (analysis ?? menu()).allergiehinweise(name: name, profile: person)
    }

    func testWordOnTheCardMeansContains() {
        XCTAssertEqual(hints("Salat mit Mandeln", profile(.nuts)), [Allergiehinweis(stufe: .enthaelt, allergie: "nuts", wort: "Mandeln")])
        let described = menu(fits: [DishFit(name: "Hausteller", fit: "ok", printedDescription: "Reis, geröstete Walnüsse")])
        XCTAssertEqual(hints("Hausteller", profile(.nuts), in: described).first?.wort, "Walnüsse")
    }

    func testUsualIngredientGuessAndTracesMeanPossible() {
        XCTAssertEqual(hints("Trofie al pesto", profile(.nuts)), [Allergiehinweis(stufe: .moeglich, allergie: "nuts", wort: "pesto")])
        XCTAssertEqual(hints("Eis, kann Spuren von Erdnüssen enthalten", profile(.peanuts)).first?.stufe, .moeglich)
        let watched = menu([dish("Salat des Hauses", watchOut: ["Walnüsse"])])
        XCTAssertEqual(hints("Salat des Hauses", profile(.nuts), in: watched), [Allergiehinweis(stufe: .moeglich, allergie: "nuts", wort: "Walnüsse")])
        let guessed = menu([dish("Salat des Hauses", contains: ["tree_nuts"])])
        XCTAssertEqual(hints("Salat des Hauses", profile(.nuts), in: guessed), [Allergiehinweis(stufe: .moeglich, allergie: "nuts", wort: nil)])
    }

    func testLegendCodeMeansContains() {
        let coded = menu(fits: [DishFit(name: "Hausteller", fit: "ok", codes: ["H"])], legend: [Kuerzel(code: "H", meaning: "Schalenfrüchte")])
        XCTAssertEqual(hints("Hausteller", profile(.nuts), in: coded), [Allergiehinweis(stufe: .enthaelt, allergie: "nuts", wort: "H: Schalenfrüchte")])
    }

    /// Ohne Treffer nie „verträglich“, sondern „unklar“; ohne Allergie keine Zeile.
    func testNoFindingIsUnclearNeverSafe() {
        let person = profile(.nuts)
        XCTAssertEqual(hints("Salat ohne Nüsse", person), [])
        XCTAssertEqual(MenuAnalysis.allergiezeile([], profile: person), T("allergy.unclear"))
        XCTAssertNil(MenuAnalysis.allergiezeile([], profile: profile(.vegetarian)))
        let both = MenuAnalysis.allergiezeile(hints("Salat mit Mandeln", profile(.nuts, .sesame)), profile: profile(.nuts, .sesame))
        XCTAssertTrue(both?.hasSuffix(T("allergy.rest")) == true)
        XCTAssertTrue(both?.contains("Mandeln") == true)
    }

    func testTypedAllergy() {
        XCTAssertEqual(hints("Kiwi-Sorbet", profile(others: ["Kiwi"])).map(\.stufe), [.enthaelt])
        XCTAssertEqual(hints("Reis", profile(others: ["Kiwi"])), [])
    }

    /// Aussortierte Vorschläge behalten ihren Grund, auch wenn er nur unter „oft drin“ stand.
    func testRemovedDishKeepsItsReason() {
        let person = profile(.nuts)
        let result = menu([dish("Salat des Hauses", watchOut: ["Walnüsse"])]).respecting(person)
        XCTAssertTrue(result.top.isEmpty)
        XCTAssertEqual(result.avoid.first?.hinweise?.first?.wort, "Walnüsse")
        XCTAssertEqual(result.allergiehinweise(name: "Salat des Hauses", profile: person).first?.stufe, .moeglich)
    }

    /// Versteckte Allergene: Kein betroffenes Gericht der Testlisten bleibt ohne „enthält“ oder „möglich“.
    func testHiddenAllergensAlwaysGetAHint() {
        var fehlt: [String] = []
        for liste in [Gerichtlisten.pruefer, Gerichtlisten.eigene, Gerichtlisten.gegenprobe] {
            for eintrag in Gerichtlisten.lies(liste) {
                guard let allergie = Restriction.allCases.first(where: { $0.isAllergy && $0.forbiddenContents.contains(eintrag.kennung) }) else { continue }
                if hints(eintrag.gericht, profile(allergie)).isEmpty { fehlt.append(eintrag.gericht + " (" + eintrag.kennung + ")") }
            }
        }
        XCTAssertEqual(fehlt, [])
    }
}
