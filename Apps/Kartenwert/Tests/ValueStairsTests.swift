import XCTest
import SwiftData
import PhotoCore
@testable import Kartenwert

/// Neue Gestaltung der Wertseite: die Treppe.
@MainActor
final class ValueStairsTests: XCTestCase {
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
        let plan = ValueStairs.plan(cards)
        XCTAssertEqual(plan.changes.reduce(0, +), plan.total, accuracy: 0.001, "Stufen ergeben die große Zahl", file: file, line: line)
        XCTAssertEqual(plan.now - plan.before, plan.total, accuracy: 0.001, "Preisverlauf nennt dieselben Beträge", file: file, line: line)
        let points = ValueStairs.points(cards)
        XCTAssertEqual(points.first?.value ?? 0, plan.before, accuracy: 0.001, file: file, line: line)
        XCTAssertEqual(points.last?.value ?? 0, plan.now, accuracy: 0.001, file: file, line: line)
    }

    func testStepsAddUpToTheBigNumber() {
        let three = [card("A", from: 86, to: 96), card("B", from: 19, to: 21, count: 2), card("C", from: 8, to: 9, count: 3)]
        assertAddsUp(three)
        XCTAssertEqual(ValueStairs.plan(three).total, 17, accuracy: 0.001)
        // Krumme Beträge, bei denen einzeln und zusammen gerundet verschiedene Zahlen ergäben.
        assertAddsUp([card("A", from: 10.4, to: 12.6), card("B", from: 20.4, to: 21.6), card("C", from: 1.15, to: 1.55), card("D", from: 33.33, to: 33.33)])
        assertAddsUp((1...9).map { card("K\($0)", from: 5.17 * Double($0), to: 6.03 * Double($0)) })
    }

    func testMoreThanThreeShareOneStep() {
        let cards = (1...7).map { card("K\($0)", from: 100, to: 100 + Double($0)) }
        let plan = ValueStairs.plan(cards)
        XCTAssertEqual(plan.steps.map(\.change), [7, 6, 5])
        XCTAssertEqual(plan.restCount, 4)
        XCTAssertEqual(plan.restChange, 10, accuracy: 0.001)
        assertAddsUp(cards)
        XCTAssertTrue(TN("stair.rest", plan.restCount).contains("4"))
    }

    /// Gefallene Preise stehen nach den gestiegenen, und die Karte steht dann tiefer als die davor.
    func testFallingPricesStepDown() {
        let cards = [card("A", from: 50, to: 38), card("B", from: 80, to: 90)]
        let plan = ValueStairs.plan(cards)
        XCTAssertEqual(plan.steps.map(\.change), [10, -12])
        XCTAssertEqual(plan.total, -2, accuracy: 0.001)
        XCTAssertEqual(ValueStairs.titleKey(plan.total), "stair.down")
        assertAddsUp(cards)
        let blocks = ValueStairs.blocks(plan.changes, rise: 100)
        XCTAssertLessThan(blocks[1].top, blocks[0].top)
        XCTAssertTrue(ValueStairs.signed(-12).hasPrefix("−"))
    }

    func testBlocksFollowTheAmountsAndStayInside() {
        let up = ValueStairs.blocks([10, 4, 3], rise: 170)
        XCTAssertEqual(up.map(\.height), [100, 40, 30])
        XCTAssertEqual(up.map(\.top), [100, 140, 170])
        for changes: [Double] in [[-5], [-5, -3, -1, 4], [10, -20, 2], [0.1, -100], [100, 0.1, 0.1, 0]] {
            for block in ValueStairs.blocks(changes, rise: 120) {
                XCTAssertGreaterThanOrEqual(block.top - block.height, -0.001, "\(changes)")
                XCTAssertLessThanOrEqual(block.top, 120.001, "\(changes)")
            }
        }
        XCTAssertEqual(ValueStairs.blocks([], rise: 100), [])
    }

    func testNothingMovedAndNoHistory() {
        let still = ValueStairs.plan([card("A", from: 20, to: 20)])
        XCTAssertTrue(still.changes.isEmpty)
        XCTAssertEqual(still.now, 20, accuracy: 0.001)
        XCTAssertTrue(ValueStairs.plan([]).changes.isEmpty)
        XCTAssertTrue(ValueStairs.points([]).isEmpty)
        XCTAssertEqual(ValueStairs.titleKey(0), "stair.moved", "Gestiegen und gefallen heben sich auf")
        XCTAssertEqual(ValueStairs.signed(0), ValueStairs.amount(0), "Null hat kein Vorzeichen")
    }

    /// Ein eigener Preis geht vor und bewegt sich nicht mit.
    func testOwnPriceIsNoStep() {
        let own = card("A", from: 20, to: 30)
        own.setOwnPrice(25)
        XCTAssertTrue(Valuation.shownSteady([own]).isEmpty)
        XCTAssertEqual(Valuation.shownSteady([card("B", from: 20, to: 30)]).count, 1)
    }

    /// Cent stehen da, sobald es welche gibt, auch bei großen Beträgen: Sonst stimmte die Rechnung sichtbar nicht.
    func testAmountsKeepTheirCents() {
        XCTAssertNotEqual(ValueStairs.amount(148.4), ValueStairs.amount(148))
        XCTAssertEqual(ValueStairs.amount(148), money(148).replacingOccurrences(of: " ", with: "\u{00A0}"))
        let text = ValueStairs.fromTo(Valuation.Move(card: card("A", from: 86, to: 96), now: 96, change: 10))
        XCTAssertTrue(text.contains("86") && text.contains("96"))
        XCTAssertEqual(text.filter { $0 == "€" }.count, 1, text)
    }
}
