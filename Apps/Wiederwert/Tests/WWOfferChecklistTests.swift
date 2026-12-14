import XCTest
@testable import Wiederwert

/// Design-Abstimmung 14.12.2026, Platz 1 „Inserate: Prüfliste – erst was fehlt, dann was fertig ist“.
final class WWOfferChecklistTests: XCTestCase {
    private let a = UUID()
    private let b = UUID()

    func testErstWasFehltDannFertigReihenfolgeBleibt() {
        let cells = Video12Offer.matrix(items: [a, b], boersen: [.kleinanzeigen, .ebay])
        XCTAssertEqual(cells.count, 4)
        let missing: Set<BoardCell> = [cells[1], cells[2]]
        let list = Video12Offer.checklist(cells, needsWork: { missing.contains($0) })
        XCTAssertEqual(list.open, [cells[1], cells[2]])
        XCTAssertEqual(list.ready, [cells[0], cells[3]])
    }

    func testAllesFertigOderAllesOffen() {
        let cells = Video12Offer.matrix(items: [a], boersen: [.kleinanzeigen, .ebay])
        XCTAssertTrue(Video12Offer.checklist(cells, needsWork: { _ in false }).open.isEmpty)
        XCTAssertTrue(Video12Offer.checklist(cells, needsWork: { _ in true }).ready.isEmpty)
        XCTAssertTrue(Video12Offer.checklist([], needsWork: { _ in true }).open.isEmpty)
    }

    func testUmfangTeileMalBoersen() {
        let cells = Video12Offer.matrix(items: [a, b], boersen: [.kleinanzeigen, .ebay])
        let scope = Video12Offer.scope(cells)
        XCTAssertEqual(scope.items, 2)
        XCTAssertEqual(scope.boersen, 2)
        XCTAssertEqual(Video12Offer.scope([]).items, 0)
    }

    func testNeueTexteInDerSchluesselliste() {
        for key in ["ww277.offer.check.count", "ww277.offer.check.scope", "ww277.offer.check.open",
                    "ww277.offer.check.ready", "ww277.offer.check.a11y"] {
            XCTAssertTrue(Video12Offer.keys.contains(key), key)
        }
    }

    func testVeroeffentlichenNachBoerseGruppiert() {
        let cells = Video12Offer.matrix(items: [a, b], boersen: [.kleinanzeigen, .ebay])
        let order = Video12Offer.publishOrder(cells)
        XCTAssertEqual(order.map(\.boerse), [.kleinanzeigen, .kleinanzeigen, .ebay, .ebay])
        XCTAssertEqual(order.map(\.itemID), [a, b, a, b])
        XCTAssertEqual(Set(order), Set(cells))
    }

    func testStufeDerGefuehrtenReihe() {
        let order = Video12Offer.publishOrder(Video12Offer.matrix(items: [a, b], boersen: [.kleinanzeigen, .ebay]))
        let first = Video12Offer.publishStage(order, position: 1)
        XCTAssertEqual(first.boersen, [.kleinanzeigen, .ebay])
        XCTAssertEqual(first.index, 0)
        XCTAssertEqual(first.cells.count, 2)
        let second = Video12Offer.publishStage(order, position: 2)
        XCTAssertEqual(second.index, 1)
        XCTAssertTrue(second.cells.allSatisfy { $0.boerse == .ebay })
        let done = Video12Offer.publishStage(order, position: 4)
        XCTAssertEqual(done.index, 2)
        XCTAssertTrue(done.cells.isEmpty)
    }
}
