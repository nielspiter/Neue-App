import XCTest
@testable import Wiederwert

/// WW-0177 (Bewertung 03:47 Nr. 1): Die Tafel wählt nichts vor, was bei der Börse schon da ist – auch nicht, wenn das
/// nur über „Ist online? Ja“ bestätigt wurde.
final class WW0177TafelSchonDaTests: XCTestCase {
    private func item() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        item.stage = .priced
        item.marketplace = ""
        return item
    }

    func testOnlineBestaetigtZaehltAlsDa() throws {
        let online = try item()
        online.marketplace = "vinted"
        online.stage = .listed
        XCTAssertTrue(online.isAlreadyOn(.vinted), "über „Ist online? Ja“ bei Vinted")
        XCTAssertFalse(online.isAlreadyOn(.kleinanzeigen))
        let cells = BoerseBoard.preselected(items: [online], boersen: [.vinted, .kleinanzeigen])
        XCTAssertEqual(cells, [BoardCell(itemID: online.id, boerse: .kleinanzeigen)])
        XCTAssertEqual(BoerseBoard.prepicked([online], boersen: [.vinted]), [], "überall da: nicht vorgewählt")
        XCTAssertEqual(BoerseBoard.prepicked([online], boersen: [.vinted, .kleinanzeigen]), [online.id])
    }

    func testNurVorbereitetIstNochNichtDa() throws {
        let fresh = try item()
        fresh.marketplace = "vinted"   // Plattform gewählt, aber nicht als online bestätigt
        XCTAssertFalse(fresh.isAlreadyOn(.vinted))
        fresh.listedBoersen = [.ebay]
        XCTAssertTrue(fresh.isAlreadyOn(.ebay), "im Assistenten abgehakt")
    }
}
