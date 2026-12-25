import XCTest
@testable import GainPlate

/// Paket P9: Suchlogik und Format der deutschen Lebensmittel-Datenbank. Erfundene Beispieleinträge, keine BLS-Daten.
final class GermanFoodSearchTests: XCTestCase {

    private func food(_ id: String, _ name: String, basic: Bool = false, lang: String? = nil) -> GermanFood {
        GermanFood(id: id, name: name, language: lang, nutrients: GermanFoodNutrients(kcal: 100), isBasic: basic ? true : nil)
    }

    private var sample: [GermanFood] {
        [
            food("f01", "Käse"),
            food("f02", "Gouda"),
            food("f03", "Hüttenkäse"),
            food("f04", "Kartoffel", basic: true),
            food("f05", "Kartoffelsalat"),
            food("f06", "Süßkartoffel"),
            food("f07", "Haferflocken", basic: true),
            food("f08", "Vollmilch", basic: true),
            food("f09", "Magerquark", basic: true),
            food("f10", "Skyr"),
            food("f11", "Apfel", basic: true),
            food("f12", "Apfelsaft"),
            food("f13", "Apfelkompott", basic: true),
            food("f14", "Brot"),
            food("f15", "Vollkornbrot", basic: true),
            food("f16", "Mischbrot"),
            food("f17", "Ei", basic: true),
            food("f18", "Eiernudeln"),
            food("f19", "Hähnchenbrust", basic: true),
            food("f20", "Reis", basic: true),
            food("f21", "Nudeln"),
            food("f22", "Banane", basic: true),
            food("f23", "Bananenchips"),
            food("f24", "Buttermilch"),
            food("f25", "Joghurt"),
            food("f26", "Lachs"),
            food("f27", "Thunfisch in Öl"),
            food("f28", "Rührei"),
            food("f29", "Spiegelei"),
            food("f30", "Cheddar cheese", lang: "en")
        ]
    }

    private func names(_ query: String, limit: Int = 30) -> [String] {
        GermanFoodSearch.rank(query, in: sample, limit: limit).map { $0.name }
    }

    // MARK: Reihenfolge

    func testExactMatchComesFirst() {
        XCTAssertEqual(names("kartoffel").first, "Kartoffel")
        XCTAssertEqual(names("apfel").first, "Apfel")
    }

    func testWordStartBeforeContains() {
        let result = names("kartoffel")
        XCTAssertEqual(result, ["Kartoffel", "Kartoffelsalat", "Süßkartoffel"])
    }

    func testBasicFoodsBeforeOthersEvenIfLonger() {
        // Apfelkompott (Grundlebensmittel, länger) vor Apfelsaft (kürzer, kein Grundlebensmittel)
        XCTAssertEqual(names("apfel"), ["Apfel", "Apfelkompott", "Apfelsaft"])
        // enthält: Vollkornbrot (Grundlebensmittel) vor Mischbrot
        XCTAssertEqual(names("brot"), ["Brot", "Vollkornbrot", "Mischbrot"])
    }

    func testShorterNameWinsAsTiebreak() {
        // nach dem genauen Treffer kommen Wortanfänge (Eiernudeln) vor bloßen Treffern mitten im Wort (Reis)
        let result = names("ei")
        XCTAssertEqual(result.first, "Ei")
        let nudeln = result.firstIndex(of: "Eiernudeln")
        let reis = result.firstIndex(of: "Reis")
        XCTAssertNotNil(nudeln)
        XCTAssertNotNil(reis)
        if let a = nudeln, let b = reis { XCTAssertLessThan(a, b) }
        // Banane (Grundlebensmittel, Wortanfang) vor Bananenchips
        XCTAssertEqual(names("banan"), ["Banane", "Bananenchips"])
    }

    func testCaseInsensitive() {
        XCTAssertEqual(names("HAFERFLOCKEN"), ["Haferflocken"])
        XCTAssertEqual(names("haferflocken"), ["Haferflocken"])
    }

    // MARK: Umlaute und ß

    func testUmlautSpellings() {
        for query in ["käse", "KÄSE", "Kaese", "kase"] {
            let result = names(query)
            XCTAssertEqual(result.first, "Käse", "Eingabe \(query)")
            XCTAssertTrue(result.contains("Hüttenkäse"), "Eingabe \(query)")
        }
    }

    func testUmlautInMiddleOfName() {
        XCTAssertEqual(names("huettenkaese"), ["Hüttenkäse"])
        XCTAssertEqual(names("hahnchen"), ["Hähnchenbrust"])
        XCTAssertEqual(names("haehnchen"), ["Hähnchenbrust"])
        XCTAssertEqual(names("in öl"), ["Thunfisch in Öl"])
    }

    func testEszettEqualsDoubleS() {
        XCTAssertTrue(names("suesskartoffel").contains("Süßkartoffel"))
        XCTAssertTrue(names("süsskartoffel").contains("Süßkartoffel"))
        XCTAssertTrue(names("süß").contains("Süßkartoffel"))
        XCTAssertEqual(names("süss").first, "Süßkartoffel")
    }

    func testMultiWordQuery() {
        XCTAssertEqual(names("thunfisch in"), ["Thunfisch in Öl"])
    }

    // MARK: Leere Eingabe, Grenzen, Sprache

    func testEmptyAndWhitespaceQueryGivesNothing() {
        XCTAssertTrue(GermanFoodSearch.rank("", in: sample).isEmpty)
        XCTAssertTrue(GermanFoodSearch.rank("   ", in: sample).isEmpty)
        XCTAssertTrue(GermanFoodSearch.rank("\n\t", in: sample).isEmpty)
        XCTAssertTrue(GermanFoodSearch.rank(",", in: sample).isEmpty)
    }

    func testNoMatchGivesNothing() {
        XCTAssertTrue(names("xyzzy").isEmpty)
    }

    func testLimit() {
        XCTAssertEqual(GermanFoodSearch.rank("e", in: sample, limit: 3).count, 3)
        XCTAssertTrue(GermanFoodSearch.rank("e", in: sample, limit: 0).isEmpty)
    }

    func testEnglishEntriesAreFilteredOut() {
        XCTAssertTrue(names("cheddar").isEmpty)
        XCTAssertFalse(names("cheese").contains("Cheddar cheese"))
        let mixed = [food("a", "Gouda", lang: "de"), food("b", "Gouda cheese", lang: "en")]
        XCTAssertEqual(GermanFoodSearch.rank("gouda", in: mixed).map { $0.name }, ["Gouda"])
    }

    func testSampleHasEnoughEntries() {
        XCTAssertGreaterThanOrEqual(sample.count, 30)
    }

    // MARK: Format

    func testUnknownIsNotZeroWhenDecoding() throws {
        let json = """
        [
          {"id": "B1", "name": "Gouda", "lang": "de", "basic": true,
           "n": {"kcal": 356, "protein": 25, "fat": 27.5, "carbs": 0, "fibre": null, "salt": 1.9}},
          {"id": "B2", "name": "Wasser"},
          {"id": "B3", "name": "Tee", "en": "Tea", "n": {}}
        ]
        """
        let foods = try GermanFoodSearch.load(from: Data(json.utf8))
        XCTAssertEqual(foods.count, 3)

        let gouda = foods[0]
        XCTAssertEqual(gouda.id, "B1")
        XCTAssertEqual(gouda.isBasic, true)
        XCTAssertEqual(gouda.language, "de")
        XCTAssertEqual(gouda.nutrients?.kcal, 356)
        XCTAssertEqual(gouda.nutrients?.fat, 27.5)
        // 0 ist ein bekannter Wert
        XCTAssertEqual(gouda.nutrients?.carbs, 0)
        // null und fehlender Schlüssel sind unbekannt, nicht 0
        XCTAssertNil(gouda.nutrients?.fibre)
        XCTAssertNil(gouda.nutrients?.sugar)
        XCTAssertNotEqual(gouda.nutrients?.fibre, 0)

        XCTAssertNil(foods[1].nutrients)
        XCTAssertNil(foods[1].isBasic)
        XCTAssertEqual(foods[2].englishName, "Tea")
        XCTAssertNil(foods[2].nutrients?.kcal)
    }

    func testLoadRejectsBrokenJSON() {
        XCTAssertThrowsError(try GermanFoodSearch.load(from: Data("kein json".utf8)))
        XCTAssertThrowsError(try GermanFoodSearch.load(from: Data("[{\"name\": \"ohne id\"}]".utf8)))
    }

    func testRoundTripKeepsUnknownUnknown() throws {
        let original = [GermanFood(id: "x", name: "Test", nutrients: GermanFoodNutrients(kcal: 50, protein: 0), isBasic: true)]
        let data = try JSONEncoder().encode(original)
        let back = try GermanFoodSearch.load(from: data)
        XCTAssertEqual(back, original)
        XCTAssertEqual(back[0].nutrients?.protein, 0)
        XCTAssertNil(back[0].nutrients?.fat)
    }
}
