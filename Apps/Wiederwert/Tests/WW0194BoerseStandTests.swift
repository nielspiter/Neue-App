import XCTest
@testable import Wiederwert

/// WW-0194: Stand je Teil und Börse mit Herkunft, an einer Stelle; ältere Daten werden ohne Umbau richtig gelesen.
final class WW0194BoerseStandTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)

    private func item() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
    }

    func testTexteMitHerkunft() {
        let user = { (kind: BoerseStand.Kind) in BoerseStand(kind: kind, source: .user).text(boerse: "Vinted") }
        XCTAssertEqual(user(.none), T("stand.none"))
        XCTAssertEqual(user(.prepared), T("stand.prepared"))
        XCTAssertEqual(user(.handedOver), T("stand.handedOver", "Vinted"))
        XCTAssertEqual(user(.online), T("stand.online.user"))
        XCTAssertEqual(user(.sold), T("stand.sold.user"))
        XCTAssertEqual(BoerseStand(kind: .online, source: .boerse).text(boerse: "eBay"), T("stand.online.boerse", "eBay"))
        XCTAssertEqual(BoerseStand(kind: .sold, source: .boerse).text(boerse: "eBay"), T("stand.sold.boerse", "eBay"))
        for key in ["stand.online.user", "stand.sold.user"] {
            XCTAssertTrue(T(key).contains("von dir") || T(key).contains("by you"),
                          "ohne Schnittstelle immer als eigene Angabe gekennzeichnet: \(key)")
        }
    }

    func testAltdatenOhneHerkunftGeltenAlsEigeneAngabe() throws {
        // So speicherte WW-0085 (ohne Feld „origin“).
        let json = #"[{"boerse":"kleinanzeigen","status":"listed","updatedAt":0}]"#
        let decoded = try XCTUnwrap(BoerseListings.decode(Data(json.utf8)))
        XCTAssertNil(decoded.first?.origin)
        XCTAssertEqual(BoerseStand.of(decoded.first), BoerseStand(kind: .online, source: .user))
    }

    func testUebergabeStuftNieZurueck() throws {
        let item = try item()
        item.recordHandedOver(.vinted, now: now)
        XCTAssertEqual(item.stand(on: .vinted).kind, .handedOver)
        item.recordListed(.kleinanzeigen, listed: true, now: now)
        item.recordHandedOver(.kleinanzeigen, now: now)
        XCTAssertEqual(item.stand(on: .kleinanzeigen), BoerseStand(kind: .online, source: .user), "online bleibt online")
        XCTAssertEqual(item.stand(on: .ebay), .none)
    }

    func testEbayGemeldetHeisstLautEbay() throws {
        let item = try item()
        EbayPublisher.record(.published(listingID: "L-1", url: try XCTUnwrap(URL(string: "https://www.ebay.de/itm/1"))), on: item, now: now)
        XCTAssertEqual(item.stand(on: .ebay), BoerseStand(kind: .online, source: .boerse))
        // Selbst abgehakt bleibt eigene Angabe.
        item.recordListed(.vinted, listed: true, now: now)
        XCTAssertEqual(item.stand(on: .vinted).source, .user)
    }

    func testAltbestandAusFruherenFeldern() throws {
        let item = try item()
        item.listedBoersenRaw = BoerseListed.setting("", .willhaben, listed: true)
        XCTAssertEqual(item.stand(on: .willhaben), BoerseStand(kind: .online, source: .user))
    }
}
