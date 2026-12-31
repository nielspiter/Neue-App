import PhotoCore
import XCTest
@testable import Zutatenklar

/// Lexikon-Suche ohne Treffer und Foto ohne Zutatenliste.
@MainActor
final class BoldMissesTests: XCTestCase {
    private let halal = DietProfile(diets: [.halal], strictness: .strict)

    private func find(_ query: String, _ filter: LexiconView.Filter = .mine) -> LexiconLookup {
        LexiconLookup.find(query, filter: filter, profile: halal)
    }

    private func hasEntries(_ outcome: LexiconLookup) -> Bool {
        if case .entries(let list) = outcome { return !list.isEmpty }
        return false
    }

    func testUnknownWordIsUnknownInEveryFilter() {
        for filter in LexiconView.Filter.allCases {
            XCTAssertEqual(find("Baobab", filter), .unknown, filter.rawValue)
        }
    }

    /// Früher stand bei „Zucker“: nicht in der Tabelle, gilt als fraglich. Das stimmte nicht.
    func testPlainFoodIsNeverCalledUnclear() {
        for word in ["Zucker", "Weizenmehl"] {
            let outcome = find(word, .all)
            XCTAssertNotEqual(outcome, .unknown, word)
        }
    }

    /// Die Zutat gibt es, nur nicht in dieser Auswahl.
    func testOtherFilterIsNotNothing() {
        XCTAssertTrue(hasEntries(find("E120", .additives)))
        XCTAssertEqual(find("E120", .ingredients), .elsewhere)
    }

    /// Was die Prüfung kennt, findet auch die Suche.
    func testLongerWordingFindsWhatACheckWouldKnow() {
        XCTAssertTrue(hasEntries(find("Speisegelatine vom Rind", .all)))
    }

    func testEmptySearchShowsEverythingUnderAll() {
        XCTAssertEqual(LexiconLookup.known("").count, Lexicon.shared.entries.count)
        XCTAssertTrue(hasEntries(find("  ", .mine)))
    }

    func testLongInputIsShortened() {
        XCTAssertEqual(NotInLexiconView.shown("  Baobab "), "Baobab")
        XCTAssertEqual(NotInLexiconView.shown(String(repeating: "a", count: 40)).count, 29)
    }

    /// Beim Rest einer angefangenen Prüfung heißt es nicht „die ganze Liste“.
    func testStepsForTheRest() {
        XCTAssertEqual(NoIngredientListView.steps(isRest: false).count, 3)
        XCTAssertFalse(NoIngredientListView.steps(isRest: true).contains(T("scan.tip.1")))
    }
}
