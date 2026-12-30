import XCTest
import SwiftData
import PhotoCore
@testable import Kartenwert

/// Münzen, Kamera-Einstellungen, Sprachwechsel und die Fragen zur Ausgabe.
@MainActor
final class CoinAndEditionTests: XCTestCase {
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
        XCTAssertTrue(analysis.coin.issueLine.contains("1975"))
        XCTAssertFalse(analysis.coin.metalLine.isEmpty)
        XCTAssertNotNil(CoinValuation.soldItemsURL(analysis))
        XCTAssertFalse(UnknownPrice.text(analysis).contains(where: \.isNumber), "Die Schätzung der KI (6 bis 10 €) wird nie genannt")
    }

    func testRarityWords() {
        XCTAssertEqual(CoinValuation.rarityWord(0), T("rarity.word.1"))
        XCTAssertEqual(CoinValuation.rarityWord(5), T("rarity.word.3"))
        XCTAssertEqual(CoinValuation.rarityWord(10), T("rarity.word.5"))
    }

    func testCoinWithoutOptionalListsDecodes() throws {
        var json = coinJSON.replacingOccurrences(of: "\"alternatives\": [{\"name\": \"\", \"year\": \"1974\", \"mint_mark\": \"D\", \"variant\": \"\"}],", with: "")
        json = json.replacingOccurrences(of: "\"grade_prices\": [{\"grade\": \"fine\", \"low\": 5, \"high\": 7}, {\"grade\": \"very_fine\", \"low\": 6, \"high\": 10}],", with: "")
        let analysis = try JSONDecoder().decode(CoinAnalysis.self, from: Data(json.utf8))
        XCTAssertNil(analysis.alternatives)
        XCTAssertNil(analysis.gradePrices)
    }

    /// Münzen haben nur einen eigenen Preis; unbestätigte stehen nicht in der Summe.
    func testCoinPriceIsOwnPriceOnly() throws {
        let container = try ModelContainer(for: CollectedCoin.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let sure = CollectedCoin(analysis: try coin(), photo: nil)
        let open = CollectedCoin(analysis: try coin(), photo: nil)
        container.mainContext.insert(sure)
        container.mainContext.insert(open)
        XCTAssertEqual(sure.priceBasis, .unknown)
        sure.quantity = 2
        sure.setOwnPrice(6)
        open.setOwnPrice(100)
        open.identityConfirmed = false
        XCTAssertEqual(Valuation.summary(of: [sure, open]).value, 12, accuracy: 0.001)
        XCTAssertEqual(CoinValuation.count(of: [sure, open]), 3)
    }

    func testAnotherCoinAsksAboutTheOldPrice() throws {
        let container = try ModelContainer(for: CollectedCoin.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let piece = CollectedCoin(analysis: try coin(), photo: nil)
        container.mainContext.insert(piece)
        piece.setOwnPrice(6)
        let analysis = try XCTUnwrap(piece.analysis)
        piece.update(to: analysis.with(coin: analysis.coin))
        XCTAssertEqual(piece.ownPrice, 6, "Nichts geändert")
        piece.update(to: analysis.with(coin: analysis.coin, grade: "fine"))
        XCTAssertEqual(piece.ownPrice, 6, "Anderer Zustand: Der Preis bleibt, die App fragt nach")
        XCTAssertTrue(piece.own.isOpen(for: piece.priceState))
        piece.own.remove()
        XCTAssertEqual(piece.priceBasis, .unknown)
        piece.update(to: analysis)
        XCTAssertEqual(piece.ownPrice, 6, "Zurück beim alten Zustand gilt der alte Stand")
        XCTAssertFalse(piece.own.isOpen(for: piece.priceState))
        let candidate = try XCTUnwrap(analysis.alternatives?.first)
        piece.update(to: analysis.choosing(candidate))
        XCTAssertEqual(piece.year, "1974")
        XCTAssertEqual(piece.name, "5 Mark Kursmünze", "Ohne neuen Namen bleibt der alte")
        XCTAssertEqual(piece.ownPrice, 6, "Nichts verschwindet ohne Rückfrage")
        XCTAssertTrue(piece.own.isOpen(for: piece.priceState))
        piece.own.remove()
        XCTAssertEqual(piece.priceBasis, .unknown)
    }

    /// Datenblatt: Münzen nutzen das eigene Rezept, aber keine zusätzlichen Angaben.
    func testCoinScanSendsNoExtraFields() {
        let answers = OnboardingAnswers(values: ["collects": "game cards", "goal": "sell"])
        let coins = AppRecipe.coinScanConfig(answers: answers)
        XCTAssertEqual(coins.recipeID, "coins")
        XCTAssertTrue(Set(coins.context().keys).isSubset(of: ["goal"]))
        XCTAssertGreaterThanOrEqual(coins.extraShots.count, 1, "Rückseite wird abgefragt")
        XCTAssertNil(AppRecipe.scanConfig(answers: answers).recipeID)
    }

    /// Karte und Münze lassen sich in der Kamera wechseln.
    func testCameraOffersTheOtherKind() {
        var switched = false
        let face = CaptureFace(outline: .card, modes: [CaptureFace.Mode(title: "Münze", isOn: false) { switched = true }], freeWord: "gratis")
        let answers = OnboardingAnswers(values: [:])
        AppRecipe.scanConfig(answers: answers, face: face).captureFace?.modes.first?.action()
        XCTAssertTrue(switched)
        XCTAssertNil(AppRecipe.coinScanConfig(answers: answers).captureFace)
    }

    /// Texte der Abzeichen, der Bezahlseite und des Kerns folgen der gewählten Sprache sofort.
    func testLanguageSwitchReachesAllTexts() {
        let old = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(old, forKey: AppLang.key) }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        let german = (AppRecipe.paywall.headline, AppRecipe.badges.map(\.title), AppRecipe.coreTexts)
        UserDefaults.standard.set("fr", forKey: AppLang.key)
        XCTAssertNotEqual(AppRecipe.paywall.headline, german.0)
        XCTAssertNotEqual(AppRecipe.badges.map(\.title), german.1)
        XCTAssertNotEqual(AppRecipe.coreTexts, german.2)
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

    /// Gefragt wird nur nach Merkmalen, die wirklich nur eine Ausgabe trägt.
    func testQuestionsSeparateTheEditions() {
        let asks = EditionQuiz.asks([(id: 0, imprint: "4/102", hint: "1st Edition Holo"), (id: 1, imprint: "4/102", hint: "Holo")])
        XCTAssertEqual(asks, [EditionQuiz.Ask(optionID: 0, question: .firstEdition)], "Holo tragen beide, das trennt nicht")
        XCTAssertTrue(EditionQuiz.asks([(id: 0, imprint: "4/102", hint: "Holo"), (id: 1, imprint: "6/102", hint: "")]).isEmpty,
                      "Verschiedene Nummern: Die Nummer entscheidet")
        XCTAssertTrue(EditionQuiz.asks([(id: 0, imprint: "4/102", hint: "Holo")]).isEmpty)
    }

    func testFeaturesFromTheVariant() {
        XCTAssertEqual(EditionQuestion.features(of: "1st Edition · Rare Holo"), [.firstEdition, .holo])
        XCTAssertEqual(EditionQuestion.features(of: "1. Auflage"), [.firstEdition])
        XCTAssertEqual(EditionQuestion.features(of: "Unlimited"), [.unlimited])
        XCTAssertEqual(EditionQuestion.features(of: "Reverse Holo"), [.reverseHolo])
        XCTAssertEqual(EditionQuestion.features(of: "Spiegelglanz"), [.other("Spiegelglanz")])
        XCTAssertTrue(EditionQuestion.features(of: " ").isEmpty)
        XCTAssertNotEqual(EditionQuestion.other("PP").text(coin: true), EditionQuestion.other("PP").text(coin: false))
    }

    /// Drei gleiche Münzen zählen dreifach in der Summe; Liste und Tablett sagen das auch.
    func testSeveralCoinsShowTheirCount() throws {
        let container = try ModelContainer(for: CollectedCoin.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let piece = CollectedCoin(analysis: try coin(), photo: nil)
        container.mainContext.insert(piece)
        piece.setOwnPrice(6)
        XCTAssertEqual(PieceRow(coin: piece).price, valueText(6))
        XCTAssertNil(PieceRow(coin: piece).sum)
        XCTAssertEqual(CoinCell.amount(piece), valueText(6))
        piece.quantity = 3
        let row = PieceRow(coin: piece)
        XCTAssertEqual(row.price, T("price.each", valueText(6)))
        XCTAssertEqual(row.sum, T("price.sum", valueText(18)))
        XCTAssertTrue(row.detail.hasSuffix(TN("count.pieces", 3)))
        XCTAssertEqual(CoinCell.amount(piece), "3\u{00A0}×\u{00A0}" + valueText(6))
    }
}
