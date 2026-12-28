import XCTest
@testable import Zutatenklar

/// Reste aus der Nachprüfung vom 28.12.2026 (r1 bis r4).
final class ResteTests: XCTestCase {
    private func item(_ printed: String, source: Source = .unknown, alcohol: Bool = false) -> ReadIngredient {
        ReadIngredient(printed: printed, name: printed, eNumber: "", source: source, sourceStated: false, alcohol: alcohol, note: "")
    }

    private func reading(_ names: [String], raw: String = "", language: String = "de") -> LabelReading {
        LabelReading(isIngredientList: true, readable: .full, product: ProductInfo(name: "Test", brand: "", labelLanguage: language),
                     rawText: raw, ingredients: names.map { item($0) }, seals: [], mayContain: [], photoTip: "")
    }

    private func status(_ reading: LabelReading, _ diet: Diet) -> CheckStatus {
        Rules.status(reading, overrides: [:], profile: DietProfile(diets: [diet], strictness: .normal))
    }

    private func gaps(_ names: [String], _ raw: String, language: String = "de") -> [String] {
        Rules.missing(in: reading(names, raw: raw, language: language)).map(\.printed)
    }

    // MARK: r1

    func testAnisIsOnlyASpiceWhenTheLanguageSaysSo() {
        let names = ["harina de trigo", "azúcar", "anis", "sal"], raw = "harina de trigo, azúcar, anis, sal"
        for language in ["", "de", "xx", "es", "de/es"] { XCTAssertEqual(status(reading(names, raw: raw, language: language), .halal), .unclear, language) }
        XCTAssertEqual(status(reading(["Mehl", "anis"], language: ""), .halal), .unclear, "Sprache fehlt")
        for language in ["de", "fr", "nl", "en", "pl", "de-DE"] { XCTAssertEqual(status(reading(["Mehl", "Anis"], raw: "Mehl, Anis", language: language), .halal), .fits, language) }
        XCTAssertEqual(gaps(["harina"], "harina, anis, sal", language: "de"), ["anis"], "auch nur im Volltext")
    }

    // MARK: r2

    func testOpenWordsOnlyInTheFullTextAreReported() {
        for word in ["Hack", "Filet", "Korn", "Emulgator", "curry paste", "Speisefett", "Fett 10 %", "Fett", "Protein", "Bratfett", "vet", "fat"] {
            XCTAssertEqual(gaps(["Zucker", "Salz"], "Zucker, \(word), Salz"), [word], word)
            for diet in Diet.allCases { XCTAssertNotEqual(status(reading(["Zucker", "Salz"], raw: "Zucker, \(word), Salz"), diet), .fits, "\(word) \(diet)") }
        }
        XCTAssertEqual(gaps(["Zucker", "Hack"], "Zucker, Hack"), [], "steht in der Aufzählung")
    }

    func testHeadingsAndQualitiesAreNotReported() {
        for raw in ["Zucker, Emulgator: Sonnenblumenlecithin", "Zucker, Emulgator (Sonnenblumenlecithin)", "Zucker, Fett (Palm)", "Zucker, entrahmt", "Zucker, Säuerungsmittel"] {
            XCTAssertEqual(gaps(["Zucker", "Sonnenblumenlecithin", "Palm"], raw), [], raw)
        }
    }

    // MARK: r3

    func testVagueWordInsideOnePieceStaysOpen() {
        for name in ["Zucker und Fett", "Kartoffeln in Fett gebraten", "harina con grasa", "Korn und Zucker", "Mehl, Fett 10 %", "Zucker, Speisefett", "Speisefett", "flour and fat",
                     "farine et graisse", "farina e grassi", "bloem en vet"] {
            for diet in Diet.allCases { XCTAssertNotEqual(status(reading([name]), diet), .fits, "\(name) \(diet)") }
        }
        XCTAssertNotEqual(status(reading(["Milch und Fett"]), .halal), .fits)
    }

    func testClearPairsStillFit() {
        for name in ["huiles et graisses végétales", "aceites y grasas vegetales", "Sonnenblumenöl und -fett", "Mandeln mit Haut",
                     "Kakaopulver mit 10 % Fett", "Kakaopulver (Fett 10 %)", "Zucker und Salz", "Mehl und Wasser", "Kartoffeln in Sonnenblumenöl gebraten", "Palmfett und Rapsöl",
                     "Vollkornmehl und Zucker"] {
            XCTAssertEqual(status(reading([name]), .vegan), .fits, name)
        }
    }

    // MARK: r4

    func testDeletedWordLeavesANoteWhenTheOtherLineIsMilder() {
        for (gone, left, language) in [("Lab", "mikrobielles Lab", "de"), ("Fett", "pflanzliches Fett", "de"), ("anís", "semillas de anís", "es")] {
            let list = reading(["Zucker", gone, left], raw: "Zucker, \(gone), \(left)", language: language)
            let edited = TextEdit.apply("Zucker\n\(left)", to: list)
            XCTAssertEqual(edited.takenBack, [gone])
            XCTAssertNotNil(TraceLine.takenBack(edited))
        }
        XCTAssertEqual(status(reading(["Lab", "mikrobielles Lab"]), .vegetarian), .conflicts)
        // Steht dasselbe noch genauso streng da, gibt es nichts zu vermerken.
        for (gone, left) in [("E471", "Emulgator (E471)"), ("Gelatine", "Speisegelatine, Gelatine"), ("Lab", "Lab vom Kalb")] {
            XCTAssertEqual(TextEdit.apply("Zucker\n\(left)", to: reading(["Zucker", gone, left])).takenBack, [], gone)
        }
    }

    func testDeletedWordKeepsItsNoteWhenOnlyTheAnalysisKnewBetter() {
        var list = reading(["Zucker", "Vanille mit Zucker"])
        list.ingredients.append(item("Vanille", alcohol: true))
        XCTAssertEqual(TextEdit.apply("Zucker\nVanille mit Zucker", to: list).takenBack, ["Vanille"])
    }
}
