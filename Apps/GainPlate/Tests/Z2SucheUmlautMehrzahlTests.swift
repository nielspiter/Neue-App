import XCTest
@testable import GainPlate

/// DA-Z2-0009: `BasicFoods.search` setzt ae/oe/ue/ss wie ä/ö/ü/ß gleich (Name und Eingabe gleich geschrieben) und kennt eine
/// einfache Mehrzahl-Regel, die nur als Rückfall gilt. Genaue Treffer bleiben vorn.
final class Z2SucheUmlautMehrzahlTests: XCTestCase {

    private func foods() throws -> [BasicFood] {
        let url = Bundle(for: PlanStore.self).url(forResource: BasicFoods.resourceName, withExtension: "json")
            ?? Bundle.main.url(forResource: BasicFoods.resourceName, withExtension: "json")
        return BasicFoods.decode(try Data(contentsOf: try XCTUnwrap(url, "BasicFoods.json fehlt im App-Bündel")))
    }

    private func ids(_ query: String, limit: Int = 8) throws -> [String] {
        BasicFoods.search(query, in: try foods(), language: "de", limit: limit).map { $0.id }
    }

    // MARK: ae / oe / ue / ss

    func testAeOeUeGiveTheSameResultsAsUmlauts() throws {
        for (plain, umlaut) in [("Kaese", "Käse"), ("Broetchen", "Brötchen"), ("Muesli", "Müsli"), ("Moehre", "Möhre"),
                                ("Spaetzle", "Spätzle"), ("Huettenkaese", "Hüttenkäse"), ("Walnuesse", "Walnüsse"),
                                ("Aepfel", "Äpfel"), ("Strasse", "Straße")] {
            XCTAssertEqual(try ids(plain, limit: 50), try ids(umlaut, limit: 50), "\(plain) und \(umlaut) müssen gleich suchen")
        }
    }

    func testKaeseFindsCheese() throws {
        let hits = try ids("Kaese", limit: 50)
        XCTAssertTrue(hits.contains("gouda"))
        XCTAssertTrue(hits.contains("cottagecheese"))
        XCTAssertFalse(hits.isEmpty)
    }

    func testBroetchenFindsRoll() throws {
        XCTAssertEqual(try ids("Broetchen").first, "roll")
    }

    func testMuesliFindsGranola() throws {
        XCTAssertTrue(try ids("Muesli").contains("granola"))
        XCTAssertTrue(try ids("Müsli").contains("granola"))
    }

    func testMoehreFindsCarrot() throws {
        XCTAssertEqual(try ids("Moehre").first, "carrot")
        XCTAssertEqual(try ids("Möhre").first, "carrot")
    }

    func testSpaetzleFindsEggNoodles() throws {
        XCTAssertTrue(try ids("Spaetzle").contains("eggnoodlescooked"))
    }

    func testCompoundsWithUmlautAreFound() throws {
        XCTAssertEqual(try ids("Huettenkaese").first.map { $0.hasPrefix("cottagecheese") }, true)
        XCTAssertEqual(try ids("Walnuesse").first, "walnuts")
    }

    func testSearchKeyIsTheSameOnBothSides() {
        XCTAssertEqual(BasicFoods.searchKey("Käse"), BasicFoods.searchKey("Kaese"))
        XCTAssertEqual(BasicFoods.searchKey("Müsli"), BasicFoods.searchKey("MUESLI"))
        XCTAssertEqual(BasicFoods.searchKey("Straße"), BasicFoods.searchKey("Strasse"))
        // Die Schreibweise für die Symbole in Listen bleibt, wie sie war.
        XCTAssertEqual(BasicFoods.normalized("Müsli"), "musli")
        XCTAssertEqual(BasicFoods.normalized("Muesli"), "muesli")
    }

    // MARK: Mehrzahl

    func testPluralFallsBackToSingular() throws {
        XCTAssertEqual(try ids("Tomaten").first, "tomato")
        XCTAssertEqual(try ids("Birnen").first, "pear")
        XCTAssertEqual(try ids("Kartoffeln").first.map { $0.hasPrefix("potato") }, true)
    }

    func testEierFindsEggBeforeEggNoodles() throws {
        let hits = try ids("Eier")
        XCTAssertEqual(hits.first, "egg")
        let egg = try XCTUnwrap(hits.firstIndex(of: "egg"))
        if let noodles = hits.firstIndex(of: "eggnoodlescooked") {
            XCTAssertLessThan(egg, noodles, "Eier darf nicht bei Eiernudeln vorn stehen")
        }
    }

    func testSingularVariantsRule() {
        XCTAssertEqual(BasicFoods.singularVariants(["tomaten"]).first, ["tomate"])
        XCTAssertTrue(BasicFoods.singularVariants(["tomaten"]).contains(["tomat"]))
        XCTAssertEqual(BasicFoods.singularVariants(["eier"]).first(where: { $0 == ["ei"] }), ["ei"])
        // Kurze Wörter bleiben, wie sie sind.
        XCTAssertTrue(BasicFoods.singularVariants(["ei"]).isEmpty)
        XCTAssertTrue(BasicFoods.singularVariants(["eis"]).isEmpty)
        XCTAssertTrue(BasicFoods.singularVariants(["milch"]).isEmpty)
    }

    func testPluralIsOnlyAFallback() throws {
        // Heißt etwas genau so, bleibt es vorn und die Mehrzahl-Regel greift nicht.
        XCTAssertEqual(try ids("Apfel").first, "apple")
        XCTAssertEqual(try ids("Ei").first, "egg")
        XCTAssertEqual(try ids("Reis").first, "ricecooked")
        // Ein Wort, das mit der Eingabe endet, bleibt vor einem Eintrag, der nur so beginnt.
        XCTAssertEqual(try ids("Nüsse").first, "walnuts")
        XCTAssertEqual(try ids("Oliven").first, "olivesgreen")
        XCTAssertEqual(try ids("Kirschen").first, "cherries")
    }

    // MARK: Ränder

    func testEmptyAndTooShortInputGiveNoHits() throws {
        XCTAssertTrue(try ids("").isEmpty)
        XCTAssertTrue(try ids("   ").isEmpty)
        XCTAssertTrue(try ids("a").isEmpty)
        XCTAssertTrue(try ids("xyzqq").isEmpty)
    }

    func testUpperAndLowerCaseDoNotMatter() throws {
        XCTAssertEqual(try ids("KAESE"), try ids("kaese"))
        XCTAssertEqual(try ids("TOMATEN"), try ids("tomaten"))
        XCTAssertEqual(try ids("EIER"), try ids("eier"))
    }
}
