import XCTest
@testable import Wiederwert

/// WW-0208: Warteschlangen „Anzeigen prüfen“ und „Übergeben“.
final class WW0208AdQueuesTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)

    func testPruefenDannUebergeben() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let a = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        let b = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        let sold = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        sold.stage = .sold
        for item in [a, b, sold] {
            item.setDraft(BoerseDraft(), on: .vinted, now: now)
            item.setDraft(BoerseDraft(), on: .kleinanzeigen, now: now)
        }
        b.recordHandedOver(.ebay, now: now)  // übergeben ohne Anzeige je Börse: in keiner Warteschlange
        var checked: Set<BoardCell> = [BoardCell(itemID: a.id, boerse: .vinted)]
        let isChecked = { (item: ClosetItem, id: Boerse.ID) in checked.contains(BoardCell(itemID: item.id, boerse: id)) }

        let check = AdQueue.make(.check, items: [a, b, sold], isChecked: isChecked)
        XCTAssertEqual(check, [BoardCell(itemID: a.id, boerse: .kleinanzeigen),
                               BoardCell(itemID: b.id, boerse: .kleinanzeigen), BoardCell(itemID: b.id, boerse: .vinted)],
                       "Sachen in Reihenfolge, je Sache feste Börsen-Reihenfolge; Verkauftes nie")
        XCTAssertEqual(AdQueue.make(.handOver, items: [a, b, sold], isChecked: isChecked), [BoardCell(itemID: a.id, boerse: .vinted)])

        checked.formUnion(check)
        XCTAssertEqual(AdQueue.make(.check, items: [a, b], isChecked: isChecked), [])
        XCTAssertEqual(AdQueue.make(.handOver, items: [a, b], isChecked: isChecked).count, 4)
        // Übergeben verlässt die Warteschlange.
        a.recordHandedOver(.vinted, now: now)
        XCTAssertEqual(AdQueue.make(.handOver, items: [a, b], isChecked: isChecked).count, 3)
    }

    func testFortschritt() {
        XCTAssertEqual(AdQueue.progress(.check, position: 1, total: 6), T("queue.check.progress", 2, 6))
        XCTAssertEqual(AdQueue.progress(.handOver, position: 0, total: 3), T("board.progress", 1, 3))
        XCTAssertEqual(AdQueue.next(after: 0, total: 2), 1)
        XCTAssertNil(AdQueue.next(after: 1, total: 2))
    }
}
