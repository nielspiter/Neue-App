import XCTest
import SwiftData
import PhotoCore
@testable import Kartenwert

/// Neue Gestaltung der Wertseite: Summe, Veränderung und die Karten dahinter.
@MainActor
final class ValueChangeTests: XCTestCase {
    /// Karten, deren Marktpreis von `from` auf `to` ging, mit drei Monaten Abstand.
    private func card(_ name: String, from: Double, to: Double, count: Int = 1) -> CollectedCard {
        let facts = PriceLookupView.facts(game: .pokemon, name: name, setCode: "", number: "1/2", foil: false)
        let card = CollectedCard(analysis: .manual(facts: facts), photo: nil)
        card.quantity = count
        card.currencyCode = "EUR"
        let before = AppLang.calendar().date(byAdding: .day, value: -92, to: .now) ?? .now
        card.apply(LiveQuote(trend: from, currency: "EUR", source: "Test", fetchedAt: before))
        card.apply(LiveQuote(trend: to, currency: "EUR", source: "Test", fetchedAt: .now))
        return card
    }

    private func assertAddsUp(_ cards: [CollectedCard], file: StaticString = #filePath, line: UInt = #line) {
        let plan = ValueChange.plan(cards)
        XCTAssertEqual((plan.shown + plan.rest).reduce(0) { $0 + $1.change }, plan.total, accuracy: 0.001, "Karten ergeben die Veränderung", file: file, line: line)
        XCTAssertEqual(plan.now - plan.before, plan.total, accuracy: 0.001, "Preisverlauf nennt dieselben Beträge", file: file, line: line)
        let points = ValueChange.points(cards)
        XCTAssertEqual(points.first?.value ?? 0, plan.before, accuracy: 0.001, file: file, line: line)
        XCTAssertEqual(points.last?.value ?? 0, plan.now, accuracy: 0.001, file: file, line: line)
    }

    func testCardsAddUpToTheChange() {
        let three = [card("A", from: 86, to: 96), card("B", from: 19, to: 21, count: 2), card("C", from: 8, to: 9, count: 3)]
        assertAddsUp(three)
        XCTAssertEqual(ValueChange.plan(three).total, 17, accuracy: 0.001)
        // Krumme Beträge, bei denen einzeln und zusammen gerundet verschiedene Zahlen ergäben.
        assertAddsUp([card("A", from: 10.4, to: 12.6), card("B", from: 20.4, to: 21.6), card("C", from: 1.15, to: 1.55), card("D", from: 33.33, to: 33.33)])
        assertAddsUp((1...9).map { card("K\($0)", from: 5.17 * Double($0), to: 6.03 * Double($0)) })
    }

    /// Ab der vierten Karte stehen Zeilen darunter; was auch dort keinen Platz hat, steht zusammen in der letzten.
    func testMoreThanThreeBecomeRows() {
        let cards = (1...7).map { card("K\($0)", from: 100, to: 100 + Double($0)) }
        let plan = ValueChange.plan(cards)
        XCTAssertEqual(plan.shown.map(\.change), [7, 6, 5])
        XCTAssertEqual(plan.rest.map(\.change), [4, 3, 2, 1])
        XCTAssertEqual(plan.left(after: 0), 10, accuracy: 0.001)
        XCTAssertEqual(plan.left(after: 2), 3, accuracy: 0.001)
        XCTAssertEqual(plan.left(after: 4), 0, accuracy: 0.001)
        assertAddsUp(cards)
        XCTAssertTrue(TN("change.rest", plan.rest.count).contains("4"))
    }

    /// Die größte Veränderung steht vorn, auch wenn es ein Verlust ist; er hat ein Minus.
    func testLargestChangeFirstAlsoWhenFalling() {
        let cards = [card("A", from: 80, to: 90), card("B", from: 50, to: 38)]
        let plan = ValueChange.plan(cards)
        XCTAssertEqual(plan.shown.map(\.change), [-12, 10])
        XCTAssertEqual(plan.total, -2, accuracy: 0.001)
        XCTAssertEqual(ValueChange.titleKey(plan.total), "change.down")
        assertAddsUp(cards)
        XCTAssertTrue(ValueChange.signed(-12).hasPrefix("−"))
        XCTAssertTrue(ValueChange.signed(10).hasPrefix("+"))
        XCTAssertFalse(ChangeTile(move: plan.shown[0]).isGain)
        XCTAssertTrue(ChangeTile(move: plan.shown[1]).isGain)
    }

    /// Drei Karten samt Stapel passen auf das schmalste iPhone, und kein Betrag bricht um.
    func testTilesFitTheNarrowestScreen() {
        for count in 2...3 {
            let column = ChangeTiles.column(count, width: KWStyle.narrowest, overhang: 10)
            XCTAssertLessThanOrEqual(column * CGFloat(count) + ChangeTiles.gap * CGFloat(count - 1) + 10, KWStyle.narrowest)
            XCTAssertGreaterThan(column, 90, "Karten bleiben groß")
        }
        XCTAssertEqual(ChangeTiles.fitted(["+10 €"], size: 28, weight: .semibold, width: 97), 28)
        XCTAssertLessThan(ChangeTiles.fitted(["+12.345,50 €"], size: 28, weight: .semibold, width: 97), 28)
        XCTAssertEqual(ChangeTiles.fitted([""], size: 28, weight: .semibold, width: 97), 28)
    }

    /// Jede Karte der Bildschirmfotos hat ihr eigenes Bild, nirgends steht ein Buchstabe im Kästchen.
    func testEverySampleHasItsPicture() {
        let images = (ScreenshotSupport.samples + ScreenshotSupport.movingSamples).map(\.image)
        for image in images { XCTAssertNotNil(ScreenshotSupport.photo("sample-\(image)"), "sample-\(image)") }
        XCTAssertEqual(Set(ScreenshotSupport.movingSamples.map(\.image)).count, ScreenshotSupport.movingSamples.count)
    }

    func testNothingMovedAndNoHistory() {
        let still = ValueChange.plan([card("A", from: 20, to: 20)])
        XCTAssertTrue(still.shown.isEmpty)
        XCTAssertEqual(still.now, 20, accuracy: 0.001)
        XCTAssertTrue(ValueChange.plan([]).shown.isEmpty)
        XCTAssertTrue(ValueChange.points([]).isEmpty)
        XCTAssertEqual(ValueChange.titleKey(0), "change.moved", "Gestiegen und gefallen heben sich auf")
        XCTAssertEqual(ValueChange.signed(0), ValueChange.amount(0), "Null hat kein Vorzeichen")
    }

    /// Ein eigener Preis geht vor und bewegt sich nicht mit.
    func testOwnPriceIsNoChange() {
        let own = card("A", from: 20, to: 30)
        own.setOwnPrice(25)
        XCTAssertTrue(Valuation.shownSteady([own]).isEmpty)
        XCTAssertEqual(Valuation.shownSteady([card("B", from: 20, to: 30)]).count, 1)
    }

    /// Cent stehen da, sobald es welche gibt, auch bei großen Beträgen: Sonst stimmte die Rechnung sichtbar nicht.
    func testAmountsKeepTheirCents() {
        XCTAssertNotEqual(ValueChange.amount(148.4), ValueChange.amount(148))
        XCTAssertEqual(ValueChange.amount(148), money(148).replacingOccurrences(of: " ", with: "\u{00A0}"))
        let text = ValueChange.fromTo(Valuation.Move(card: card("A", from: 86, to: 96), now: 96, change: 10))
        XCTAssertTrue(text.contains("86") && text.contains("96"))
        XCTAssertEqual(text.filter { $0 == "€" }.count, 1, text)
    }

    /// Endet die Linie unter der Summe, nennt der Satz beide Beträge und beide Stückzahlen; sonst steht nichts da.
    func testScopeExplainsWhyTheLineEndsLower() {
        let steady = [card("A", from: 86, to: 96), card("B", from: 19, to: 21, count: 2)]
        let own = card("C", from: 20, to: 30)
        own.setOwnPrice(64)
        let summary = Valuation.summary(of: Valuation.pieces(steady + [own], []))
        let now = ValueChange.plan(steady).now
        let text = ValueChange.scope(now: now, included: 3, summary: summary)
        for part in [ValueChange.amount(138), ValueChange.amount(shownAmount(summary.value)), "3", "4"] { XCTAssertTrue(text.contains(part), "\(part): \(text)") }
        XCTAssertEqual(ValueChange.scope(now: now, included: summary.pieceCount, summary: summary), "")
    }

    /// Ein Betrag für mehrere Stücke sagt „zusammen“, ein einzelnes Stück nicht.
    func testSeveralPiecesSayTogether() {
        let plan = ValueChange.plan([card("A", from: 86, to: 96), card("B", from: 19, to: 21, count: 2)])
        let single = ChangeTile(move: plan.shown[0]), several = ChangeTile(move: plan.shown[1])
        XCTAssertEqual(single.name, "A")
        XCTAssertEqual(several.name, T("change.together", ValueWall.title(several.piece)))
        XCTAssertNotEqual(several.name, ValueWall.title(several.piece))
        XCTAssertTrue(several.spoken.contains(several.name))
    }
}
