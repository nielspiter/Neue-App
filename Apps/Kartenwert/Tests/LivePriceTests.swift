import XCTest
import PhotoCore
@testable import Kartenwert

/// Marktpreise: lieber keiner als der einer anderen Ausgabe.
@MainActor
final class LivePriceTests: XCTestCase {
    private func data(_ json: String) -> Data { Data(json.utf8) }

    func testCollectorNumberAndSetSize() {
        XCTAssertEqual(LivePrices.collectorNumber("125/197"), "125")
        XCTAssertEqual(LivePrices.collectorNumber("007"), "7")
        XCTAssertEqual(LivePrices.collectorNumber("LOB-EN005"), "LOB-EN005")
        XCTAssertEqual(LivePrices.collectorNumber(""), "")
        XCTAssertEqual(LivePrices.printedTotal("125/197"), 197)
        XCTAssertNil(LivePrices.printedTotal("125"))
    }

    func testFinishFromTheVariant() {
        XCTAssertEqual(CardFinish.of(""), .normal)
        XCTAssertEqual(CardFinish.of("Holo"), .foil)
        XCTAssertEqual(CardFinish.of("Reverse Holo"), .reverse)
    }

    func testMagicPriceNeedsNameAndFinish() {
        let both = data(#"{"name":"Fireball","finishes":["nonfoil","foil"],"prices":{"eur":"1.20","eur_foil":null},"scryfall_uri":"https://scryfall.com/card/lea/161/fireball"}"#)
        XCTAssertEqual(LivePrices.parseMagic(both, name: "fireball", finish: .normal)?.value, 1.2)
        XCTAssertEqual(LivePrices.parseMagic(both, name: "Fireball", finish: .normal)?.link?.host, "scryfall.com")
        XCTAssertNil(LivePrices.parseMagic(both, name: "Fireball", finish: .foil), "Der normale Preis gilt nicht für die Foil-Karte")
        XCTAssertNil(LivePrices.parseMagic(both, name: "Lightning Bolt", finish: .normal), "Set und Nummer gehören zu einer anderen Karte")
        let foilOnly = data(#"{"name":"A // B","finishes":["foil"],"prices":{"eur":null,"eur_foil":"4.50"}}"#)
        XCTAssertEqual(LivePrices.parseMagic(foilOnly, name: "A", finish: .normal)?.value, 4.5)
    }

    func testMagicQueryAsksForTheExactName() {
        XCTAssertEqual(LivePrices.magicQuery(name: "Lightning Bolt", set: "m10", number: ""), "!\"Lightning Bolt\" set:m10")
        XCTAssertEqual(LivePrices.magicQuery(name: "A \"B\"", set: "", number: "7"), "!\"A B\" cn:7")
    }

    func testPokemonCandidatesByNumber() {
        let list = data(#"[{"id":"sv03-125","localId":"125","name":"X"},{"id":"sv03-223","localId":"223","name":"X"}]"#)
        XCTAssertEqual(LivePrices.tcgdexCandidates(list, number: "223/197"), ["sv03-223"])
        XCTAssertTrue(LivePrices.tcgdexCandidates(list, number: "").isEmpty, "Zwei Drucke, keine Nummer: nicht raten")
        XCTAssertTrue(LivePrices.tcgdexCandidates(list, number: "1").isEmpty)
        let set: [String: Any] = ["set": ["cardCount": ["official": 197]]]
        XCTAssertTrue(LivePrices.tcgdexSetFits(set, total: 197))
        XCTAssertFalse(LivePrices.tcgdexSetFits(set, total: 102))
    }

    func testPokemonPriceOnlyWhenTheFinishIsClear() {
        func card(_ variants: String) -> Data {
            data(#"{"variants":{\#(variants)},"pricing":{"cardmarket":{"unit":"EUR","updated":"2026-12-20T03:00:00.000Z","trend":2.5,"trend-holo":9.9}}}"#)
        }
        let normal = card(#""normal":true,"reverse":true"#)
        XCTAssertEqual(LivePrices.parseTCGdex(normal, finish: .normal)?.value, 2.5)
        XCTAssertNotNil(LivePrices.parseTCGdex(normal, finish: .normal)?.asOf)
        XCTAssertEqual(LivePrices.parseTCGdex(normal, finish: .reverse)?.value, 9.9)
        XCTAssertNil(LivePrices.parseTCGdex(card(#""normal":true,"holo":true"#), finish: .foil), "Unklar, welcher Preis gilt")
        XCTAssertEqual(LivePrices.parseTCGdex(card(#""normal":false,"holo":true"#), finish: .foil)?.value, 2.5)
        XCTAssertNil(LivePrices.parseTCGdex(normal, finish: .normal, isFirstEdition: true))
    }

    func testYugiohPriceOnlyForCardsWithOnePrint() {
        let one = data(#"{"data":[{"card_sets":[{"set_code":"LOB-EN005"}],"card_prices":[{"cardmarket_price":"0.50"}],"ygoprodeck_url":"https://ygoprodeck.com/card/x"}]}"#)
        XCTAssertEqual(LivePrices.yugiohPrice(one, number: "LOB-DE005")?.value, 0.5)
        XCTAssertNil(LivePrices.yugiohPrice(one, number: "SDK-001"))
        let two = data(#"{"data":[{"card_sets":[{"set_code":"LOB-EN005"},{"set_code":"SDK-001"}],"card_prices":[{"cardmarket_price":"0.50"}]}]}"#)
        XCTAssertNil(LivePrices.yugiohPrice(two, number: "SDK-001"), "Ein Preis für mehrere Drucke sagt nichts über diesen")
        XCTAssertNil(LivePrices.yugiohPrice(data("{}"), number: ""))
        XCTAssertTrue(LivePrices.yugiohIsShared(two))
        XCTAssertFalse(LivePrices.yugiohIsShared(one))
        XCTAssertFalse(LivePrices.yugiohIsShared(data("{}")))
    }

    func testSupportedGamesLanguagesAndCurrency() {
        func facts(_ game: CardGame, _ language: String = "English") -> CardFacts {
            var facts = PriceLookupView.facts(game: game, name: "X", setCode: "", number: "1", foil: false)
            facts.language = language
            return facts
        }
        XCTAssertTrue(LivePrices.isSupported(facts(.magic), currency: "EUR"))
        XCTAssertFalse(LivePrices.isSupported(facts(.magic), currency: "USD"))
        XCTAssertFalse(LivePrices.isSupported(facts(.sports), currency: "EUR"))
        XCTAssertTrue(LivePrices.isSupported(facts(.pokemon, "Deutsch"), currency: "EUR"))
        XCTAssertFalse(LivePrices.isSupported(facts(.pokemon, "Japanisch"), currency: "EUR"), "Eigene Sets und Nummern")
    }

    func testOnlySafeLinksAreShown() {
        XCTAssertNil(LivePrices.safeLink("http://x.example/a"))
        XCTAssertNil(LivePrices.safeLink("javascript:alert(1)"))
        XCTAssertEqual(LivePrices.safeLink("https://scryfall.com/x")?.host, "scryfall.com")
        XCTAssertNotNil(LivePrices.tcgdexLink(id: "sv03-223"))
        XCTAssertNil(LivePrices.tcgdexLink(id: ""))
    }

    /// Kein Marktpreis ohne Beleg: Fehlt die Seite der Karte, ist der Datensatz der Beleg.
    func testEveryMarketPriceHasAProofLink() {
        let magic = data(#"{"name":"A","set":"lea","collector_number":"161","finishes":["nonfoil"],"prices":{"eur":"1.00"}}"#)
        XCTAssertEqual(LivePrices.parseMagic(magic, name: "A", finish: .normal)?.link?.absoluteString, "https://api.scryfall.com/cards/lea/161")
        let yugioh = data(#"{"data":[{"name":"Karte X","card_sets":[{"set_code":"ABC-EN001"}],"card_prices":[{"cardmarket_price":"2.00"}]}]}"#)
        XCTAssertEqual(LivePrices.yugiohPrice(yugioh, number: "")?.link?.host, "db.ygoprodeck.com")
    }

    /// Steht der Marktpreis neben dem eigenen Preis, führt auch er zum Beleg.
    func testSecondMarketPriceKeepsItsLink() {
        let link = URL(string: "https://example.org/karte")
        let quote = LiveQuote(trend: 5, currency: "EUR", source: "Quelle", fetchedAt: .now, link: link)
        XCTAssertEqual(PriceNotes.proofLink(basis: .own(unit: 7, date: .now), alsoMarket: quote), link)
        XCTAssertNil(PriceNotes.proofLink(basis: .market(unit: 5, quote: quote), alsoMarket: quote), "Dort steht der Beleg schon oben")
        XCTAssertNil(PriceNotes.proofLink(basis: .unknown, alsoMarket: quote))
        XCTAssertEqual(PriceBlock.meaningKey(isOtherLanguage: true), "price.market.short.language")
        XCTAssertEqual(PriceBlock.meaningKey(isOtherLanguage: false), "price.market.short")
    }

    func testManualLookupBuildsCleanFacts() {
        let magic = PriceLookupView.facts(game: .magic, name: " Lightning Bolt ", setCode: " M10", number: "146", foil: true)
        XCTAssertEqual(magic.lookupName, "Lightning Bolt")
        XCTAssertEqual(magic.setCode, "M10")
        XCTAssertTrue(magic.isFoil)
        let pokemon = PriceLookupView.facts(game: .pokemon, name: "X", setCode: "M10", number: "1/2", foil: false)
        XCTAssertEqual(pokemon.setCode, "", "Nicht sichtbares Feld wirkt nicht nach")
        XCTAssertFalse(LivePrices.isSupported(PriceLookupView.facts(game: .magic, name: " ", setCode: "", number: "", foil: false), currency: "EUR"))
    }

    /// Jede Antwort ohne Treffer nennt ihren eigenen Grund; ohne Verbindung heißt es nie „nicht gefunden“.
    func testLookupAlwaysSaysWhyThereIsNoPrice() {
        let answers: [LookupAnswer] = [.several([]), .tooMany, .nothing, .shared, .offline]
        let reasons: [String] = answers.compactMap { PriceLookupView.reason($0) }
        XCTAssertEqual(reasons.count, answers.count)
        XCTAssertEqual(Set(reasons).count, answers.count)
        XCTAssertEqual(PriceLookupView.reason(.offline), T("price.offline"))
        let facts = PriceLookupView.facts(game: .magic, name: "X", setCode: "", number: "1", foil: false)
        XCTAssertNil(PriceLookupView.reason(.found(LookupHit(id: "x", facts: facts, quote: nil))))
    }
}
