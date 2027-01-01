import XCTest
@testable import Zutatenklar

/// Nachprüfung N4, N5, N8: lange Listen echter Zutatennamen in acht Sprachen, in beide Richtungen. Pflanzliches ist nie „passt nicht“,
/// Tierisches, Schwein und Alkohol geht nie als „nichts Fragliches“ durch, Mehrdeutiges bleibt offen.
final class RealIngredientsTests: XCTestCase {
    private typealias Groups = [String: [String: String]]

    private func groups() throws -> Groups {
        let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "RealIngredients", withExtension: "json"))
        return try JSONDecoder().decode(Groups.self, from: Data(contentsOf: url))
    }

    private func item(_ printed: String) -> ReadIngredient {
        ReadIngredient(printed: printed, name: printed, eNumber: "", source: .unknown, sourceStated: false, alcohol: false, note: "")
    }

    private func verdict(_ printed: String, _ diet: Diet, _ strictness: Strictness = .normal) -> Verdict {
        Rules.evaluate(item(printed), override: nil, diet: diet, strictness: strictness).verdict
    }

    /// Alle Namen einer Gruppe, die nicht zur Erwartung passen, gesammelt je Sprache.
    private func check(_ group: String, _ expectation: String, atLeast: Int, _ matches: (String) -> Bool) throws {
        let all = try groups()
        XCTAssertEqual(Set(all.keys), Set(AppLanguageChoice.supported))
        for lang in AppLanguageChoice.supported {
            let names = try XCTUnwrap(all[lang]?[group]).split(separator: "|").map(String.init)
            XCTAssertGreaterThanOrEqual(names.count, atLeast, "\(lang) \(group)")
            let wrong = names.filter { !matches($0) }
            XCTAssertTrue(wrong.isEmpty, "\(lang) \(group), \(expectation): \(wrong.joined(separator: ", "))")
        }
    }

    func testPlantFoodsNeverConflict() throws {
        try check("plant", "nie „passt nicht“", atLeast: 100) { name in Diet.allCases.allSatisfy { verdict(name, $0) != .conflicts } }
    }

    /// Offen bleibt nur, was hier steht. Kein Spielraum: Ein neuer offener Name lässt den Test scheitern.
    private static let openForAReason: Set<String> = [
        "Blätterteig", "vegan sausage", "plain caramel", "dairy-free margarine", "gingerbread spice", "ginger beer", "root beer", "chocolate flavour coating", // zusammengesetzt, Rezept unbekannt
        "Kakaobutterersatz", "cashew cream", "poudres à lever", // Fett, Milch oder Träger möglich
        "Bierhefe", "levure de bière", "levadura de cerveza", "levedura de cerveja", "biergist", "drożdże piwne", // vielleicht aus der Brauerei
        "sin lactosa", "sans lactose", "senza lattosio", "sem lactose", "lactosevrij", "bez laktozy" // Aussage über Milch, keine Zutat
    ]

    func testAllOtherPlantFoodsAreCleared() throws {
        for (lang, group) in try groups() {
            let names = try XCTUnwrap(group["plant"]).split(separator: "|").map(String.init)
            for name in names where !Self.openForAReason.contains(name) { XCTAssertEqual(verdict(name, .vegan), .fits, "\(lang) \(name)") }
        }
    }

    func testDairyEggAndHoneyAreNeverVegan() throws {
        try check("dairyEgg", "vegan nie, sonst nie ausgeschlossen", atLeast: 20) { name in
            verdict(name, .vegan) == .conflicts && [.halal, .kosher, .vegetarian].allSatisfy { verdict(name, $0) != .conflicts }
        }
    }

    func testMeatIsNeverClearedForHalalOrKosher() throws {
        try check("meat", "vegetarisch und vegan nie, halal und koscher offen", atLeast: 7) { name in
            verdict(name, .vegetarian) == .conflicts && verdict(name, .vegan) == .conflicts
                && verdict(name, .halal) == .unclear && verdict(name, .kosher) == .unclear
        }
    }

    func testPorkConflictsForEveryDiet() throws {
        try check("pork", "nirgends", atLeast: 5) { name in Diet.allCases.allSatisfy { verdict(name, $0) == .conflicts } }
    }

    func testAlcoholConflictsForHalal() throws {
        try check("alcohol", "halal nie, vegetarisch nie ausgeschlossen", atLeast: 6) { name in
            verdict(name, .halal) == .conflicts && verdict(name, .vegetarian) != .conflicts
        }
    }

    func testAmbiguousNamesStayOpenForVegans() throws {
        try check("open", "vegan offen oder ausgeschlossen, nie Entwarnung", atLeast: 6) { name in verdict(name, .vegan) != .fits }
        for name in ["Zwiebelschmalz", "Apfelschmalz", "Käsearoma", "Schinkenaroma", "Joghurtkulturen", "Kokosjoghurt", "saveur jambon", "cheese flavour",
                     "kaasaroma", "yaourt de coco"] {
            XCTAssertEqual(verdict(name, .vegan), .unclear, name)
            XCTAssertEqual(verdict(name, .vegan, .strict), .conflicts, "\(name): vorsorglich ausschließen")
        }
    }

    // MARK: Einzelne Befunde der Nachprüfung

    private func all(_ name: String) -> [Verdict] { [.halal, .kosher, .vegetarian, .vegan].map { verdict(name, $0) } }

    func testCompoundsWithTwoIngredients() {
        XCTAssertEqual(all("Eierlikör"), [.conflicts, .fits, .fits, .conflicts], "Ei und Alkohol")
        XCTAssertEqual(all("Honigwein"), [.conflicts, .unclear, .fits, .conflicts], "Honig und Alkohol")
        XCTAssertEqual(all("Met"), [.conflicts, .unclear, .fits, .conflicts], "Met allein")
        XCTAssertEqual(verdict("Rumaroma", .halal), .unclear)
        XCTAssertEqual(verdict("Aroma (mit Rum)", .halal), .unclear)
        XCTAssertNotEqual(verdict("groenten met zout", .halal), .conflicts, "„met“ ist auf Niederländisch „mit“")
        XCTAssertNotEqual(verdict("gluten met zout", .vegan), .conflicts)
    }

    func testSchmalzByItsFirstWord() {
        XCTAssertEqual(all("Schmalz"), [.conflicts, .conflicts, .conflicts, .conflicts])
        XCTAssertEqual(all("Butterschmalz"), [.fits, .fits, .fits, .conflicts])
        XCTAssertEqual(all("Entenschmalz"), [.unclear, .unclear, .conflicts, .conflicts])
        XCTAssertEqual(all("Pflanzenschmalz"), [.fits, .fits, .fits, .fits])
        XCTAssertEqual(all("Zwiebelschmalz"), [.unclear, .unclear, .unclear, .unclear])
    }

    /// „Vegetable oil“ neben Butter macht die Butter nicht pflanzlich, „nicht vegan“ auch nicht.
    func testPlantWordOnlyCountsForItsOwnWord() {
        for name in ["huile végétale, beurre", "huile végétale beurre", "beurre huile végétale", "vegetable oil and butter", "Butter (nicht vegan)", "Butter nicht vegan", "non-vegan cheese",
                     "Pflanzenöl, Butter", "pflanzliches Öl und Butter", "olio vegetale, burro", "Sahne, pflanzliches Öl", "Sahne pflanzliches Öl"] {
            XCTAssertEqual(verdict(name, .vegan), .conflicts, name)
        }
        for name in ["vegan wine", "veganer Rotwein"] { XCTAssertEqual(verdict(name, .halal), .conflicts, name) }
    }

    /// Bekanntes neben Unbekanntem ist keine Entwarnung.
    func testUnknownPartKeepsIngredientOpen() {
        for name in ["Milchsäure mit Xqzvb", "Vollmilchschokolade", "Sonnenblumenlecithin Xqzvb", "Honig Xqzvb"] {
            XCTAssertEqual(verdict(name, .halal), .unclear, name)
        }
        XCTAssertEqual(verdict("Vollmilchschokolade", .halal, .strict), .conflicts)
        for name in ["Emulgator: Sojalecithin", "Säuerungsmittel Citronensäure", "fettarmes Kakaopulver", "flavour enhancer: monosodium glutamate"] {
            XCTAssertEqual(verdict(name, .halal), .fits, name)
        }
    }

    // MARK: Zusatzstoffe (N8)

    func testNumbersInEverySpelling() {
        for text in ["E120", "E 120", "INS 120", "INS120", "SIN 120", "Farbstoff (120)", "Farbstoff: 120", "Farbstoffe (100, 120)", "colour (120)", "Colours 100 and 120",
                     "colorant (120)", "colorante (120)", "kleurstof (120)", "barwnik (120)", "E–120", "E\u{00A0}120", "Farbstoffe E160a, 120", "Farbstoffe E160a und 120", "Farbstoffe (100,120)"] {
            XCTAssertTrue(Lexicon.shared.matches(item(text)).contains { $0.id == "e120" }, text)
            XCTAssertEqual(verdict(text, .vegan), .conflicts, text)
        }
        XCTAssertEqual(Lexicon.normalizedENumber("INS 471"), "E471")
        XCTAssertEqual(Lexicon.normalizedENumber("471"), "", "eine nackte Zahl ist keine E-Nummer")
        for text in ["Reife 120 Tage", "Farbstoff 120 mg", "Emulgator 471 g", "Farbstoff 120,5 mg", "sin 120 aditivos", "latte e 120 g di zucchero", "E330, 471 g"] {
            let ids = Lexicon.shared.matches(item(text)).map(\.id)
            XCTAssertFalse(ids.contains("e120") || ids.contains("e471"), "\(text): \(ids)")
        }
    }

    /// Eine Nummer, die in der Tabelle fehlt, steht neben einer harmlosen: keine Entwarnung.
    func testNumberMissingInTheTableKeepsIngredientOpen() {
        XCTAssertEqual(verdict("Geschmacksverstärker E621", .vegan), .fits)
        for diet in Diet.allCases { XCTAssertEqual(verdict("Geschmacksverstärker (E621, E630)", diet), .unclear, "\(diet)") }
        XCTAssertEqual(verdict("E441", .vegan), .conflicts, "Gelatine auf Importware")
        // Auch neben einem schlichten Lebensmittel in derselben Zeile.
        for text in ["Salz (E630)", "Zucker und E630", "Salz, E 630"] {
            for diet in Diet.allCases { XCTAssertEqual(verdict(text, diet), .unclear, "\(text) \(diet)") }
        }
        XCTAssertFalse(Lexicon.shared.isPlain(ReadIngredient(printed: "Salz (E630)", name: "Salz", eNumber: "E630", source: .plant, sourceStated: false,
                                                             alcohol: false, note: "")), "der kurze Name entwarnt nicht")
        for text in ["Salz", "Zucker", "Salz (2 %)"] { XCTAssertEqual(verdict(text, .vegan), .fits, text) }
    }

    func testFrequentAdditivesAreKnown() throws {
        for number in ["E220", "E223", "E296", "E338", "E392", "E401", "E418", "E420", "E460", "E503", "E509", "E551", "E952", "E954"] {
            let entry = try XCTUnwrap(Lexicon.shared.entry(forENumber: number), number)
            XCTAssertEqual(entry.e, number)
            XCTAssertEqual(entry.vegan, .ok, number)
            for lang in AppLanguageChoice.supported where lang != "de" && lang != "en" {
                XCTAssertNotNil(LexiconTranslations.table(lang)[entry.id], "\(lang) \(number)")
            }
        }
    }

    /// Was je nach Herkunft verschieden ist, bleibt offen und sagt warum.
    func testAdditivesWithOpenOriginSayWhy() throws {
        for id in ["e304", "e341", "e432", "e433", "e435", "e436", "e474", "e483", "e493", "e494", "e495", "pepsin", "lipase", "hydrolysate"] {
            let entry = try XCTUnwrap(Lexicon.shared.entries.first { $0.id == id }, id)
            XCTAssertTrue(entry.isAmbiguous, id)
            for diet in Diet.allCases { XCTAssertEqual(entry.rule(diet), .unclear, "\(id) \(diet)") }
            XCTAssertFalse(entry.whyDe.isEmpty || entry.whyEn.isEmpty || entry.askDe.isEmpty || entry.askEn.isEmpty, id)
        }
    }
}
