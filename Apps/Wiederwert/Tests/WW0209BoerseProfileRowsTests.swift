import XCTest
@testable import Wiederwert

/// WW-0209: Zustand je Börse im Profil – „Verbunden“ nur bei eBay mit Verbindung, sonst „Übergabe von Hand“ oder „Aus“.
final class WW0209BoerseProfileRowsTests: XCTestCase {
    private let until = Date(timeIntervalSince1970: 1_796_644_800)

    private func rows(_ ebay: EbayConnect.State, allOff: Bool = false, off: Set<Boerse.ID> = []) -> [BoerseProfileRow] {
        BoerseProfileRows.rows(chosen: [.vinted, .ebay, .kleinanzeigen], ebay: ebay, allOff: allOff,
                               isEnabled: { !off.contains($0) }, isCustom: { $0 == .vinted })
    }

    func testOhneEbaySchnittstelleAllesVonHand() {
        let list = rows(.notAvailable)
        XCTAssertEqual(list.map(\.boerse), [.kleinanzeigen, .vinted, .ebay], "feste Reihenfolge")
        XCTAssertTrue(list.allSatisfy { $0.connection == .manual })
        XCTAssertEqual(list.first?.stateText, T("profile.boerse.manual"))
        XCTAssertEqual(list.first { $0.boerse == .vinted }?.customDefaults, true)
    }

    func testEbayVerbundenZuerst() {
        let list = rows(.connected(until: until))
        XCTAssertEqual(list.first?.boerse, .ebay)
        XCTAssertEqual(list.first?.connection, .connected(until: until))
        XCTAssertEqual(rows(.disconnected).first?.connection, .connectable)
        XCTAssertTrue(rows(.connected(until: until)).dropFirst().allSatisfy { $0.connection == .manual }, "sonst nie „verbunden“")
    }

    func testAusgeschaltet() {
        XCTAssertTrue(rows(.connected(until: until), allOff: true).allSatisfy { $0.connection == .off })
        XCTAssertEqual(rows(.notAvailable, off: [.vinted]).first { $0.boerse == .vinted }?.connection, .off)
    }
}
