import XCTest
@testable import Zutatenklar

/// Nachprüfung nach Lauf 2 (28.12.2026): R1, R2 und k1 bis k7.
final class NachbesserungTests: XCTestCase {
    private let vegan = DietProfile(diets: [.vegan], strictness: .normal)
    private let halal = DietProfile(diets: [.halal], strictness: .normal)

    private func item(_ printed: String, source: Source = .unknown, alcohol: Bool = false) -> ReadIngredient {
        ReadIngredient(printed: printed, name: printed, eNumber: "", source: source, sourceStated: false, alcohol: alcohol, note: "")
    }

    private func reading(_ names: [String], raw: String = "", language: String = "de") -> LabelReading {
        LabelReading(isIngredientList: true, readable: .full, product: ProductInfo(name: "Test", brand: "", labelLanguage: language),
                     rawText: raw, ingredients: names.map { item($0) }, seals: [], mayContain: [], photoTip: "")
    }

    private func verdict(_ name: String, _ diet: Diet, language: String = "", _ strictness: Strictness = .normal) -> Verdict? {
        Rules.results(for: reading([name], language: language), overrides: [:], profile: DietProfile(diets: [diet], strictness: strictness)).first?.perDiet[diet]?.verdict
    }

    private func gaps(_ names: [String], _ raw: String, language: String = "de") -> [String] {
        Rules.missing(in: reading(names, raw: raw, language: language)).map(\.printed)
    }

    // MARK: R1 Peperoni

    func testPeperoniAlwaysAsks() throws {
        for language in ["", "de", "it", "es", "nl", "en", "pl"] {
            for diet in Diet.allCases {
                XCTAssertEqual(verdict("peperoni", diet, language: language), .unclear, "\(language) \(diet)")
                XCTAssertEqual(verdict("Peperoni", diet, language: language), .unclear, "\(language) \(diet)")
            }
        }
        let list = reading(["harina de trigo", "tomate", "aceite", "peperoni", "sal"], language: "es")
        for diet in Diet.allCases { XCTAssertEqual(Rules.status(list, overrides: [:], profile: DietProfile(diets: [diet], strictness: .normal)), .unclear) }
        let result = try XCTUnwrap(Rules.results(for: list, overrides: [:], profile: vegan).first { $0.worst != .fits })
        XCTAssertEqual(result.question, Lexicon.shared.entries.first { $0.id == "peperoni" }?.ask)
        // Was die Auswertung für Schwein hält, wird durch die Frage nicht milder.
        XCTAssertEqual(Rules.evaluate(item("peperoni", source: .pork), override: nil, diet: .halal, strictness: .normal).verdict, .conflicts)
        XCTAssertEqual(gaps(["Mehl"], "Mehl, Peperoni"), ["Peperoni"], "auch nur im Volltext")
    }

    func testClearPeperoniFitOnlyInTheirLanguage() {
        for name in ["peperoni rossi", "peperoni gialli", "peperoni piccanti sott'aceto", "Peperoni-Schoten", "rote Peperoni", "eingelegte Peperoni", "Peperoncini"] {
            for diet in [Diet.halal, .vegetarian, .vegan] {
                for language in ["it", "de"] { XCTAssertEqual(verdict(name, diet, language: language), .fits, "\(language) \(name)") }
                if name != "Peperoncini" { XCTAssertEqual(verdict(name, diet, language: "es"), .unclear, "es \(name)") }
            }
        }
        XCTAssertEqual(verdict("peperone", .vegan, language: "it"), .fits)
        XCTAssertEqual(verdict("peperone", .vegan, language: "en"), .unclear)
        for name in ["Peperonisalami", "Salami Peperoni", "rote Peperoni-Wurst", "pepperoni"] { XCTAssertNotEqual(verdict(name, .vegan, language: "de"), .fits, name) }
    }

    // MARK: R2 Anís

    func testAnisAsksForSpiceOrLiqueur() throws {
        for (name, language) in [("anís", "es"), ("anís", ""), ("ANÍS", "es"), ("anis", "es"), ("anis", "pt"), ("anice", "it"), ("anís seco", "es")] {
            XCTAssertEqual(verdict(name, .halal, language: language), .unclear, "\(language) \(name)")
        }
        XCTAssertEqual(verdict("anís", .vegan, language: "es"), .fits)
        for (name, language) in [("semillas de anís", "es"), ("anís en grano", "es"), ("anís estrellado", "es"), ("semi di anice", "it"), ("anice stellato", "it"), ("sementes de anis", "pt"),
                                 ("Anis", "de"), ("Sternanis", "de"), ("anis", "fr"), ("anis vert", "fr"), ("anijs", "nl"), ("anijszaad", "nl"), ("aniseed", "en"), ("anyż", "pl")] {
            for diet in Diet.allCases { XCTAssertEqual(verdict(name, diet, language: language), .fits, "\(language) \(name) \(diet)") }
        }
        let list = reading(["harina de trigo", "azúcar", "aceite de girasol", "anís", "sal"], language: "es")
        XCTAssertEqual(Rules.status(list, overrides: [:], profile: halal), .unclear)
        let result = try XCTUnwrap(Rules.results(for: list, overrides: [:], profile: halal).first { $0.worst != .fits })
        XCTAssertEqual(result.question, Lexicon.shared.entries.first { $0.id == "anis" }?.ask)
        XCTAssertEqual(Rules.evaluate(item("anís", source: .alcohol), override: nil, diet: .halal, strictness: .normal).verdict, .conflicts)
        XCTAssertEqual(verdict("licor de anís", .halal, language: "es"), .conflicts)
        XCTAssertEqual(gaps(["harina"], "harina, anis", language: "es"), ["anis"])
        XCTAssertEqual(gaps(["Mehl"], "Mehl, Anis"), [])
    }

    func testBalsamicVinegarAsksWhenStrict() throws {
        XCTAssertEqual(verdict("aceto balsamico", .halal), .fits)
        XCTAssertTrue(try XCTUnwrap(Rules.results(for: reading(["aceto balsamico"]), overrides: [:], profile: halal).first).isHint, "wie bisher mit Hinweis")
        let strict = try XCTUnwrap(Rules.results(for: reading(["aceto balsamico"]), overrides: [:], profile: DietProfile(diets: [.halal], strictness: .strict)).first)
        XCTAssertEqual(strict.worst, .unclear)
        XCTAssertNotNil(strict.question)
    }

    // MARK: k1 Vages neben Bekanntem

    func testVagueWordIsNotSwallowed() {
        for name in ["Weizenmehl, Fett", "farina, grassi", "bloem, vet, zout", "Öl (Fett)", "Hack, Zwiebeln, Salz", "Filet mit Pfeffer", "Proteinpulver Vanille", "Zucker, Eiweiß", "Mehl, Haut",
                     "Weizenmehl, Emulgator", "harina, grasa", "Korn"] {
            XCTAssertNotEqual(verdict(name, .vegan), .fits, name)
            XCTAssertNotEqual(verdict(name, .halal), .fits, name)
        }
        XCTAssertNotEqual(verdict("Milch, Fett", .halal), .fits, "auch neben einem Fund")
        for name in ["Fett (Palm)", "pflanzliches Fett", "pflanzliche Öle (Palm, Raps)", "Erbsenprotein", "Sojaprotein", "protéines de pois", "Emulgator: Sonnenblumenlecithin",
                     "fettarmes Kakaopulver", "Vollkornweizen, Salz"] {
            XCTAssertEqual(verdict(name, .vegan), .fits, name)
        }
        XCTAssertEqual(verdict("Lachsfilet", .halal), .fits)
        XCTAssertEqual(verdict("filet de saumon", .halal), .fits)
        XCTAssertEqual(gaps(["Zucker", "Salz"], "Zucker, Fett, Salz"), ["Fett"])
    }

    // MARK: k2 Verlesenes im Volltext

    func testMisreadWordsWithDigitsAreReported() {
        for word in ["M1lch", "Spe0k", "jam6n", "R1nd", "8utter", "Sa1ami"] { XCTAssertEqual(gaps(["Zucker"], "Zucker, \(word)"), [word]) }
        for text in ["Zucker 100g", "Zucker, Vitamin B12", "Zucker, 5 % Salz", "Weizenmehl Type 550, Zucker", "Zucker. Nettofüllmenge: 250g"] { XCTAssertEqual(gaps(["Zucker"], text).filter { $0 != "Vitamin B12" }, [], text) }
        XCTAssertEqual(gaps(["Zucker", "Milch"], "Zucker, M1lch"), [], "steht richtig in der Aufzählung")
    }

    // MARK: k3, k4 Kein Verlust ohne Vermerk

    func testDeletedLineLeavesANoteWhenItDidNotFit() {
        var list = reading(["harina", "azúcar"], raw: "harina, anís, azúcar", language: "es")
        list.ingredients.insert(item("anís", alcohol: true), at: 1)
        let edited = TextEdit.apply("harina\nazúcar", to: list)
        XCTAssertEqual(edited.takenBack, ["anís"])
        // Auch wenn der Name für sich harmlos klingt.
        var plain = reading(["Zucker", "Salz"], raw: "Zucker, Kräuter, Salz")
        plain.ingredients.append(item("Vanille", alcohol: true))
        plain.ingredients.append(item("Bohnen", source: .beef))
        XCTAssertEqual(TextEdit.apply("Zucker\nSalz", to: plain).takenBack, ["Vanille", "Bohnen"])
        XCTAssertEqual(TextEdit.apply("Zucker\nVanille\nBohnen", to: plain).takenBack, [], "Salz braucht keinen Vermerk")
    }

    func testWordDroppedFromALongBracketLeavesANote() {
        let long = "Gewürzmischung (Paprika, Zwiebelpulver, Knoblauchpulver, Petersilie, Xqzvb, Pfeffer, Kümmel)"
        let list = reading([long], raw: long)
        let edited = TextEdit.apply(long.replacingOccurrences(of: "Xqzvb, ", with: ""), to: list)
        XCTAssertEqual(edited.takenBack, ["Xqzvb"])
        XCTAssertEqual(TextEdit.apply(long.replacingOccurrences(of: "Kümmel", with: "Kümel"), to: list).takenBack, [])
        XCTAssertEqual(TextEdit.apply(long.replacingOccurrences(of: ", Kümmel", with: ""), to: list).takenBack, [], "Harmloses braucht keinen")
    }

    func testCorrectedTypoKeepsWhatThePackSays() {
        var list = reading(["Zucker"], raw: "Zucker, Vanille")
        list.ingredients.append(item("Vanile", alcohol: true))
        XCTAssertEqual(Rules.status(list, overrides: [:], profile: halal), .unclear)
        XCTAssertEqual(Rules.status(TextEdit.apply("Zucker\nVanille", to: list), overrides: [:], profile: halal), .unclear, "der Alkohol bleibt")
    }

    func testPuttingBackKeepsAlcoholAndSource() throws {
        var list = reading(["Zucker"], raw: "Zucker, Vanille")
        list.ingredients.append(item("Vanille", source: .plant, alcohol: true))
        let before = Rules.status(list, overrides: [:], profile: halal)
        let edited = TextEdit.apply("Zucker", to: list)
        let stored = try JSONDecoder().decode(LabelReading.self, from: JSONEncoder().encode(edited))
        let back = stored.restoring("Vanille")
        XCTAssertEqual(back.ingredients.last?.alcohol, true)
        XCTAssertEqual(back.ingredients.last?.source, .plant)
        XCTAssertEqual(Rules.status(back, overrides: [:], profile: halal), before)
        XCTAssertEqual(back.takenBack, [])
        XCTAssertEqual(TextEdit.apply("Zucker\nVanille", to: edited).ingredients.last?.alcohol, true, "auch von Hand wieder eingetragen")
    }

    // MARK: k5 bis k7

    func testVegetablesAreNotPlantBased() {
        for name in ["jamón vegetales", "presunto vegetais", "prosciutto vegetali"] {
            for diet in Diet.allCases { XCTAssertEqual(verdict(name, diet), .conflicts, name) }
        }
        XCTAssertNotEqual(verdict("gambas vegetales", .vegan), .fits)
        XCTAssertNotEqual(Rules.evaluate(.typed("gelatina vegetales"), override: nil, diet: .vegan, strictness: .normal).verdict, .fits)
        XCTAssertNotEqual(Rules.evaluate(.typed("gelatin vegetables"), override: nil, diet: .vegan, strictness: .normal).verdict, .fits)
        for name in ["jamón vegetal", "natas vegetais", "crème végétale", "grasas vegetales"] { XCTAssertEqual(verdict(name, .vegan), .fits, name) }
    }

    func testCurryPasteAndCreamDishesStayOpen() {
        for name in ["curry paste", "red curry paste", "rote Currypaste", "pasta de curry", "crema de champiñones", "crème de champignons", "crema di funghi", "cream of mushroom"] {
            XCTAssertEqual(verdict(name, .vegan), .unclear, name)
        }
        for name in ["curry powder", "Currypulver", "champiñones", "Champignons"] { XCTAssertEqual(verdict(name, .vegan), .fits, name) }
    }

    func testRennetSubstituteWithHyphen() {
        for name in ["Labaustauschstoff", "Lab-Austauschstoff"] { for diet in Diet.allCases { XCTAssertEqual(verdict(name, diet), .fits, name) } }
        XCTAssertNotEqual(verdict("Lab", .vegan), .fits)
    }

    // MARK: Falsche Freunde

    /// Wörter, die in einer der acht Sprachen Fleisch, Fisch oder Käse sind und in einer anderen etwas Harmloses heißen.
    func testFalseFriendsAreNotCleared() {
        for name in ["peperoni", "peperone", "panela", "rape", "hart", "huid", "piel", "pelle", "crudo", "cotto", "speck", "burro", "cola de pescado", "pesca", "grana", "oca", "mole", "rind", "Rind",
                     "lomo", "tong", "sole", "natas", "room", "Hack", "filet", "choco", "chair", "ham", "fond", "jus"] {
            XCTAssertNotEqual(verdict(name, .vegan), .fits, name)
        }
        XCTAssertEqual(verdict("port", .halal), .conflicts)
    }
}
