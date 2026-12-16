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

    func testRangeCollapsesWhenEndsLookEqual() {
        XCTAssertFalse(Valuation.rangeText(194.02, 194.43).contains("–"))
        XCTAssertTrue(Valuation.rangeText(1, 3).contains("–"))
    }

    func testEstimatedSumsHaveNoCents() {
        XCTAssertFalse(Valuation.coarseRangeText(1.02, 1.43).contains(","), "keine Scheingenauigkeit")
        XCTAssertFalse(Valuation.coarseRangeText(1.02, 1.43).contains("–"))
        let sum = Valuation.sumText(low: 101.02, high: 103.4)
        XCTAssertFalse(sum.contains(",") || sum.contains("."), sum)
        XCTAssertEqual(Valuation.coarseRangeText(0.1, 0.3), T("approx.belowOne", Money.format(1, currency: "EUR")))
    }

    /// Nr. 37: Das Inserat schlägt nur einen Preis vor, wenn er belegt ist (Marktpreis oder eigene Angabe).
    @MainActor
    func testListingSuggestsNoPriceWithoutProof() throws {
        let container = try ModelContainer(for: CollectedCard.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let analysis = try demo() // wie das Beispiel-Ergebnis: kein Marktpreis, Schätzung 78–110 €
        let card = CollectedCard(analysis: analysis, photo: nil)
        container.mainContext.insert(card)
        XCTAssertEqual(Valuation.basis(of: card), .unverified)
        XCTAssertNil(Valuation.suggestedAskingPrice(card))
        XCTAssertFalse(Valuation.singleListing(card, askingPrice: Valuation.suggestedAskingPrice(card)).text.contains("€"))

        var cheapAnalysis = analysis
        cheapAnalysis.price = PriceEstimate(low: 1, typical: 2, high: 3)
        let cheap = CollectedCard(analysis: cheapAnalysis, photo: nil)
        container.mainContext.insert(cheap)
        XCTAssertNil(Valuation.suggestedAskingPrice(cheap), "Schätzung ist kein Beleg")

        card.identityConfirmed = false
        card.ownPrice = 95
        card.ownPriceAt = .now
        XCTAssertNil(Valuation.suggestedAskingPrice(card), "offene Karte: kein Vorschlag")
        card.identityConfirmed = true
        XCTAssertEqual(Valuation.suggestedAskingPrice(card), 95)
    }

    func testDemoCardHasNoDemoPrefix() throws {
        XCTAssertFalse(try demo().card.name.hasPrefix("Demo"))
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
        first.apply(LiveQuote(trend: 96, currency: "EUR", source: "Test", fetchedAt: .now))
        var cheap = analysis
        cheap.card.game = "sports"
        cheap.price = PriceEstimate(low: 1, typical: 2, high: 3)
        let second = CollectedCard(analysis: cheap, photo: nil)
        context.insert(first)
        context.insert(second)

        let summary = Valuation.summary(of: [first, second])
        XCTAssertEqual(summary.provenValue, 192, accuracy: 0.001)
        XCTAssertEqual(summary.low, 193, accuracy: 0.001)
        XCTAssertEqual(summary.high, 195, accuracy: 0.001)
        XCTAssertEqual(summary.cardCount, 3)
        XCTAssertEqual(summary.uniqueCount, 2)
        XCTAssertEqual(summary.invested, 100, accuracy: 0.001)
        XCTAssertEqual(summary.gainLow, 92, accuracy: 0.001)
        XCTAssertEqual(summary.forTradeCount, 2)

        XCTAssertEqual(Valuation.valueByGame([first, second]).first?.game, .other)
        XCTAssertEqual(Valuation.topCards([second, first]).first?.name, first.name)
        XCTAssertEqual(Valuation.unprotectedValuable([first, second])?.name, first.name)
        first.storage = "toploader"
        XCTAssertNil(Valuation.unprotectedValuable([first, second]))
        let milestones = Valuation.milestones([first, second])
        XCTAssertEqual(milestones.map(\.reached), [true, false, true, true, false, false])
    }

    /// Fester Prüffall zu Messlatte Nr. 37 und 38: Herkunft je Preis, Schätzung nur als Spanne,
    /// wertvolle Karte ohne Beleg und offene Erkennung bleiben überall ohne Zahl und außerhalb der Summe.
    @MainActor
    func testPriceOriginStaysSeparateEverywhere() throws {
        let container = try ModelContainer(for: CollectedCard.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let analysis = try demo() // KI schätzt 78–110 €, kein Marktpreis

        let market = CollectedCard(analysis: analysis, photo: nil)
        market.apply(LiveQuote(trend: 100, currency: "EUR", source: "Quelle A", fetchedAt: .now, link: URL(string: "https://example.org/karte")))
        let unproven = CollectedCard(analysis: analysis, photo: nil)
        var cheapAnalysis = analysis
        cheapAnalysis.price = PriceEstimate(low: 1, typical: 2, high: 3)
        let cheap = CollectedCard(analysis: cheapAnalysis, photo: nil)
        let open = CollectedCard(analysis: analysis, photo: nil)
        open.identityConfirmed = false
        open.apply(LiveQuote(trend: 500, currency: "EUR", source: "Quelle A", fetchedAt: .now))
        for card in [market, unproven, cheap, open] { context.insert(card) }

        // Herkunft je Karte
        XCTAssertTrue(Valuation.basis(of: market).isProven)
        XCTAssertEqual(Valuation.basis(of: market).range?.low ?? 0, 100, accuracy: 0.001)
        XCTAssertEqual(Valuation.basis(of: unproven), .unverified)
        XCTAssertEqual(Valuation.basis(of: cheap), .estimate(low: 1, high: 3))
        XCTAssertEqual(Valuation.basis(of: open), .open)

        // Texte: belegt ohne „etwa“, Schätzung mit „etwa“ und Spanne, sonst keine Zahl
        XCTAssertFalse(Valuation.priceText(Valuation.basis(of: market), currency: "EUR").contains(T("approx")))
        let cheapText = Valuation.priceText(Valuation.basis(of: cheap), currency: "EUR")
        XCTAssertTrue(cheapText.hasPrefix(T("approx")))
        XCTAssertTrue(cheapText.contains("–"))
        // Listen, eine Regel (Blindtest Claude Runde 6, Start Nr. 4): Spanne ohne „ca.“, geschätzter Einzelwert mit „ca.“,
        // belegt unverändert.
        let cheapList = Valuation.listPriceText(Valuation.basis(of: cheap), currency: "EUR")
        XCTAssertEqual(cheapList, Valuation.rangeText(1, 3, currency: "EUR"))
        XCTAssertTrue(cheapList.contains("–"))
        XCTAssertEqual(Valuation.listPriceText(.estimate(low: 4, high: 4), currency: "EUR"),
                       T("approx.short", Valuation.rangeText(4, 4, currency: "EUR")))
        XCTAssertEqual(Valuation.listSumText(low: 5, high: 5), Valuation.sumRangeText(low: 5, high: 5))
        XCTAssertEqual(Valuation.listSumText(low: 5, high: 9), Valuation.coarseRangeText(5, 9))
        XCTAssertEqual(Valuation.listSumText(low: 5.2, high: 5.4), T("approx.short", Valuation.coarseRangeText(5.2, 5.4)))
        XCTAssertEqual(Valuation.listPriceText(Valuation.basis(of: market), currency: "EUR"),
                       Valuation.priceText(Valuation.basis(of: market), currency: "EUR"))
        XCTAssertFalse(Valuation.priceText(.unverified, currency: "EUR").contains(where: \.isNumber))
        XCTAssertFalse(Valuation.priceText(.open, currency: "EUR").contains(where: \.isNumber))

        // Summe: belegt plus Spanne der Schätzung; ohne Beleg und offen bleiben draußen, werden aber gezählt
        let summary = Valuation.summary(of: [market, unproven, cheap, open])
        XCTAssertEqual(summary.low, 101, accuracy: 0.001)
        XCTAssertEqual(summary.high, 103, accuracy: 0.001)
        XCTAssertEqual(summary.unverifiedCount, 1)
        XCTAssertEqual(summary.openCount, 1)
        XCTAssertEqual(summary.missingCount, 2)
        XCTAssertFalse(summary.isAllProven)
        XCTAssertTrue(Valuation.sumText(low: summary.low, high: summary.high).hasPrefix(T("approx")))
        XCTAssertFalse(Valuation.sumRangeText(low: summary.low, high: summary.high).hasPrefix(T("approx")))
        XCTAssertFalse(Valuation.topCards([open, market]).contains { $0.id == open.id })

        // Export: Spanne, Herkunft, Quelle, Beleg; ohne Beleg keine Zahl
        let lines = Valuation.csv([market, unproven, cheap, open]).components(separatedBy: "\n")
        XCTAssertEqual(lines.count, 5)
        XCTAssertTrue(lines[1].contains("100.00;100.00;EUR;\(T("basis.market"));Quelle A"))
        XCTAssertTrue(lines[1].contains("https://example.org/karte"))
        XCTAssertTrue(lines[2].contains(";;EUR;\(T("basis.unverified"))"))
        XCTAssertTrue(lines[2].contains("ebay"), "Ohne Beleg: Link zu verkauften Artikeln")
        XCTAssertTrue(lines[3].contains("1.00;3.00;EUR;\(T("basis.estimate"))"))
        XCTAssertTrue(lines[4].contains(";;EUR;\(T("basis.open"))"))

        // Inserat: Preis nur aus belegtem Preis
        XCTAssertEqual(Valuation.suggestedAskingPrice(market), 100)
        XCTAssertNil(Valuation.suggestedAskingPrice(unproven))
        XCTAssertNil(Valuation.suggestedAskingPrice(open))
        XCTAssertFalse(Valuation.singleListing(unproven).text.contains("€"))

        // Eigene Angabe macht die Karte belegt
        unproven.ownPrice = 85
        unproven.ownPriceAt = .now
        XCTAssertTrue(Valuation.basis(of: unproven).isProven)
        XCTAssertEqual(Valuation.summary(of: [unproven]).low, 85, accuracy: 0.001)

        // Offene Karte: erst nach Bestätigung ein Wert
        open.identityConfirmed = true
        XCTAssertTrue(Valuation.basis(of: open).isProven)
    }

    @MainActor
    func testChoosingAnotherPrintDropsOldEstimate() throws {
        let container = try ModelContainer(for: CollectedCard.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let card = CollectedCard(analysis: try demo(), photo: nil)
        card.identityConfirmed = false
        container.mainContext.insert(card)
        card.choose(CardCandidate(name: "Funkendrache", setName: "Erstauflage", number: "1/99", variant: ""))
        XCTAssertTrue(card.identityConfirmed)
        XCTAssertEqual(card.setName, "Erstauflage")
        XCTAssertEqual(card.analysis?.card.number, "1/99")
        XCTAssertEqual(card.analysis?.price.typical, 0)
        XCTAssertEqual(Valuation.basis(of: card), .unverified, "Ohne Schätzung und Marktpreis kein Preis")
    }

    @MainActor
    func testValueHistoryNeedsTwoMonthsOfSameSource() throws {
        let container = try ModelContainer(for: CollectedCard.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let card = CollectedCard(analysis: try demo(), photo: nil)
        card.quantity = 2
        container.mainContext.insert(card)
        let october = try XCTUnwrap(Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 10, day: 10)))
        let november = try XCTUnwrap(Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 11, day: 10)))
        card.apply(LiveQuote(trend: 40, currency: "EUR", source: "Quelle A", fetchedAt: october))
        XCTAssertEqual(Valuation.history([card]).count, 1, "Ein Monat: noch kein Verlauf")
        XCTAssertNil(Valuation.sameCardsChange([card]))

        card.apply(LiveQuote(trend: 50, currency: "EUR", source: "Quelle A", fetchedAt: november))
        card.apply(LiveQuote(trend: 55, currency: "EUR", source: "Quelle A", fetchedAt: november.addingTimeInterval(86_400)))
        let history = Valuation.history([card])
        XCTAssertEqual(history.map(\.month), ["2026-10", "2026-11"])
        XCTAssertEqual(history[0].value, 80, accuracy: 0.001)
        XCTAssertEqual(history[1].value, 110, accuracy: 0.001, "Im selben Monat zählt der neueste Preis")
        XCTAssertEqual(try XCTUnwrap(Valuation.sameCardsChange([card])).change, 30, accuracy: 0.001)

        // Preise einer anderen Quelle werden nicht gemischt
        card.apply(LiveQuote(trend: 70, currency: "EUR", source: "Quelle B", fetchedAt: november.addingTimeInterval(2 * 86_400)))
        XCTAssertEqual(Valuation.history([card]).count, 1)

        // Offene Karten bleiben draußen
        card.identityConfirmed = false
        XCTAssertTrue(Valuation.history([card]).isEmpty)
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
        let total = Valuation.pageTotal(main: (10, 12), others: others)
        XCTAssertEqual(total.low, 11.5, accuracy: 0.001, "Glurak (40 €, ohne Beleg) zählt nicht mit")
        XCTAssertEqual(total.high, 13.5, accuracy: 0.001)
        XCTAssertFalse(Valuation.pageIsComplete(main: .estimate(low: 10, high: 12), others: others))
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

