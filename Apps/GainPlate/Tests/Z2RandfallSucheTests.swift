import XCTest
@testable import GainPlate

/// DA-Z2-0008: Randfälle der Suchreihung `GermanFoodSearch.rank` mit der Grundlebensmittel-Liste (GP-0002): leere
/// Eingabe, Leerraum, Groß/Klein, Umlaute und die Wortende-Regel ab 4 Zeichen.
final class Z2RandfallSucheTests: XCTestCase {
    private let kleineListe: [Grundlebensmittel] = [
        Grundlebensmittel(name: "Weizenmehl", synonyme: ["Mehl"]),
        Grundlebensmittel(name: "Haselnuss", synonyme: []),
        Grundlebensmittel(name: "Vollkornreis", synonyme: []),
        Grundlebensmittel(name: "Schwarztee", synonyme: ["Tee"])
    ]

    private func names(_ query: String, _ foods: [GermanFood], list: [Grundlebensmittel]? = nil, limit: Int = 30) -> [String] {
        GermanFoodSearch.rank(query, in: foods, limit: limit, grundlebensmittel: list ?? kleineListe).map { $0.name }
    }

    private func bundleListe() throws -> [Grundlebensmittel] {
        let url = Bundle(for: PlanStore.self).url(forResource: Grundlebensmittel.dateiname, withExtension: "json")
            ?? Bundle.main.url(forResource: Grundlebensmittel.dateiname, withExtension: "json")
        let data = try Data(contentsOf: try XCTUnwrap(url, "grundlebensmittel.json fehlt im App-Paket"))
        return try Grundlebensmittel.laden(aus: data)
    }

    private let mehlFoods = [GermanFood(id: "1", name: "Mehlschwitze"), GermanFood(id: "2", name: "Weizenmehl"),
                             GermanFood(id: "3", name: "Mehlspeise")]

    // MARK: Leer und Leerraum

    func testEmptyQueryGivesNoResultsWithAndWithoutList() throws {
        XCTAssertEqual(names("", mehlFoods), [])
        XCTAssertEqual(names("", mehlFoods, list: []), [])
        XCTAssertEqual(names("", mehlFoods, list: try bundleListe()), [])
    }

    func testWhitespaceOnlyQueryGivesNoResults() {
        for query in [" ", "   ", "\t", "\n", " \t \n ", "\u{00A0}"] {
            XCTAssertEqual(names(query, mehlFoods), [], "„\(query.debugDescription)“")
        }
    }

    func testPunctuationOnlyQueryGivesNoResults() {
        XCTAssertEqual(names(",", mehlFoods), [])
        XCTAssertEqual(names(" ( ) - ", mehlFoods), [])
    }

    func testSurroundingWhitespaceIsIgnored() {
        XCTAssertEqual(names("  mehl  ", mehlFoods), names("mehl", mehlFoods))
        XCTAssertEqual(names("\tMehl\n", mehlFoods).first, "Weizenmehl")
    }

    func testEmptyFoodListAndZeroLimit() {
        XCTAssertEqual(names("mehl", []), [])
        XCTAssertEqual(names("mehl", mehlFoods, limit: 0), [])
        XCTAssertEqual(names("mehl", mehlFoods, limit: 1), ["Weizenmehl"])
    }

    // MARK: Groß und Klein

    func testCaseDoesNotChangeTheRanking() {
        let expected = names("mehl", mehlFoods)
        XCTAssertEqual(expected.first, "Weizenmehl")
        for query in ["MEHL", "Mehl", "mEhL", "mehl"] {
            XCTAssertEqual(names(query, mehlFoods), expected, query)
        }
    }

    func testCaseOfFoodNameDoesNotMatter() {
        let foods = [GermanFood(id: "1", name: "MEHLSCHWITZE"), GermanFood(id: "2", name: "weizenmehl")]
        XCTAssertEqual(names("Mehl", foods), ["weizenmehl", "MEHLSCHWITZE"])
    }

    // MARK: Umlaute

    func testUmlautSpellingsFindTheSameEntry() {
        let foods = [GermanFood(id: "1", name: "Käse"), GermanFood(id: "2", name: "Kuchen")]
        for query in ["Käse", "käse", "KÄSE", "kaese", "KAESE", "kase", "Ka\u{0308}se"] {
            XCTAssertEqual(names(query, foods), ["Käse"], query.debugDescription)
        }
    }

    func testUmlautInFoodNameFoundWithAeOeUeAndPlainLetters() {
        let foods = [GermanFood(id: "1", name: "Müsli"), GermanFood(id: "2", name: "Möhre"), GermanFood(id: "3", name: "Bärlauch")]
        XCTAssertEqual(names("muesli", foods), ["Müsli"])
        XCTAssertEqual(names("musli", foods), ["Müsli"])
        XCTAssertEqual(names("moehre", foods), ["Möhre"])
        XCTAssertEqual(names("mohre", foods), ["Möhre"])
        XCTAssertEqual(names("baerlauch", foods), ["Bärlauch"])
        XCTAssertEqual(names("barlauch", foods), ["Bärlauch"])
    }

    func testEszettEqualsSs() {
        let foods = [GermanFood(id: "1", name: "Süßkartoffel"), GermanFood(id: "2", name: "Weißkohl")]
        XCTAssertEqual(names("weisskohl", foods), ["Weißkohl"])
        XCTAssertEqual(names("Weißkohl", foods), ["Weißkohl"])
        XCTAssertEqual(names("suesskartoffel", foods), ["Süßkartoffel"])
        XCTAssertEqual(names("süßkartoffel", foods), ["Süßkartoffel"])
    }

    func testEnglishEntriesAreHiddenEvenWithExactMatch() {
        let foods = [GermanFood(id: "1", name: "Flour", language: "en"), GermanFood(id: "2", name: "Mehl", language: "de")]
        XCTAssertEqual(names("flour", foods), [])
        XCTAssertEqual(names("mehl", foods), ["Mehl"])
    }

    func testUmlautQueryKeepsGrundlebensmittelFirst() {
        let list = [Grundlebensmittel(name: "Käse", synonyme: ["Schnittkäse"])]
        let foods = [GermanFood(id: "1", name: "Käsekuchen"), GermanFood(id: "2", name: "Schnittkäse, Gouda"),
                     GermanFood(id: "3", name: "Käsespätzle")]
        for query in ["Käse", "kaese", "KASE"] {
            XCTAssertEqual(names(query, foods, list: list).first, "Schnittkäse, Gouda", query)
        }
    }

    // MARK: Wortende-Regel (ab 4 Zeichen)

    func testWordEndRuleAppliesFromFourLetters() {
        // „reis“ hat genau 4 Zeichen: Vollkornreis (Grundlebensmittel mit „reis“ am Ende) vor Wortanfang-Treffer.
        let foods = [GermanFood(id: "1", name: "Reisnudeln"), GermanFood(id: "2", name: "Vollkornreis")]
        XCTAssertEqual(names("reis", foods), ["Vollkornreis", "Reisnudeln"])
        XCTAssertEqual(names("REIS", foods), ["Vollkornreis", "Reisnudeln"])
        XCTAssertEqual(names("nuss", [GermanFood(id: "1", name: "Nussecke"), GermanFood(id: "2", name: "Haselnuss")]),
                       ["Haselnuss", "Nussecke"])
    }

    func testWordEndRuleDoesNotApplyBelowFourLetters() {
        // „eis“ hat 3 Zeichen: Vollkornreis wird nicht hochgezogen, der Wortanfang-Treffer bleibt vorn.
        let foods = [GermanFood(id: "1", name: "Vollkornreis"), GermanFood(id: "2", name: "Eisbergsalat")]
        XCTAssertEqual(names("eis", foods), ["Eisbergsalat", "Vollkornreis"])
        XCTAssertEqual(names("EIS", foods), ["Eisbergsalat", "Vollkornreis"])
    }

    func testShortExactMatchStillWins() {
        let foods = [GermanFood(id: "1", name: "Eisbergsalat"), GermanFood(id: "2", name: "Vollkornreis"),
                     GermanFood(id: "3", name: "Eis")]
        XCTAssertEqual(names("eis", foods).first, "Eis")
        XCTAssertEqual(names("ei", [GermanFood(id: "1", name: "Eier"), GermanFood(id: "2", name: "Ei")]).first, "Ei")
    }

    func testOneAndTwoLetterQueriesStayInOldOrder() {
        let foods = [GermanFood(id: "1", name: "Tee"), GermanFood(id: "2", name: "Teewurst"), GermanFood(id: "3", name: "Mate")]
        // Wortanfang vor „enthält“, innerhalb gleich: kürzerer Name zuerst.
        XCTAssertEqual(names("t", foods), ["Tee", "Teewurst", "Mate"])
        XCTAssertEqual(names("te", foods), ["Tee", "Teewurst", "Mate"])
    }

    func testListEntryNeverAddsNewResults() {
        // Eintrag der Liste ohne passenden Datensatz: kein Treffer, auch nicht für kurze oder lange Eingaben.
        let foods = [GermanFood(id: "1", name: "Brötchen")]
        for query in ["tee", "nuss", "haselnuss", "weizenmehl"] {
            XCTAssertEqual(names(query, foods), [], query)
        }
    }

    func testBundleListWithEdgeQueriesDoesNotChangeEmptyResult() throws {
        let list = try bundleListe()
        XCTAssertFalse(list.isEmpty)
        for query in ["", "  ", "ä", "ß", "Ä"] {
            XCTAssertNoThrow(GermanFoodSearch.rank(query, in: mehlFoods, grundlebensmittel: list))
        }
        XCTAssertEqual(GermanFoodSearch.rank("  ", in: mehlFoods, grundlebensmittel: list).count, 0)
    }
}
