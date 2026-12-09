import XCTest
@testable import GainPlate

/// GP-0289: Regionale Namen und andere Schreibweisen aus dem Suche-Prüfsatz (`docs/suche-pruefsatz.json`) als Suchwörter in
/// `Resources/BasicFoods.json`. Nur Suchwörter, keine Nährwerte. Jeder Begriff fand vorher gar nichts.
final class Z2Gp0289RegionalWordsTests: XCTestCase {

    func testRegionalAndVariantSpellingsFindTheFood() {
        let cases: [(query: String, prefix: String)] = [
            ("Rundstück", "Brötchen"),
            ("Grumbeere", "Kartoffel"),
            ("Ribisel", "Rote Johannisbeeren"),
            ("Gehacktes", "Rinderhack"),
            ("Rinderhackfleisch", "Rinderhack"),
            ("Kuskus", "Couscous"),
            ("Majonäse", "Mayonnaise"),
            ("Hähnchenbrustfilet", "Hähnchenbrust"),
            ("Tomatensauce", "Tomatensoße"),
        ]
        // „Lachsfilet“ findet alle drei Lachs-Einträge; Wildlachs darf vorn stehen.
        let salmon = BasicFoods.search("Lachsfilet", language: "de").first?.de
        XCTAssertTrue(salmon?.contains("achs") == true, salmon ?? "nichts")
        for item in cases {
            let first = BasicFoods.search(item.query, language: "de").first?.de
            XCTAssertTrue(first?.hasPrefix(item.prefix) == true, "\(item.query) → \(first ?? "nichts")")
        }
    }

    func testKeywordsStayLowercaseWords() {
        // Suchwörter sind kleine Wörter mit Leerzeichen dazwischen, wie die übrigen in der Liste.
        for food in BasicFoods.all {
            guard let keywords = food.keywords else { continue }
            XCTAssertEqual(keywords, keywords.lowercased(), food.id)
            XCTAssertFalse(keywords.contains("  "), food.id)
        }
    }
}
