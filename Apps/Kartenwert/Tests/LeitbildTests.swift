import XCTest
import SwiftData
import PhotoCore
@testable import Kartenwert

/// Tests für den Bau nach Platz 1 je Bildschirm (Münzen, Seltenheit, Ordner-Füllstand).
@MainActor
final class LeitbildTests: XCTestCase {
    private let coinJSON = """
    {"is_coin": true,
     "coin": {"name": "5 Mark Kursmünze", "country": "Deutschland", "year": "1975", "mint_mark": "D", "denomination": "5 Mark",
              "series": "", "variant": "", "metal": "silver", "fineness": "625/1000", "weight_grams": 11.2},
     "identification_confidence": "medium",
     "alternatives": [{"name": "", "year": "1974", "mint_mark": "D", "variant": ""}],
     "rarity": 2,
     "condition": {"grade": "very_fine", "wear": "leicht abgegriffen", "scratches": "", "toning": "", "summary": "gut erhalten"},
     "price": {"low": 6, "typical": 8, "high": 10, "currency": "EUR"},
     "grade_prices": [{"grade": "fine", "low": 5, "high": 7}, {"grade": "very_fine", "low": 6, "high": 10}],
     "authenticity": {"concerns": false, "note": ""},
     "search_query": "5 Mark 1975 D", "note": ""}
    """

    private func coin() throws -> CoinAnalysis {
        try JSONDecoder().decode(CoinAnalysis.self, from: Data(coinJSON.utf8))
    }

    /// Vorführ-Ergebnis für Münzen (Bildschirmfotos ohne Vermittler) muss sich lesen lassen.
    func testDemoCoinDecodes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoCoin", withExtension: "json"))
        let analysis = try JSONDecoder().decode(CoinAnalysis.self, from: Data(contentsOf: url))
        XCTAssertTrue(analysis.isUsable)
    }

    func testCoinDecodesAndDescribesItself() throws {
        let analysis = try coin()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertTrue(analysis.coin.isPrecious)
        XCTAssertTrue(analysis.coin.issueLine.contains("1975"))
        XCTAssertFalse(analysis.coin.metalLine.isEmpty)
        XCTAssertEqual(analysis.rarityFraction, 0.2, accuracy: 0.001)
        XCTAssertEqual(analysis.gradePrices?.count, 2)
        XCTAssertEqual(CoinValuation.tier(of: analysis), .medium)
        XCTAssertNotNil(CoinValuation.soldItemsURL(analysis))
    }

    func testCoinWithoutOptionalListsDecodes() throws {
        var json = coinJSON.replacingOccurrences(of: "\"alternatives\": [{\"name\": \"\", \"year\": \"1974\", \"mint_mark\": \"D\", \"variant\": \"\"}],", with: "")
        json = json.replacingOccurrences(of: "\"grade_prices\": [{\"grade\": \"fine\", \"low\": 5, \"high\": 7}, {\"grade\": \"very_fine\", \"low\": 6, \"high\": 10}],", with: "")
        let analysis = try JSONDecoder().decode(CoinAnalysis.self, from: Data(json.utf8))
        XCTAssertNil(analysis.alternatives)
        XCTAssertNil(analysis.gradePrices)
    }

    /// Messlatte Nr. 37: unbestätigte Münzen stehen nicht in der Summe.
    func testOpenCoinsStayOutOfTheSum() throws {
        let container = try ModelContainer(for: CollectedCoin.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let sure = CollectedCoin(analysis: try coin(), photo: nil)
        sure.quantity = 2
        let open = CollectedCoin(analysis: try coin(), photo: nil)
        open.identityConfirmed = false
        context.insert(sure)
        context.insert(open)
        let range = CoinValuation.range(of: [sure, open])
        XCTAssertEqual(range.low, 12, accuracy: 0.001)
        XCTAssertEqual(range.high, 20, accuracy: 0.001)
        XCTAssertEqual(CoinValuation.count(of: [sure, open]), 3)
    }

    func testCardRarityFollowsPrintedRarity() {
        let common = Valuation.rarityFraction(rarity: "Common", variant: "")
        let holo = Valuation.rarityFraction(rarity: "Rare", variant: "Holo")
        let secret = Valuation.rarityFraction(rarity: "Secret Rare", variant: "")
        XCTAssertLessThan(common, holo)
        XCTAssertLessThan(holo, secret)
        XCTAssertFalse(Valuation.rarityWord(secret).isEmpty)
    }

    func testFolderFillCountsTheLastPage() {
        XCTAssertEqual(FolderGrid.fill(0), 0)
        XCTAssertEqual(FolderGrid.fill(9), 1)
        XCTAssertEqual(FolderGrid.fill(10), 1.0 / 9, accuracy: 0.001)
        XCTAssertEqual(FolderGrid.fill(13), 4.0 / 9, accuracy: 0.001)
    }

    /// Datenblatt: Münzen nutzen das eigene Rezept, aber keine zusätzlichen Angaben; „Zustand schätzen“ sendet nichts extra.
    func testCoinAndConditionScansSendNoExtraFields() {
        let answers = OnboardingAnswers(values: ["collects": "game cards", "goal": "sell"])
        let coins = AppRecipe.coinScanConfig(answers: answers, focusCondition: true)
        XCTAssertEqual(coins.recipeID, "coins")
        XCTAssertTrue(Set(coins.context().keys).isSubset(of: ["goal"]))
        XCTAssertGreaterThanOrEqual(coins.extraShots.count, 1, "Rückseite wird abgefragt")
        let cards = AppRecipe.scanConfig(answers: answers, focusCondition: true)
        XCTAssertNil(cards.recipeID)
        XCTAssertEqual(Set(cards.context().keys), Set(AppRecipe.scanConfig(answers: answers).context().keys))
    }

    /// Ausgabe Frage für Frage (Blindtest Claude Runde 4): Ja entscheidet, Nein schließt aus, Weiß nicht überspringt.
    func testEditionQuizFollowsTheAnswers() {
        let ids = [0, 1, 2]
        // Eine einzige Ausgabe steht sofort fest (nur noch „Diese Ausgabe nehmen“).
        XCTAssertEqual(EditionQuiz.evaluate(optionIDs: [0], askableIDs: [0], answers: []).decided, 0)
        // Ohne Antwort: erste Frage.
        XCTAssertEqual(EditionQuiz.evaluate(optionIDs: ids, askableIDs: ids, answers: []).question, 0)
        // Ja nimmt die erfragte Ausgabe.
        let yes = EditionQuiz.evaluate(optionIDs: ids, askableIDs: ids, answers: [.unsure, .yes])
        XCTAssertEqual(yes.decided, 1)
        XCTAssertNil(yes.question)
        // Weiß nicht schließt nichts aus, Nein schon.
        let skipped = EditionQuiz.evaluate(optionIDs: ids, askableIDs: ids, answers: [.unsure, .no])
        XCTAssertEqual(skipped.question, 2)
        XCTAssertEqual(skipped.remaining, [0, 2])
        // Bleibt nach Nein nur eine Ausgabe, steht sie fest.
        XCTAssertEqual(EditionQuiz.evaluate(optionIDs: ids, askableIDs: ids, answers: [.no, .no]).decided, 2)
        // Nach der letzten Frage ohne Ergebnis: Liste der übrigen Ausgaben, nichts vorausgewählt.
        let open = EditionQuiz.evaluate(optionIDs: ids, askableIDs: ids, answers: [.unsure, .unsure, .unsure])
        XCTAssertNil(open.question)
        XCTAssertNil(open.decided)
        XCTAssertEqual(open.remaining, ids)
        // Ausgaben ohne Merkmal werden nicht erfragt, bleiben aber in der Liste.
        let partial = EditionQuiz.evaluate(optionIDs: ids, askableIDs: [0], answers: [.no])
        XCTAssertNil(partial.question)
        XCTAssertEqual(partial.remaining, [1, 2])
    }

    /// Eine konkrete Frage je Merkmal statt „Siehst du das: …?“.
    func testEditionQuestionNamesOneVisibleThing() {
        XCTAssertEqual(EditionQuestion.of("1st Edition · Rare Holo"), .firstEdition)
        XCTAssertEqual(EditionQuestion.of("1. Auflage"), .firstEdition)
        XCTAssertEqual(EditionQuestion.of("Unlimited"), .unlimited)
        XCTAssertEqual(EditionQuestion.of("Reverse Holo"), .reverseHolo)
        XCTAssertEqual(EditionQuestion.of("Holo"), .holo)
        XCTAssertEqual(EditionQuestion.of("Spiegelglanz"), .other("Spiegelglanz"))
        XCTAssertFalse(EditionQuestion.holo.text(coin: false).isEmpty)
        XCTAssertNotEqual(EditionQuestion.other("PP").text(coin: true), EditionQuestion.other("PP").text(coin: false))
    }
}
