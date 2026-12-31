import XCTest
import PhotoCore
@testable import Kartenwert

/// Neue Gestaltung: Karte ohne Marktpreis und Nachsehen ohne eindeutigen Preis.
@MainActor
final class BoldStatesTests: XCTestCase {
    private func facts(_ game: CardGame, name: String = "Testkarte") -> CardFacts {
        PriceLookupView.facts(game: game, name: name, setCode: "", number: "1/2", foil: false)
    }

    /// „Preis unbekannt“ steht erst da, wenn wirklich gefragt wurde oder es für die Karte keine Datenbank gibt.
    func testUnknownOnlyAfterAsking() {
        XCTAssertTrue(CardResultView.isWaiting(for: facts(.pokemon), currency: "EUR", triedAt: nil, isOffline: false))
        XCTAssertFalse(CardResultView.isWaiting(for: facts(.pokemon), currency: "EUR", triedAt: .now, isOffline: false))
        XCTAssertFalse(CardResultView.isWaiting(for: facts(.pokemon), currency: "EUR", triedAt: nil, isOffline: true))
        XCTAssertFalse(CardResultView.isWaiting(for: facts(.sports), currency: "EUR", triedAt: nil, isOffline: false))
        XCTAssertFalse(CardResultView.isWaiting(for: facts(.pokemon), currency: "USD", triedAt: nil, isOffline: false))
    }

    func testOwnPriceIsNeverLostSilently() {
        XCTAssertFalse(AmountField.isNoAmount(""), "Ohne Preis lässt sich die Karte ablegen")
        XCTAssertFalse(AmountField.isNoAmount("12"))
        XCTAssertTrue(AmountField.isNoAmount(","), "Unlesbares sperrt das Ablegen")
        let card = CollectedCard(analysis: .manual(facts: facts(.sports)), photo: nil)
        card.setOwnPrice(12)
        XCTAssertEqual(card.priceBasis.unit, 12)
    }

    /// Kommt nach dem Eintragen doch ein Marktpreis, geht der eigene vor.
    func testOwnPriceStaysAheadOfALateMarketPrice() {
        let quote = LiveQuote(trend: 20, currency: "EUR", source: "Test", fetchedAt: .now)
        XCTAssertEqual(Valuation.basis(live: quote, currency: "EUR", ownPrice: 12, ownPriceAt: .now).unit, 12)
        XCTAssertEqual(Valuation.basis(live: quote, currency: "EUR", ownPrice: 0, ownPriceAt: .now).unit, 20)
    }

    // MARK: Stimmt die Nummer?

    func testTheQuestionFitsTheSearch() {
        XCTAssertEqual(NumberCheck.titleKey(hadNumber: true), "lookup.check.title")
        XCTAssertEqual(NumberCheck.titleKey(hadNumber: false), "lookup.check.title.missing")
        XCTAssertEqual(NumberCheck.bodyKey(.pokemon), "lookup.check.body.below")
        XCTAssertEqual(NumberCheck.bodyKey(.yugioh), "lookup.check.body", "Dort steht der Code nicht unten auf der Karte")
    }

    func testEditionNamesOnlyWhatWasAsked() {
        XCTAssertNil(NumberCheck.edition(.yugioh, isGerman: true, isFoil: true))
        XCTAssertEqual(NumberCheck.edition(.pokemon, isGerman: true, isFoil: false), T("lookup.german") + ", " + T("lookup.check.plain"))
        let magic = NumberCheck.edition(.magic, isGerman: true, isFoil: true)
        XCTAssertEqual(magic?.lowercased(), T("lookup.check.shiny").lowercased(), "Nach der Sprache fragt die App nur bei Pokémon")
        XCTAssertEqual(magic?.first?.isUppercase, true)
    }
}
