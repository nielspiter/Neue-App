import XCTest
import SwiftData
import PhotoCore
@testable import Kartenwert

/// Karten: Preise nur mit Beleg, Summe, Verlauf, Grading, Inserate, Tabelle, Löschen.
@MainActor
final class KartenwertTests: XCTestCase {
    private var container: ModelContainer!

    override func setUp() async throws {
        try await super.setUp()
        container = try ModelContainer(for: CollectedCard.self, CollectedCoin.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func demo() throws -> CardAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoCard", withExtension: "json"))
        return try JSONDecoder().decode(CardAnalysis.self, from: Data(contentsOf: url))
    }

    /// Gespeicherte Karte; `market` und `own` sind Preise je Stück.
    private func make(_ name: String = "Funkendrache", game: String = "magic", market: Double? = nil, own: Double? = nil, at date: Date = .now,
                      change: (inout CardAnalysis) -> Void = { _ in }) throws -> CollectedCard {
        var analysis = try demo()
        analysis.card.name = name
        analysis.card.game = game
        change(&analysis)
        let card = CollectedCard(analysis: analysis, photo: nil)
        container.mainContext.insert(card)
        if let market { card.apply(LiveQuote(trend: market, currency: "EUR", source: "Quelle A", fetchedAt: date, link: URL(string: "https://example.org/karte"))) }
        if let own { card.setOwnPrice(own, now: date) }
        return card
    }

    // MARK: Antwort der KI

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.condition.parts.count, 4)
        XCTAssertTrue(analysis.card.isFoil)
        XCTAssertFalse(analysis.card.name.hasPrefix("Demo"))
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

    func testOlderAnswersWithoutListsStillDecode() throws {
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(try demo())) as? [String: Any])
        json.removeValue(forKey: "alternatives")
        json.removeValue(forKey: "other_cards")
        let decoded = try JSONDecoder().decode(CardAnalysis.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertNil(decoded.alternatives)
        XCTAssertTrue(Valuation.otherCards(decoded).isEmpty)
    }

    // MARK: Herkunft der Preise

    /// Die KI schätzt 47 bis 67 €: Dieser Betrag darf nirgends auftauchen, weder als Text noch in Summe, Tabelle oder Inserat.
    func testEstimateOfTheAIIsNeverAPrice() throws {
        let card = try make()
        XCTAssertEqual(card.analysis?.price.typical, 53)
        XCTAssertEqual(card.priceBasis, .unknown)
        XCTAssertFalse(Valuation.priceText(card.priceBasis, currency: "EUR").contains(where: \.isNumber))
        XCTAssertTrue(card.priceBasis.stamp.isEmpty)
        let summary = Valuation.summary(of: [card])
        XCTAssertEqual(summary.value, 0)
        XCTAssertEqual(summary.pricedCount, 0)
        XCTAssertNil(Valuation.suggestedAskingPrice(card))
        XCTAssertNil(Valuation.tier(of: card.priceBasis), "Unbekannt heißt nicht wertlos")
        XCTAssertTrue(Valuation.topCards([card]).isEmpty)
        let row = CollectionExport.csv(cards: [card]).components(separatedBy: "\r\n")[1]
        XCTAssertFalse(row.contains("53") || row.contains("47") || row.contains("67"))
        let text = Valuation.singleListing(card, askingPrice: nil).text
        XCTAssertFalse(text.contains("53") || text.contains("€"))
        // Nur ein Hinweis in Worten ist erlaubt.
        XCTAssertTrue(Valuation.deservesLook(card.analysis))
        XCTAssertFalse(UnknownPrice.text(try demo()).contains(where: \.isNumber))
    }

    func testRemarksWithAmountsAreHidden() {
        XCTAssertEqual(Valuation.remark(" Die Rückseite fehlt. "), "Die Rückseite fehlt.")
        XCTAssertEqual(Valuation.remark("Nummer 112/180 schlecht lesbar"), "Nummer 112/180 schlecht lesbar")
        XCTAssertEqual(Valuation.remark("Mit Note etwa 180 € wert"), "")
        XCTAssertEqual(Valuation.remark("about £50"), "")
    }

    func testMarketPriceKeepsSourceAndDate() throws {
        let asOf = try XCTUnwrap(LivePrices.isoDate("2026-12-20T03:00:00.000Z"))
        let quote = LiveQuote(trend: 12.5, currency: "EUR", source: "Quelle A", fetchedAt: .now, asOf: asOf)
        let basis = Valuation.basis(live: quote, currency: "EUR")
        XCTAssertEqual(basis.unit, 12.5, "Preis unverändert übernommen, ohne Abschlag für den Zustand")
        XCTAssertTrue(basis.stamp.contains("Quelle A"))
        XCTAssertTrue(basis.stamp.contains(dateText(asOf)))
        XCTAssertEqual(Valuation.basis(live: quote, currency: "CHF"), .unknown, "Fremde Währung wird nicht umgedeutet")
    }

    func testOwnPriceComesFirstAndZeroRemovesIt() throws {
        let card = try make(market: 40, own: 55)
        XCTAssertEqual(card.priceBasis.unit, 55)
        card.setOwnPrice(0)
        XCTAssertNil(card.ownPriceAt)
        XCTAssertEqual(card.priceBasis.unit, 40)
    }

    func testSameOwnPriceKeepsItsDate() throws {
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        let card = try make(own: 20, at: date)
        card.setOwnPrice(20)
        XCTAssertEqual(card.ownPriceAt, date)
        card.setGradedPrice(90, now: date)
        XCTAssertEqual(card.gradedPriceAt, date)
    }

    func testOpenCardHasNoPrice() throws {
        let card = try make(market: 500, own: 400)
        card.identityConfirmed = false
        XCTAssertEqual(card.priceBasis, .open)
        XCTAssertEqual(Valuation.summary(of: [card]).value, 0)
        XCTAssertNil(Valuation.suggestedAskingPrice(card))
        XCTAssertFalse(Valuation.canAskMarket(card))
        card.identityConfirmed = true
        XCTAssertEqual(card.priceBasis.unit, 400)
    }

    // MARK: Ausgabe ändern

    /// Eine andere Ausgabe: Marktpreis und Verlauf verfallen, eigene Preise bleiben, bis der Nutzer antwortet.
    func testChoosingAnotherPrintDropsTheMarketPriceAndAsksAboutOwnPrices() throws {
        let card = try make(market: 40, own: 55)
        card.setGradedPrice(120)
        card.choose(CardCandidate(name: "Funkendrache", setName: "Erstauflage", number: "1/99", variant: ""))
        XCTAssertTrue(card.identityConfirmed)
        XCTAssertEqual(card.setName, "Erstauflage")
        XCTAssertEqual(card.analysis?.card.number, "1/99")
        XCTAssertEqual(card.analysis?.card.setCode, "", "Kürzel des alten Sets darf den Preis nicht verfälschen")
        XCTAssertEqual(card.analysis?.price.typical, 0)
        XCTAssertNil(card.liveQuote)
        XCTAssertTrue(card.priceHistory.isEmpty)
        XCTAssertEqual(card.ownPrice, 55)
        XCTAssertEqual(card.gradedPrice, 120)
        XCTAssertTrue(card.own.isOpen(for: card.priceState) && card.graded.isOpen(for: card.priceState))
        card.own.remove()
        card.graded.remove()
        XCTAssertEqual(card.priceBasis, .unknown)
        XCTAssertEqual(card.gradedPrice, 0)
        XCTAssertTrue(Valuation.canAskMarket(card), "Für die neue Ausgabe darf sofort gefragt werden")
    }

    /// Nur der Zustand ändert sich: Der Marktpreis hängt nicht davon ab und bleibt. Eigene Preise bleiben, bis der Nutzer „Entfernen“ wählt.
    func testChangingTheConditionKeepsThePricesUntilTheUserDecides() throws {
        let day = Date(timeIntervalSinceNow: -3 * 86_400)
        let card = try make(market: 40, own: 55, at: day)
        card.setGradedPrice(120, now: day)
        let analysis = try XCTUnwrap(card.analysis), first = analysis.condition.safeGrade
        let quote = try XCTUnwrap(card.liveQuote)
        func set(_ grade: String) { card.update(to: analysis.with(facts: analysis.card, grade: grade)) }

        set(first)
        XCTAssertFalse(card.own.isOpen(for: card.priceState), "Ohne Änderung keine Frage")
        set("played")
        XCTAssertEqual(card.analysis?.condition.grade, "played")
        XCTAssertEqual(card.liveQuote, quote, "Preis, Quelle und Datum des Marktpreises bleiben")
        XCTAssertEqual(card.priceHistory.count, 1)
        XCTAssertEqual(card.priceBasis, .own(unit: 55, date: day), "Der eigene Preis verschwindet nicht still")
        XCTAssertEqual(card.gradedPrice, 120)
        XCTAssertTrue(card.own.isOpen(for: card.priceState) && card.graded.isOpen(for: card.priceState), "Für beide fragt die App nach")
        set(first)
        XCTAssertFalse(card.own.isOpen(for: card.priceState) || card.graded.isOpen(for: card.priceState), "Zurück beim alten Zustand ist nichts mehr offen")

        set("played")
        card.own.remove()
        card.graded.keep(for: card.priceState)
        XCTAssertEqual(card.priceBasis, .market(unit: 40, quote: quote), "Ohne eigenen Preis gilt wieder der Marktpreis")
        XCTAssertEqual(card.gradedPrice, 120)
        XCTAssertFalse(card.graded.isOpen(for: card.priceState))
        set(first)
        XCTAssertEqual(card.priceBasis, .own(unit: 55, date: day), "Zurücktippen stellt den alten Stand her")
        XCTAssertEqual(card.gradedPriceAt, day)
    }

    /// Ein neu eingetragener Preis gilt für den jetzigen Zustand; der entfernte kommt dann nicht wieder.
    func testNewOwnPriceAnswersTheQuestion() throws {
        let card = try make(own: 55)
        let analysis = try XCTUnwrap(card.analysis)
        card.update(to: analysis.with(facts: analysis.card, grade: "played"))
        card.setOwnPrice(20)
        XCTAssertFalse(card.own.isOpen(for: card.priceState))
        card.update(to: analysis)
        XCTAssertEqual(card.ownPrice, 20)
        XCTAssertTrue(card.own.isOpen(for: card.priceState), "Der neue Preis galt für den anderen Zustand")
    }

    /// „Nicht gefunden“ nur nach einer echten Suche; ohne Verbindung darf sofort wieder gefragt werden.
    func testWithoutConnectionNothingCountsAsSearched() throws {
        let card = try make()
        card.note(.offline)
        XCTAssertNil(card.marketTriedAt)
        XCTAssertTrue(Valuation.canAskMarket(card))
        card.note(.nothing)
        XCTAssertNotNil(card.marketTriedAt)
        XCTAssertFalse(Valuation.canAskMarket(card))

        var analysis = try demo()
        analysis.card.game = "magic"
        analysis.card.language = "English"
        let missing = T("price.unknown.database")
        XCTAssertTrue(UnknownPrice.text(analysis, search: .init(triedAt: .now, isOffline: false)).hasPrefix(missing))
        XCTAssertTrue(UnknownPrice.text(analysis, search: .init(triedAt: nil, isOffline: true)).hasPrefix(T("price.unknown.offline")))
        XCTAssertTrue(UnknownPrice.text(analysis, search: .init(triedAt: nil, isOffline: false)).hasPrefix(T("price.unknown.notAsked")))
        XCTAssertTrue(UnknownPrice.text(analysis, currency: "USD", search: .init(triedAt: nil, isOffline: false)).hasPrefix(T("price.unknown.currency")))
    }

    /// Jede Angabe zur Ausgabe zählt: Der Marktpreis verfällt sofort. Der eigene bleibt, die App fragt, und zurück beim alten Stand ist nichts offen.
    func testEveryEditionFactDropsTheMarketPriceAndAsksAboutOwnPrices() throws {
        let changes: [(inout CardFacts) -> Void] = [{ $0.game = "pokemon" }, { $0.setName = "Anderes Set" }, { $0.number = "7/99" },
                                                    { $0.variant = "Reverse Holo" }, { $0.language = "Italiano" }]
        for change in changes {
            let card = try make(market: 40, own: 55)
            card.setGradedPrice(120)
            let analysis = try XCTUnwrap(card.analysis)
            var facts = analysis.card
            change(&facts)
            card.update(to: analysis.with(facts: facts))
            XCTAssertNil(card.liveQuote)
            XCTAssertTrue(card.priceHistory.isEmpty)
            XCTAssertEqual(card.game, facts.game, "Das Spiel wird mit übernommen")
            XCTAssertEqual(card.ownPrice, 55, "Nichts verschwindet ohne Rückfrage")
            XCTAssertEqual(card.gradedPrice, 120)
            XCTAssertTrue(card.own.isOpen(for: card.priceState) && card.graded.isOpen(for: card.priceState))
            card.graded.keep(for: card.priceState)
            XCTAssertFalse(card.graded.isOpen(for: card.priceState))
            card.own.remove()
            XCTAssertEqual(card.priceBasis, .unknown)
            card.update(to: analysis)
            XCTAssertEqual(card.ownPrice, 55, "Zurück bei der alten Ausgabe gilt der alte Stand")
            XCTAssertFalse(card.own.isOpen(for: card.priceState))
        }
    }

    /// Ältere Fassungen merkten sich nur den Zustand. Diese Einträge gelten für die Ausgabe, die die Karte seither hat, nicht für jede.
    func testOldPriceMemoryStaysReadable() throws {
        let card = try make(own: 55)
        let analysis = try XCTUnwrap(card.analysis), first = analysis.condition.safeGrade
        card.ownPriceMemory = Data(#"{"grades":["\#(first)"],"removed":0}"#.utf8)
        XCTAssertFalse(card.own.isOpen(for: card.priceState))
        card.update(to: analysis.with(facts: analysis.card, grade: "played"))
        XCTAssertTrue(card.own.isOpen(for: card.priceState))
        card.update(to: analysis)
        XCTAssertFalse(card.own.isOpen(for: card.priceState))
        var facts = analysis.card
        facts.number = "7/99"
        card.update(to: analysis.with(facts: facts))
        XCTAssertTrue(card.own.isOpen(for: card.priceState), "Gleicher Zustand, andere Ausgabe")
    }

    /// Solange die Frage offen ist, sagt das Verkaufsblatt, dass der vorgeschlagene Preis von vor der Änderung stammt.
    func testListingSaysWhenTheOwnPriceIsOpen() throws {
        let card = try make(own: 55)
        let analysis = try XCTUnwrap(card.analysis)
        XCTAssertEqual(Valuation.askingPriceNote(card), T("listing.price.fromOwn"))
        card.update(to: analysis.with(facts: analysis.card, grade: "played"))
        XCTAssertEqual(Valuation.askingPriceNote(card), T("listing.price.fromOwn.open"))
        card.own.keep(for: card.priceState)
        XCTAssertEqual(Valuation.askingPriceNote(card), T("listing.price.fromOwn"))
    }

    /// „Mehrere Ausgaben“ steht nur da, wenn die Datenbank wirklich mehrere kennt.
    func testSharedPriceIsNamedOnlyWhenItIsShared() throws {
        let card = try make()
        var analysis = try demo()
        analysis.card.game = "yugioh"
        analysis.card.language = "English"
        func text() -> String {
            UnknownPrice.text(analysis, search: .init(triedAt: card.marketTriedAt, isOffline: false, isShared: card.marketIsShared == true))
        }
        card.note(.nothing)
        XCTAssertTrue(text().hasPrefix(T("price.unknown.database")))
        card.note(.shared)
        XCTAssertNotNil(card.marketTriedAt)
        XCTAssertTrue(text().hasPrefix(T("price.unknown.yugioh")))
        card.note(.offline)
        XCTAssertEqual(card.marketIsShared, true, "Ohne Verbindung bleibt die letzte Auskunft")
        card.note(.nothing)
        XCTAssertNil(card.marketIsShared)
    }

    /// Der Zustand ist eine Einschätzung nach dem Foto, bis der Nutzer ihn selbst ändert.
    func testConditionSaysWhoSetIt() throws {
        let analysis = try demo()
        XCTAssertEqual(ConditionRow.origin(analysis.condition), T("cond.byPhoto"))
        let same = analysis.with(facts: analysis.card, grade: analysis.condition.safeGrade)
        XCTAssertEqual(ConditionRow.origin(same.condition), T("cond.byPhoto"), "Ohne Änderung bleibt es eine Einschätzung")
        let changed = analysis.with(facts: analysis.card, grade: "played")
        XCTAssertEqual(ConditionRow.origin(changed.condition), T("cond.byYou"))
        let stored = try JSONDecoder().decode(CardAnalysis.self, from: JSONEncoder().encode(changed))
        XCTAssertEqual(stored.condition.isOwn, true)
    }

    func testCorrectedNameDropsTheOldEnglishName() throws {
        let analysis = try demo()
        var facts = analysis.card
        facts.name = "Glutdrache"
        XCTAssertEqual(analysis.with(facts: facts).card.lookupName, "Glutdrache")
    }

    // MARK: Abfrage-Regeln

    func testMarketIsAskedAtMostOnceADay() throws {
        let now = Date()
        let card = try make()
        XCTAssertTrue(Valuation.canAskMarket(card, now: now))
        card.marketTriedAt = now.addingTimeInterval(-3_600)
        XCTAssertFalse(Valuation.canAskMarket(card, now: now), "Auch eine erfolglose Abfrage zählt")
        card.marketTriedAt = now.addingTimeInterval(-90_000)
        XCTAssertTrue(Valuation.canAskMarket(card, now: now))
        XCTAssertTrue(Valuation.needsPriceCheck([card], now: now).isEmpty)
        card.marketTriedAt = now.addingTimeInterval(-20 * 86_400)
        XCTAssertEqual(Valuation.needsPriceCheck([card], now: now).count, 1)
        XCTAssertFalse(Valuation.canAskMarket(try make(game: "sports"), now: now), "Für Sportkarten gibt es keine Datenbank")
    }

    func testStaleness() {
        XCTAssertTrue(Valuation.isStale(nil))
        XCTAssertFalse(Valuation.isStale(Date(timeIntervalSinceNow: -86_400)))
        XCTAssertTrue(Valuation.isStale(Date(timeIntervalSinceNow: -20 * 86_400)))
    }

    // MARK: Sammlung

    func testSummaryCountsOnlyProvenPrices() throws {
        let first = try make(market: 96)
        first.quantity = 2
        first.purchasePrice = 50
        first.forTrade = true
        let unknown = try make("Unbekannte", game: "sports")
        let summary = Valuation.summary(of: [first, unknown])
        XCTAssertEqual(summary.value, 192, accuracy: 0.001)
        XCTAssertEqual(summary.pieceCount, 3)
        XCTAssertEqual(summary.uniqueCount, 2)
        XCTAssertEqual(summary.pricedCount, 2)
        XCTAssertEqual(summary.marketCount, 2)
        XCTAssertEqual(summary.shownGain, 92, accuracy: 0.001)
        XCTAssertTrue(summary.hasGain)
        XCTAssertEqual(summary.investedCount, 2)
        XCTAssertEqual(summary.offeredCount, 2)
        XCTAssertEqual(summary.offeredValue, 192, accuracy: 0.001)

        let shown = ValuePiece.all(cards: [unknown, first], coins: [], currency: "EUR")
        XCTAssertEqual(shown.map(\.id), [first.id], "Ein Stück ohne Preis hat keine Größe")
        XCTAssertEqual(shown.first?.value ?? 0, 192, accuracy: 0.001, "Alle Stücke der Karte zusammen")
        XCTAssertEqual(Valuation.topCards([unknown, first]).map(\.name), [first.name])
        XCTAssertEqual(Valuation.unprotectedValuable([unknown, first])?.name, first.name)
        first.storage = "toploader"
        XCTAssertNil(Valuation.unprotectedValuable([unknown, first]))
        XCTAssertEqual(Valuation.milestones([first, unknown]).map(\.reached), [true, false, true, true, false, false])
    }

    func testCurrenciesAreNeverMixed() throws {
        let euro = try make(own: 10), euro2 = try make(own: 5), francs = try make(own: 100)
        francs.currencyCode = "CHF"
        let summary = Valuation.summary(of: [euro, euro2, francs])
        XCTAssertEqual(summary.currency, "EUR")
        XCTAssertEqual(summary.value, 15, accuracy: 0.001)
        XCTAssertEqual(summary.foreignCount, 1)
        XCTAssertEqual(Valuation.summary(of: [francs]).currency, "CHF")
        XCTAssertEqual(Valuation.summary(of: []).currency, "EUR")
    }

    func testCoinsCountWithTheirOwnPrice() throws {
        let coin = CollectedCoin(analysis: try XCTUnwrap(ScreenshotSupport.demoCoin), photo: nil)
        container.mainContext.insert(coin)
        coin.quantity = 2
        let card = try make(market: 10)
        XCTAssertEqual(Valuation.summary(of: Valuation.pieces([card], [coin])).value, 10, accuracy: 0.001)
        coin.setOwnPrice(8)
        XCTAssertEqual(Valuation.summary(of: Valuation.pieces([card], [coin])).value, 26, accuracy: 0.001)
    }

    func testValueHistoryNeedsTwoMonthsOfSameSource() throws {
        let calendar = Calendar(identifier: .gregorian)
        let october = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 10, day: 10)))
        let november = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 11, day: 10)))
        let card = try make(market: 40, at: october)
        card.quantity = 2
        XCTAssertEqual(Valuation.history([card]).count, 1, "Ein Monat: noch kein Verlauf")
        XCTAssertEqual(Valuation.steadyCards([card]).count, 1)

        card.apply(LiveQuote(trend: 50, currency: "EUR", source: "Quelle A", fetchedAt: november))
        card.apply(LiveQuote(trend: 55, currency: "EUR", source: "Quelle A", fetchedAt: november.addingTimeInterval(86_400)))
        let history = Valuation.history([card])
        XCTAssertEqual(history.map(\.month), ["2026-10", "2026-11"])
        XCTAssertEqual(history[0].value, 80, accuracy: 0.001)
        XCTAssertEqual(history[1].value, 110, accuracy: 0.001, "Im selben Monat zählt der neueste Preis")
        let late = try make("Später dazu", market: 500, at: november)
        XCTAssertEqual(Valuation.steadyCards([card, late]).map(\.name), [card.name], "Eine neue Karte sieht nicht wie ein gestiegener Preis aus")

        card.apply(LiveQuote(trend: 70, currency: "EUR", source: "Quelle B", fetchedAt: november.addingTimeInterval(2 * 86_400)))
        XCTAssertEqual(Valuation.history([card]).count, 1, "Quellen werden nicht gemischt")
        card.identityConfirmed = false
        XCTAssertTrue(Valuation.history([card]).isEmpty)
    }

    /// Kartenseite: Preis und Kaufpreis stehen mit Cent da, also stimmt auch der Unterschied auf den Cent.
    func testGainOnTheCardPageMatchesTheAmountsAboveIt() {
        XCTAssertEqual(Valuation.gain(unit: 12.6, paid: 15.4), -2.8, accuracy: 0.0001)
        XCTAssertEqual(Valuation.gain(unit: 9.9, paid: 10.4), -0.5, accuracy: 0.0001)
        XCTAssertEqual(Valuation.gain(unit: 145.6, paid: 99), 47, accuracy: 0.0001, "Ab 100 € steht der Preis ohne Cent da")
        XCTAssertEqual(Valuation.gain(unit: 20, paid: 20), 0)
    }

    /// Anfang plus Zuwachs ergibt den heutigen Betrag, auch nach dem Runden.
    func testShownGainMatchesTheShownAmounts() {
        XCTAssertEqual(shownAmount(45.6), 46)
        XCTAssertEqual(shownAmount(7.456), 7.46, accuracy: 0.0001)
        var summary = Valuation.Summary()
        summary.invested = 98.6
        summary.investedNow = 146.4
        XCTAssertEqual(summary.shownGain, 47)
        summary.investedNow = 98.7
        XCTAssertFalse(summary.hasGain, "99 € bezahlt, heute 99 €: kein Zuwachs")
        summary.invested = 0
        summary.investedNow = 50
        XCTAssertFalse(summary.hasGain, "Ohne Kaufpreis keine Aussage")
    }

    // MARK: Beispieldaten

    /// Zweimal einsetzen darf nichts verdoppeln, und die Beträge auf den Bildschirmfotos passen zueinander.
    func testSampleCollectionReplacesTheOldOneAndAddsUp() throws {
        let context = container.mainContext
        let badges = BadgeStore(badges: AppRecipe.badges, storageKey: "SeedTests")
        defer { badges.reset() }
        _ = try make("Alte Karte", own: 500)
        ScreenshotSupport.seed(ScreenshotSupport.samples, context: context, badges: badges)
        ScreenshotSupport.seed(ScreenshotSupport.samples, context: context, badges: badges)
        let cards = try context.fetch(FetchDescriptor<CollectedCard>())
        let coins = try context.fetch(FetchDescriptor<CollectedCoin>())
        XCTAssertEqual(cards.count, 4)
        XCTAssertEqual(coins.count, 1)
        let summary = Valuation.summary(of: Valuation.pieces(cards, coins))
        XCTAssertEqual(summary.value, 229, accuracy: 0.01)
        XCTAssertEqual(summary.pieceCount, 8)
        XCTAssertEqual(summary.pricedCount, 8)
        XCTAssertEqual(summary.invested, 90, accuracy: 0.01)
        XCTAssertEqual(summary.investedNow, 138, accuracy: 0.01)
        XCTAssertEqual(summary.shownGain, 48)
        let pieces = ValuePiece.all(cards: cards, coins: coins, currency: "EUR")
        XCTAssertEqual(pieces.map { shownAmount($0.value) }, [96, 58, 42, 27, 6], "Reihenfolge nach Preis mal Anzahl")
        XCTAssertEqual(pieces.last?.isOwnPrice, true, "Die Münze trägt eine eigene Angabe, keinen Marktpreis")
        let steady = Valuation.steadyCards(cards)
        XCTAssertEqual(steady.reduce(0) { $0 + $1.pieces }, 6)
        let named = ValueHistoryChart.names(steady)
        XCTAssertTrue(named.contains("Milo Tarven") && named.contains("3\u{00A0}×\u{00A0}Pharos Ignis"), named)
        XCTAssertFalse(named.contains("Vulcanus"), "Die neue Karte zählt nicht zum Verlauf")
        let history = Valuation.history(steady)
        XCTAssertEqual(history.first?.value ?? 0, 148, accuracy: 0.01)
        XCTAssertEqual(history.last?.value ?? 0, 165, accuracy: 0.01)
        let moves = Valuation.moves(steady)
        XCTAssertEqual(moves.map(\.change), [10, 4, 3], "Zusammen genau die 17 €, die oben stehen")
        XCTAssertEqual(moves.first?.card.name, "Milo Tarven")
        XCTAssertEqual(Set(cards.map(\.setName)).count, 2, "Zwei Serien, zwei Gestaltungen")
        let sheet = try XCTUnwrap(BinderPages.sheets(cards.map { BinderEntry(id: $0.id, game: $0.game, set: $0.setName, number: $0.number) }).first { $0.set == "Solara" })
        XCTAssertEqual(sheet.owned, 3, "Die Ordnerseite zeigt keine Karte, die in der Summe fehlt")

        ScreenshotSupport.seed([], context: context, badges: badges)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<CollectedCard>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<CollectedCoin>()), 0)
        XCTAssertTrue(badges.unlocked.isEmpty)
    }

    func testEverySampleHasItsPicture() {
        for sample in ScreenshotSupport.samples + [ScreenshotSupport.openSample] { XCTAssertNotNil(ScreenshotSupport.photo("sample-\(sample.image)"), sample.name) }
        for name in ["demo-coin", "demo-scan", "sample-back", "welcome"] { XCTAssertNotNil(ScreenshotSupport.photo(name), name) }
        XCTAssertEqual(ScreenshotSupport.demoCorners.count, 4)
        XCTAssertEqual(ScreenshotSupport.samples.count + 1, AppRecipe.config.freeScans, "Die Bezahlseite sagt, alle Gratis-Bestimmungen sind verbraucht: Karten und Münze")
        XCTAssertEqual(ScreenshotSupport.demoAnalysis?.card.name, ScreenshotSupport.samples.first?.name, "Das Ergebnis zeigt die zuletzt bestimmte Karte")
    }

    // MARK: Grading und Einordnung

    func testGradingNeedsTwoKnownPrices() {
        XCTAssertNil(Valuation.gradingAdvice(raw: nil, graded: 185, cost: 35))
        XCTAssertNil(Valuation.gradingAdvice(raw: 92, graded: 0, cost: 35))
        let worth = Valuation.gradingAdvice(raw: 92, graded: 185, cost: 35)
        XCTAssertEqual(worth?.verdict, .worthIt)
        XCTAssertEqual(worth?.netGain ?? 0, 58, accuracy: 0.001)
        XCTAssertEqual(Valuation.gradingAdvice(raw: 92, graded: 140, cost: 35)?.verdict, .maybe)
        XCTAssertEqual(Valuation.gradingAdvice(raw: 92, graded: 100, cost: 35)?.verdict, .notWorth)
    }

    func testTierOnlyFromKnownPrices() {
        XCTAssertEqual(Valuation.tier(150), .valuable)
        XCTAssertEqual(Valuation.tier(5), .medium)
        XCTAssertEqual(Valuation.tier(0.2), .bulk)
        XCTAssertNil(Valuation.tier(of: .unknown))
        XCTAssertNil(Valuation.tier(of: .open))
    }

    func testMarketCaveatNamesLanguageAndCondition() throws {
        var analysis = try demo()
        analysis.card.language = "English"
        XCTAssertNil(Valuation.languageCaveat(analysis.card))
        XCTAssertTrue(analysis.condition.isLikeNew)
        analysis.card.language = "Deutsch"
        XCTAssertEqual(Valuation.languageCaveat(analysis.card), T("live.caveat.german"))
        analysis.card.language = "Français"
        XCTAssertEqual(Valuation.languageCaveat(analysis.card), T("live.caveat.language"))
        analysis.condition.grade = "played"
        XCTAssertFalse(analysis.condition.isLikeNew, "Dann steht in der Erklärung zum Preis, dass die Karte Spuren hat")
    }

    func testOtherCardsOnThePhotoNeedAName() throws {
        var analysis = try demo()
        analysis.otherCards = [OtherCard(name: "Wiesenmaus", setName: "Grundset", number: "4/102", typical: 40),
                               OtherCard(name: " ", setName: "X", number: "1", typical: 99)]
        XCTAssertEqual(Valuation.otherCards(analysis).map(\.label), ["Wiesenmaus, Grundset, 4/102"])
    }

    // MARK: Inserate und Tabelle

    func testBundleTakesMarkedCardsAndNeverUnknownOnes() throws {
        let cheap = try make("Billig", market: 0.1), unknown = try make("Rätsel"), marked = try make("Vorgemerkt", own: 60)
        XCTAssertEqual(Valuation.bundleCards([cheap, unknown, marked]).map(\.name), ["Billig"])
        marked.forTrade = true
        marked.quantity = 3
        XCTAssertEqual(Valuation.bundleCards([cheap, unknown, marked]).map(\.name), ["Vorgemerkt"])
        let text = Valuation.bundleListing([marked])
        XCTAssertTrue(text.contains("3"))
        XCTAssertFalse(text.contains("€"), "Kein Preisversprechen")
    }

    func testSingleListingSuggestsOnlyKnownPrices() throws {
        let card = try make(market: 12.3456)
        XCTAssertEqual(Valuation.suggestedAskingPrice(card), 12.35)
        XCTAssertTrue(Valuation.singleListing(card, askingPrice: 12).text.contains(valueText(12)))
    }

    func testTableHasOriginAndProofAndSurvivesExcel() throws {
        let market = try make("Test; Karte", market: 1.5)
        let formula = try make("=1+1", own: 7)
        let unknown = try make("Rätsel")
        let lines = CollectionExport.csv(cards: [market, formula, unknown], locale: Locale(identifier: "de_DE")).components(separatedBy: "\r\n")
        XCTAssertEqual(lines.count, 4)
        XCTAssertTrue(lines[1].hasPrefix("\"Test; Karte\";"))
        XCTAssertTrue(lines[1].contains(";1,50;"), lines[1])
        XCTAssertTrue(lines[1].contains("Quelle A") && lines[1].contains("https://example.org/karte"))
        XCTAssertTrue(lines[2].hasPrefix("'=1+1;"), "Formeln werden nicht ausgeführt")
        XCTAssertTrue(lines[3].contains(T("basis.unknown")) && lines[3].contains("ebay"))
        let columns = lines[0].components(separatedBy: ";").count
        XCTAssertEqual(lines[3].components(separatedBy: ";").count, columns)
    }

    func testExportFileStartsWithMarkAndCanBeRemoved() throws {
        let url = try XCTUnwrap(CollectionExport.file(cards: [try make(own: 7)], coins: []))
        XCTAssertEqual(Array(try Data(contentsOf: url).prefix(3)), [0xEF, 0xBB, 0xBF])
        CollectionExport.removeFiles()
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
    }

    // MARK: Löschen

    func testDeleteAllRemovesPiecesSettingsAndFiles() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "DeleteTests"))
        AppData.settingKeys.forEach { defaults.set("x", forKey: $0) }
        let context = container.mainContext
        _ = try make(own: 7)
        context.insert(CollectedCoin(analysis: try XCTUnwrap(ScreenshotSupport.demoCoin), photo: nil))
        try context.save()
        let url = CollectionExport.file(cards: [], coins: [])
        AppData.deleteAll(context: context, defaults: defaults)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<CollectedCard>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<CollectedCoin>()), 0)
        let left = defaults.persistentDomain(forName: "DeleteTests") ?? [:]
        XCTAssertTrue(AppData.settingKeys.allSatisfy { left[$0] == nil })
        if let url { XCTAssertFalse(FileManager.default.fileExists(atPath: url.path)) }
    }

    /// Zählt Anfragen, ohne dass eine das Gerät verlässt.
    private final class Counter: URLProtocol {
        static var count = 0
        override class func canInit(with request: URLRequest) -> Bool { true }
        override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
        override func startLoading() {
            Self.count += 1
            client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
        }
        override func stopLoading() {}
    }

    /// Eine Karte, die während „Preise auffrischen“ gelöscht wird, wird weder gelesen noch abgefragt.
    func testRefreshSkipsDeletedCards() async throws {
        URLProtocol.registerClass(Counter.self)
        defer { URLProtocol.unregisterClass(Counter.self) }
        Counter.count = 0
        let context = container.mainContext
        let card = try make()
        try context.save()
        XCTAssertTrue(Valuation.canAskMarket(card))
        context.delete(card)
        let result = await PriceRefresher.refreshAll([card], context: context)
        XCTAssertEqual(Counter.count, 0)
        XCTAssertEqual(result.updated, 0)
    }

    // MARK: Abfrage während einer Änderung

    /// Die Karte wird geändert, während die Datenbank noch antwortet: Die App fragt gleich nach den neuen Angaben.
    func testChangeDuringLookupAsksAgain() async throws {
        let context = container.mainContext
        let card = try make()
        try context.save()
        var asked: [String] = []
        let answer = await PriceRefresher.refreshUntilCurrent(card, context: context) { facts, _ in
            asked.append(facts.number)
            if asked.count == 1, var changed = card.analysis {
                changed.card.number = "77"
                card.update(to: changed)
                // Diese Antwort gehört zur alten Nummer und darf nicht an der Karte landen.
                return .found(LiveQuote(trend: 500, currency: "EUR", source: "Quelle A", fetchedAt: .now))
            }
            return .found(LiveQuote(trend: 9, currency: "EUR", source: "Quelle A", fetchedAt: .now))
        }
        XCTAssertEqual(asked.count, 2)
        XCTAssertEqual(asked.last, "77")
        XCTAssertEqual(card.marketPrice, 9)
        XCTAssertNotNil(card.marketTriedAt)
        guard case .found = answer else { return XCTFail("Preis erwartet") }
    }

    /// Ohne Änderung bleibt es bei einer Anfrage, auch ohne Verbindung.
    func testLookupAsksOnlyOnceWithoutChange() async throws {
        let card = try make()
        var count = 0
        let answer = await PriceRefresher.refreshUntilCurrent(card, context: container.mainContext) { _, _ in
            count += 1
            return .offline
        }
        XCTAssertEqual(count, 1)
        XCTAssertEqual(answer, .offline)
        XCTAssertNil(card.marketTriedAt)
    }

    // MARK: Entfernen und Rückgängig

    func testRemovedCardComesBackComplete() throws {
        let context = container.mainContext
        let card = try make(market: 12, own: 20)
        card.photo = Data([1, 2])
        card.largePhoto = Data([3])
        card.cornerPhotos = [Data([1]), Data([2]), Data([3]), Data([4])]
        card.centering = .start
        card.quantity = 3
        card.purchasePrice = 4
        card.isFavorite = true
        card.storage = "sleeve"
        card.forTrade = true
        card.setGradedPrice(90)
        card.checkedAt = .now
        card.marketLow = 10
        card.marketHigh = 14
        try context.save()
        let id = card.id, created = card.createdAt, basis = card.priceBasis, quote = card.liveQuote
        let analysis = card.analysis, history = card.priceHistory, checked = card.checkedAt, own = card.own, graded = card.graded

        let removed = RemovedPiece()
        removed.remove(card, from: context)
        XCTAssertEqual(removed.name, "Funkendrache")
        XCTAssertTrue(try context.fetch(FetchDescriptor<CollectedCard>()).isEmpty)

        removed.restore(in: context)
        let back = try XCTUnwrap(context.fetch(FetchDescriptor<CollectedCard>()).first)
        XCTAssertNil(removed.kept)
        XCTAssertEqual(back.id, id)
        XCTAssertEqual(back.createdAt, created)
        XCTAssertEqual(back.analysis, analysis)
        XCTAssertEqual(back.priceBasis, basis)
        XCTAssertEqual(back.liveQuote, quote)
        XCTAssertEqual(back.priceHistory, history)
        XCTAssertEqual(back.own, own)
        XCTAssertEqual(back.graded, graded)
        XCTAssertEqual(back.checkedAt, checked)
        XCTAssertEqual(back.photo, Data([1, 2]))
        XCTAssertEqual(back.largePhoto, Data([3]))
        XCTAssertEqual(back.cornerPhotos.count, 4)
        XCTAssertEqual(back.centering, .start)
        XCTAssertEqual(back.quantity, 3)
        XCTAssertEqual(back.purchasePrice, 4)
        XCTAssertTrue(back.isFavorite)
        XCTAssertTrue(back.forTrade)
        XCTAssertEqual(back.storage, "sleeve")
        // Noch einmal tippen legt nichts doppelt an.
        removed.restore(in: context)
        XCTAssertEqual(try context.fetch(FetchDescriptor<CollectedCard>()).count, 1)
    }

    // MARK: Sichern geht nicht (Speicher voll)

    private struct Full: Error {}

    func testFailedFilingLeavesNothingBehindAndWorksLater() throws {
        let context = container.mainContext
        let card = CollectedCard(analysis: try demo(), photo: nil)
        XCTAssertFalse(SaveTrouble.insert(card, into: context, save: { _ in throw Full() }))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<CollectedCard>()), 0, "liegt nicht scheinbar in der Sammlung")
        XCTAssertTrue(SaveTrouble.insert(CollectedCard(analysis: try demo(), photo: nil), into: context))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<CollectedCard>()), 1)
    }

    func testFailedChangeStaysAndCanBeSavedAgain() throws {
        let context = container.mainContext
        let card = try make()
        try context.save()
        card.quantity = 5
        XCTAssertFalse(SaveTrouble.save(context, save: { _ in throw Full() }))
        XCTAssertEqual(card.quantity, 5, "die Eingabe bleibt stehen")
        XCTAssertTrue(SaveTrouble.save(context))
        XCTAssertFalse(context.hasChanges)
    }

    func testFailedRemovalKeepsTheCardAndOffersNoUndo() throws {
        let context = container.mainContext
        let card = try make()
        try context.save()
        let removed = RemovedPiece()
        XCTAssertFalse(removed.remove(card, from: context, save: { _ in throw Full() }))
        XCTAssertNil(removed.kept)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<CollectedCard>()), 1)
    }

    func testFailedUndoKeepsTheCopy() throws {
        let context = container.mainContext
        let card = try make()
        try context.save()
        let id = card.id
        let removed = RemovedPiece()
        XCTAssertTrue(removed.remove(card, from: context))
        let turn = removed.turn
        XCTAssertFalse(removed.restore(in: context, save: { _ in throw Full() }))
        XCTAssertNotNil(removed.kept)
        XCTAssertGreaterThan(removed.turn, turn, "die Zeit für „Rückgängig“ beginnt von vorn")
        XCTAssertTrue(removed.restore(in: context))
        XCTAssertEqual(try context.fetch(FetchDescriptor<CollectedCard>()).map(\.id), [id])
    }

    func testFailedDeleteAllKeepsCollectionAndSettings() throws {
        let context = container.mainContext
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "kartenwert.tests.full"))
        defer { defaults.removePersistentDomain(forName: "kartenwert.tests.full") }
        // „AppleLanguages“ ist eine Liste und wird von der Startsprache des Testgeräts überdeckt: hier nur die eigenen Einstellungen.
        let ownKeys: [String] = AppData.settingKeys.filter { $0 != "AppleLanguages" }
        ownKeys.forEach { defaults.set("x", forKey: $0) }
        _ = try make()
        try context.save()
        XCTAssertFalse(AppData.deleteAll(context: context, defaults: defaults, save: { _ in throw Full() }))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<CollectedCard>()), 1)
        for key in ownKeys { XCTAssertEqual(defaults.string(forKey: key), "x", key) }
    }

    /// „Alle Daten löschen“ lässt auch das eben entfernte Stück nicht zurück.
    func testDeletingEverythingForgetsRemovedPiece() throws {
        let context = container.mainContext
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "kartenwert.tests.removed"))
        RemovedPiece.shared.remove(try make(), from: context)
        XCTAssertNotNil(RemovedPiece.shared.kept)
        AppData.deleteAll(context: context, defaults: defaults)
        XCTAssertNil(RemovedPiece.shared.kept)
    }

    /// Hineinfallen, liegen, setzen: zusammen unter einer Sekunde.
    func testFilingIsShort() {
        XCTAssertLessThan(FiledMoment.fall + FiledMoment.rest + FiledMoment.settle, 1)
    }

    /// Was kein Betrag ist, meldet das Feld, statt es still zu verwerfen.
    func testAmountFieldSaysWhatItCannotRead() {
        XCTAssertFalse(AmountField.isNoAmount(""))
        XCTAssertFalse(AmountField.isNoAmount("12,50"))
        XCTAssertTrue(AmountField.isNoAmount(","))
        XCTAssertTrue(AmountField.isNoAmount("abc"))
        XCTAssertTrue(T("amount.unreadable", AmountText.string(12.5)).contains("12"))
    }
}
