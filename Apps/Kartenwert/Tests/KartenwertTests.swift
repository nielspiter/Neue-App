import XCTest
import SwiftData
import PhotoCore
@testable import Kartenwert

final class KartenwertTests: XCTestCase {
    private func demo() throws -> CardAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoCard", withExtension: "json"))
        return try JSONDecoder().decode(CardAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.markets.count, 3)
        XCTAssertEqual(analysis.condition.short, analysis.condition.short.uppercased())
        XCTAssertEqual(analysis.condition.parts.count, 4)
        XCTAssertTrue(analysis.card.isFoil)
    }

    func testUnusableWithoutCard() throws {
        var analysis = try demo()
        analysis.isTradingCard = false
        XCTAssertFalse(analysis.isUsable)
        analysis.isTradingCard = true
        analysis.card.name = " "
        XCTAssertFalse(analysis.isUsable)
    }

    func testSubScoresAreClamped() throws {
        var analysis = try demo()
        analysis.condition.centering = 14
        analysis.condition.corners = -2
        XCTAssertEqual(analysis.condition.parts.map(\.value)[0], 10)
        XCTAssertEqual(analysis.condition.parts.map(\.value)[1], 1)
        analysis.condition.grade = "unbekannt"
        XCTAssertEqual(analysis.condition.safeGrade, "near_mint")
    }

    func testCollectorNumber() {
        XCTAssertEqual(LivePrices.collectorNumber("125/197"), "125")
        XCTAssertEqual(LivePrices.collectorNumber("007"), "7")
        XCTAssertEqual(LivePrices.collectorNumber("LOB-EN005"), "LOB-EN005")
        XCTAssertEqual(LivePrices.collectorNumber(""), "")
    }

    func testParsers() {
        let scryfall = Data(#"{"prices":{"eur":"1.20","eur_foil":"4.50","usd":null}}"#.utf8)
        XCTAssertEqual(LivePrices.parseScryfall(scryfall, foil: false), 1.2)
        XCTAssertEqual(LivePrices.parseScryfall(scryfall, foil: true), 4.5)

        let list = Data(#"[{"id":"sv03-125","localId":"125","name":"X"},{"id":"sv03-223","localId":"223","name":"X"}]"#.utf8)
        XCTAssertEqual(LivePrices.pickTCGdexCard(list, number: "223/197"), "sv03-223")
        XCTAssertNil(LivePrices.pickTCGdexCard(list, number: ""))
        XCTAssertNil(LivePrices.pickTCGdexCard(list, number: "1"))

        let tcgdex = Data(#"{"pricing":{"cardmarket":{"unit":"EUR","trend":2.5,"avg30":2.1,"trend-holo":9.9}}}"#.utf8)
        XCTAssertEqual(LivePrices.parseTCGdex(tcgdex, foil: false), 2.5)
        XCTAssertEqual(LivePrices.parseTCGdex(tcgdex, foil: true), 9.9)

        // Beleg-Links: nur https, YGOPRODeck nur bei eindeutigem Treffer.
        let withLink = Data(#"{"prices":{"eur":"1.20"},"scryfall_uri":"https://scryfall.com/card/lea/161/fireball"}"#.utf8)
        XCTAssertEqual(LivePrices.scryfallLink(withLink)?.host, "scryfall.com")
        XCTAssertNil(LivePrices.scryfallLink(Data(#"{"scryfall_uri":"http://x.example/a"}"#.utf8)))
        let ygoWithLink = Data(#"{"data":[{"ygoprodeck_url":"https://ygoprodeck.com/card/dark-magician-4003","card_prices":[{"cardmarket_price":"0.50"}]}]}"#.utf8)
        XCTAssertEqual(LivePrices.ygoLink(ygoWithLink)?.host, "ygoprodeck.com")
        XCTAssertEqual(LivePrices.parseYGOPRODeck(ygoWithLink), 0.5)
        XCTAssertEqual(LivePrices.tcgdexLink(id: "sv03-223")?.absoluteString, "https://api.tcgdex.net/v2/en/cards/sv03%2D223")

        let ygo = Data(#"{"data":[{"name":"X","card_prices":[{"cardmarket_price":"0.35","tcgplayer_price":"0.20"}]}]}"#.utf8)
        XCTAssertEqual(LivePrices.parseYGOPRODeck(ygo), 0.35)
        XCTAssertNil(LivePrices.parseYGOPRODeck(Data("{}".utf8)))
    }

    func testLiveOnlyForSupportedGamesInEuro() throws {
        var card = try demo().card
        XCTAssertFalse(LivePrices.isSupported(card, currency: "EUR"))
        card.game = "magic"
        XCTAssertTrue(LivePrices.isSupported(card, currency: "EUR"))
        XCTAssertFalse(LivePrices.isSupported(card, currency: "USD"))
    }

    func testUnitValueUsesLivePriceAdjustedForCondition() throws {
        var analysis = try demo()
        XCTAssertEqual(Valuation.unitValue(analysis: analysis, live: nil), 92)
        analysis.condition.grade = "played"
        let live = LiveQuote(trend: 100, currency: "EUR", source: "Test", fetchedAt: .now)
        XCTAssertEqual(Valuation.unitValue(analysis: analysis, live: live), 45, accuracy: 0.001)
        let dollars = LiveQuote(trend: 100, currency: "USD", source: "Test", fetchedAt: .now)
        XCTAssertEqual(Valuation.unitValue(analysis: analysis, live: dollars), 92)
    }

    func testGradingAdvice() throws {
        var analysis = try demo()
        // 185 − 92 − 35 = 58 → lohnt sich
        XCTAssertEqual(Valuation.gradingAdvice(for: analysis).verdict, .worthIt)
        XCTAssertEqual(Valuation.gradingAdvice(for: analysis).netGain, 58, accuracy: 0.001)
        analysis.grading.gradedValue = 140
        XCTAssertEqual(Valuation.gradingAdvice(for: analysis).verdict, .maybe)
        analysis.grading.gradedValue = 100
        XCTAssertEqual(Valuation.gradingAdvice(for: analysis).verdict, .notWorth)
        analysis.grading.expectedGrade = ""
        analysis.grading.gradedValue = 500
        XCTAssertEqual(Valuation.gradingAdvice(for: analysis).verdict, .notWorth)
    }

    func testStaleness() {
        XCTAssertTrue(Valuation.isStale(nil))
        XCTAssertFalse(Valuation.isStale(Date(timeIntervalSinceNow: -86_400)))
        XCTAssertTrue(Valuation.isStale(Date(timeIntervalSinceNow: -20 * 86_400)))
    }

    @MainActor
    func testCollectionSummary() throws {
        let container = try ModelContainer(for: CollectedCard.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let analysis = try demo()
        let first = CollectedCard(analysis: analysis, photo: nil)
        first.quantity = 2
        first.purchasePrice = 50
        first.forTrade = true
        var cheap = analysis
        cheap.card.game = "sports"
        cheap.price = PriceEstimate(low: 1, typical: 2, high: 3)
        let second = CollectedCard(analysis: cheap, photo: nil)
        context.insert(first)
        context.insert(second)

        let summary = Valuation.summary(of: [first, second])
        XCTAssertEqual(summary.totalValue, 186, accuracy: 0.001)
        XCTAssertEqual(summary.cardCount, 3)
        XCTAssertEqual(summary.uniqueCount, 2)
        XCTAssertEqual(summary.invested, 100, accuracy: 0.001)
        XCTAssertEqual(summary.gain, 84, accuracy: 0.001)
        XCTAssertEqual(summary.forTradeCount, 2)

        XCTAssertEqual(Valuation.valueByGame([first, second]).first?.game, .other)
        XCTAssertEqual(Valuation.topCards([second, first]).first?.name, first.name)
        XCTAssertEqual(Valuation.unprotectedValuable([first, second])?.name, first.name)
        first.storage = "toploader"
        XCTAssertNil(Valuation.unprotectedValuable([first, second]))
        let milestones = Valuation.milestones([first, second])
        XCTAssertEqual(milestones.map(\.reached), [true, false, true, true, false, false])
    }

    func testTierForLaypeople() {
        XCTAssertEqual(Valuation.tier(150), .valuable)
        XCTAssertEqual(Valuation.tier(5), .medium)
        XCTAssertEqual(Valuation.tier(0.2), .bulk)
    }

    func testLiveCaveatForNonEnglishAndYugioh() throws {
        var card = try demo().card
        card.game = "pokemon"
        card.language = "English"
        XCTAssertNil(Valuation.liveCaveat(for: card))
        card.language = "Deutsch"
        XCTAssertNotNil(Valuation.liveCaveat(for: card))
        card.language = ""
        card.game = "yugioh"
        XCTAssertNotNil(Valuation.liveCaveat(for: card))
    }

    func testOldAnswersWithoutAlternativesStillDecode() throws {
        let analysis = try demo()
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(analysis)) as? [String: Any])
        json.removeValue(forKey: "alternatives")
        let decoded = try JSONDecoder().decode(CardAnalysis.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertNil(decoded.alternatives)
    }

    @MainActor
    func testCSVExportHasHeaderAndRows() throws {
        let container = try ModelContainer(for: CollectedCard.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        var analysis = try demo()
        analysis.card.name = "Test; Karte"
        let card = CollectedCard(analysis: analysis, photo: nil)
        container.mainContext.insert(card)
        let lines = Valuation.csv([card]).components(separatedBy: "\n")
        XCTAssertEqual(lines.count, 2)
        XCTAssertTrue(lines[1].hasPrefix("\"Test; Karte\""))
    }

    @MainActor
    func testCollectionRangeContainsValue() throws {
        let container = try ModelContainer(for: CollectedCard.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let card = CollectedCard(analysis: try demo(), photo: nil)
        card.quantity = 2
        container.mainContext.insert(card)
        let range = Valuation.collectionRange([card])
        let total = Valuation.summary(of: [card]).totalValue
        XCTAssertLessThanOrEqual(range.low, total + 0.001)
        XCTAssertGreaterThanOrEqual(range.high, total - 0.001)
    }

    func testAlbumPageAdviceAndTotal() throws {
        XCTAssertEqual(Valuation.pileAdvice(25), .single)
        XCTAssertEqual(Valuation.pileAdvice(3), .bundle)
        XCTAssertEqual(Valuation.pileAdvice(0.1), .keep)
        var analysis = try demo()
        analysis.otherCards = [
            OtherCard(name: "Pikachu", setName: "", number: "", typical: 1.5),
            OtherCard(name: " ", setName: "X", number: "1", typical: 99),
            OtherCard(name: "Glurak", setName: "Basis", number: "4/102", typical: 40),
        ]
        let others = Valuation.otherCards(analysis)
        XCTAssertEqual(others.map(\.name), ["Glurak", "Pikachu"])
        XCTAssertEqual(Valuation.pageTotal(main: 10, others: others), 51.5, accuracy: 0.001)
        XCTAssertEqual(others[0].label, "Glurak · Basis · 4/102")
    }

    func testOldAnswersWithoutOtherCardsStillDecode() throws {
        let analysis = try demo()
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(analysis)) as? [String: Any])
        json.removeValue(forKey: "other_cards")
        let decoded = try JSONDecoder().decode(CardAnalysis.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertTrue(Valuation.otherCards(decoded).isEmpty)
    }

    func testManualLookupBuildsSupportedFacts() {
        let facts = PriceLookupView.facts(game: .magic, name: " Lightning Bolt ", setCode: "M10", number: "146", foil: true)
        XCTAssertEqual(facts.lookupName, "Lightning Bolt")
        XCTAssertTrue(facts.isFoil)
        XCTAssertTrue(facts.isEnglishPrint)
        XCTAssertTrue(LivePrices.isSupported(facts, currency: "EUR"))
        XCTAssertFalse(LivePrices.isSupported(PriceLookupView.facts(game: .magic, name: " ", setCode: "", number: "", foil: false), currency: "EUR"))
    }

    @MainActor
    func testBundleListingCountsBulkCards() throws {
        let container = try ModelContainer(for: CollectedCard.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        var analysis = try demo()
        analysis.price = PriceEstimate(low: 0.05, typical: 0.1, high: 0.2, currency: "EUR")
        let card = CollectedCard(analysis: analysis, photo: nil)
        card.quantity = 3
        container.mainContext.insert(card)
        let text = Valuation.bundleListing([card])
        XCTAssertTrue(text.contains("3"))
        XCTAssertFalse(text.contains("€"), "Paket-Inserat ohne Preisversprechen")
    }
}

