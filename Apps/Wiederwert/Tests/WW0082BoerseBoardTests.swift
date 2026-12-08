import XCTest
@testable import Wiederwert

/// WW-0082: Häkchen-Tafel Teile × Börsen. Reine Regeln mit festen Zeitpunkten (nie `Date()`).
final class WW0082BoerseBoardTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)

    private func item(_ offset: TimeInterval, stage: SaleStage = .priced, listed: [Boerse.ID] = []) throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        item.createdAt = now.addingTimeInterval(offset)
        item.stage = stage
        item.listedBoersen = listed
        return item
    }

    func testNurUnverkaufteAeltesteZuerst() throws {
        let newer = try item(100)
        let older = try item(0)
        let sold = try item(-10, stage: .sold)
        XCTAssertEqual(BoerseBoard.eligible([newer, sold, older]).map(\.id), [older.id, newer.id])
    }

    func testVorauswahlOhneSchonEingestellte() throws {
        let a = try item(0, listed: [.ebay])
        let b = try item(1)
        let cells = BoerseBoard.preselected(items: [a, b], boersen: [.kleinanzeigen, .ebay])
        XCTAssertEqual(cells.count, 3)
        XCTAssertFalse(cells.contains(BoardCell(itemID: a.id, boerse: .ebay)), "schon eingestellt: kein Häkchen")
    }

    func testZeileUndKaestchenUmschalten() throws {
        let a = try item(0, listed: [.ebay])
        let boersen: [Boerse.ID] = [.kleinanzeigen, .vinted, .ebay]
        var cells = BoerseBoard.preselected(items: [a], boersen: boersen)
        XCTAssertEqual(cells.count, 2)
        cells = BoerseBoard.toggledRow(cells, item: a, boersen: boersen)
        XCTAssertTrue(cells.isEmpty, "alle an → alle aus")
        cells = BoerseBoard.toggledRow(cells, item: a, boersen: boersen)
        XCTAssertEqual(cells.count, 2, "wieder an, eBay bleibt draußen")
        cells = BoerseBoard.toggled(cells, BoardCell(itemID: a.id, boerse: .vinted))
        XCTAssertEqual(cells, [BoardCell(itemID: a.id, boerse: .kleinanzeigen)])
    }

    func testReihenfolgeTeilFuerTeilOhneDoppelte() throws {
        let a = try item(0)
        let b = try item(1, listed: [.kleinanzeigen])
        let boersen: [Boerse.ID] = [.kleinanzeigen, .ebay]
        var cells = BoerseBoard.preselected(items: [a, b], boersen: boersen)
        cells.insert(BoardCell(itemID: b.id, boerse: .kleinanzeigen))  // auch wenn angehakt: schon eingestellt
        let queue = BoerseBoard.queue(cells, items: [a, b], boersen: boersen)
        XCTAssertEqual(queue, [BoardCell(itemID: a.id, boerse: .kleinanzeigen), BoardCell(itemID: a.id, boerse: .ebay),
                               BoardCell(itemID: b.id, boerse: .ebay)])
        XCTAssertEqual(BoerseBoard.counts(cells, boersen: boersen)[.ebay], 2)
    }

    func testTexteZweisprachig() throws {
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)
            let bundle = try XCTUnwrap(Bundle(path: path), lang)
            for key in ["board.menu", "board.title", "board.create", "board.progress", "board.next", "board.pick.next"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}
