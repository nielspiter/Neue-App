import XCTest
@testable import Wiederwert

/// WW-0178 (Bewertung 04:45, neuer Fehler): Ein Häkchen bei einer Börse macht das Teil nicht „schon da“ bei der Börse,
/// die zufällig als Plattform am Teil steht.
final class WW0178SchonDaTests: XCTestCase {
    private func item() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
    }

    func testHaekchenBeiKleinanzeigenIstNichtVinted() throws {
        let teil = try item()
        teil.marketplace = "vinted"          // Empfehlung der KI oder frühere Übergabe
        teil.listedBoersen = [.kleinanzeigen]
        teil.recordListed(.kleinanzeigen, listed: true, now: Date(timeIntervalSince1970: 1_000))
        teil.stage = .listed                 // erstes Häkchen setzt „online“
        XCTAssertTrue(teil.isAlreadyOn(.kleinanzeigen))
        XCTAssertFalse(teil.isAlreadyOn(.vinted), "Vinted ist nicht abgehakt")
        XCTAssertEqual(BoerseBoard.preselected(items: [teil], boersen: [.kleinanzeigen, .vinted]),
                       [BoardCell(itemID: teil.id, boerse: .vinted)])
    }

    func testAltbestandOhneVermerk() throws {
        let alt = try item()
        alt.marketplace = "vinted"
        alt.stage = .listed
        XCTAssertTrue(alt.isAlreadyOn(.vinted), "älteres Teil ohne Börsen-Vermerk: online bei seiner Plattform")
        XCTAssertFalse(alt.isAlreadyOn(.ebay))
    }

    func testIstOnlineJaHaeltAnzeigeFest() throws {
        let teil = try item()
        teil.marketplace = "kleinanzeigen"
        teil.listedBoersen = [.ebay]
        // So wie `markOnline(_:on:context:)` ohne Speichern: Plattform setzen und Anzeige dort festhalten.
        teil.marketplace = ListingPlatform.vinted.rawValue
        teil.recordListed(.vinted, listed: true, now: Date(timeIntervalSince1970: 2_000))
        XCTAssertTrue(teil.isAlreadyOn(.vinted))
        XCTAssertFalse(teil.isAlreadyOn(.kleinanzeigen))
    }
}
