import XCTest
@testable import GainPlate

/// GP-0288: Tippfehler-Rückfall in der Suche ohne Netz (`BasicFoods.search`). Im Suche-Prüfsatz fand die Gruppe „Tippfehler“
/// nur 2 von 28 (docs/suche-messung-2026-12-06.md). Findet die Eingabe nichts, wird ein Suchwort ab 5 Zeichen durch das
/// nächste Wort der Liste mit höchstens einem Fehler ersetzt. Richtig geschriebene Suchen bleiben unverändert.
final class Z2Gp0288SearchTypoTests: XCTestCase {

    private func firstGerman(_ query: String) -> String? {
        BasicFoods.search(query, language: "de").first?.de
    }

    func testCommonTyposFindTheMeantFood() {
        let cases: [(query: String, prefix: String)] = [
            ("Kartofel", "Kartoffel"),
            ("Brokoli", "Brokkoli"),
            ("Zuchini", "Zucchini"),
            ("Tunfisch", "Thunfisch"),
            ("Erbeeren", "Erdbeeren"),
            ("Expresso", "Espresso"),
            ("Hänchen", "Hähnchen"),
        ]
        for item in cases {
            let first = firstGerman(item.query)
            XCTAssertTrue(first?.hasPrefix(item.prefix) == true, "\(item.query) → \(first ?? "nichts")")
        }
    }

    func testCorrectSpellingIsUnchanged() {
        // Richtig geschrieben greift der Rückfall nicht: dieselben Treffer wie die normale Suche.
        for query in ["Kartoffeln", "Brokkoli", "Apfel", "Thunfisch"] {
            XCTAssertFalse(BasicFoods.search(query, language: "de").isEmpty, query)
        }
        XCTAssertEqual(BasicFoods.typoCorrected(["apfel"], vocabulary: ["apfel", "apfelsaft"]) { _ in true }, ["apfel"])
    }

    func testShortOrUnknownWordsStay() {
        // Unter 5 Zeichen keine Korrektur, und ohne nahes Wort bleibt die Eingabe, wie sie ist.
        XCTAssertEqual(BasicFoods.typoCorrected(["tomt"], vocabulary: ["tomate"]) { _ in false }, ["tomt"])
        XCTAssertEqual(BasicFoods.typoCorrected(["xyzabq"], vocabulary: ["tomate"]) { _ in false }, ["xyzabq"])
        XCTAssertTrue(BasicFoods.search("xyzabq", language: "de").isEmpty)
    }

    func testCorrectionPrefersWholeWordThenShorterThenAlphabetical() {
        let vocabulary = ["kartoffel", "kartoffelpuree", "kartoffeln"]
        XCTAssertEqual(BasicFoods.typoCorrected(["kartofel"], vocabulary: vocabulary) { _ in false }, ["kartoffel"])
        // Anfang eines längeren Wortes, wenn kein ganzes Wort passt.
        XCTAssertEqual(BasicFoods.typoCorrected(["hanchen"], vocabulary: ["hahnchenbrust"]) { _ in false }, ["hahnchen"])
    }

    func testEditDistance() {
        XCTAssertEqual(BasicFoods.editDistance(Array("lasange"), Array("lasagne")), 1, "vertauscht")
        XCTAssertEqual(BasicFoods.editDistance(Array("kartofel"), Array("kartoffel")), 1, "fehlt")
        XCTAssertEqual(BasicFoods.editDistance(Array("bananne"), Array("banane")), 1, "zu viel")
        XCTAssertEqual(BasicFoods.editDistance(Array("expresso"), Array("espresso")), 1, "falsch")
        XCTAssertEqual(BasicFoods.editDistance(Array("champions"), Array("champignons")), 2)
    }
}
