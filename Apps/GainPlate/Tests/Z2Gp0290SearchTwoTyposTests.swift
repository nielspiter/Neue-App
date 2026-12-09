import XCTest
@testable import GainPlate

/// GP-0290: Lange Suchwörter (ab 8 Zeichen) dürfen zwei Fehler haben, aber nur als letzter Versuch des Tippfehler-Rückfalls
/// (GP-0288). Im Suche-Prüfsatz fand „Champions“ (gemeint: Champignons) nach GP-0288 weiter nichts.
final class Z2Gp0290SearchTwoTyposTests: XCTestCase {

    func testLongWordWithTwoTyposFindsTheFood() {
        let first = BasicFoods.search("Champions", language: "de").first?.de
        XCTAssertTrue(first?.hasPrefix("Champignons") == true, first ?? "nichts")
        XCTAssertTrue(BasicFoods.search("Haferflockken", language: "de").first?.de.hasPrefix("Haferflocken") == true)
    }

    func testShortWordsStillAllowOnlyOneTypo() {
        // Unter 8 Zeichen bleibt es bei einem Fehler: „tamata“ (2 Fehler) wird nicht zu „tomate“.
        XCTAssertEqual(BasicFoods.typoCorrected(["tamata"], vocabulary: ["tomate"]) { _ in false }, ["tamata"])
        XCTAssertEqual(BasicFoods.typoCorrected(["champions"], vocabulary: ["champignons"]) { _ in false }, ["champignons"])
    }

    func testOneTypoWinsOverTwo() {
        let vocabulary = ["haferflocken", "haferflockenriegel", "hafermilch"]
        XCTAssertEqual(BasicFoods.typoCorrected(["haferflockn"], vocabulary: vocabulary) { _ in false }, ["haferflocken"])
    }
}
