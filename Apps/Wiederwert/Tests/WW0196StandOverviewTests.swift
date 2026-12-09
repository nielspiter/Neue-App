import XCTest
@testable import Wiederwert

/// WW-0196: Übersicht oben – Anzahl und Wert je Stand aus eigenen Daten, mit Herkunft.
final class WW0196StandOverviewTests: XCTestCase {
    private func entry(_ kind: BoerseStand.Kind, _ source: BoerseListing.Origin = .user, sold: Bool = false,
                       own: Double? = nil, soldPrice: Double = 0) -> StandOverview.Entry {
        StandOverview.Entry(best: BoerseStand(kind: kind, source: source), isSold: sold, ownValue: own, soldPrice: soldPrice)
    }

    func testZaehltUndSummiertJeStand() {
        let overview = StandOverview.make([
            entry(.none, own: 20),
            entry(.prepared),
            entry(.handedOver, own: 15),
            entry(.online, own: 30),
            entry(.online, .boerse, own: 10),
            entry(.sold, sold: true, soldPrice: 25),
            entry(.sold, .boerse, sold: true, soldPrice: 40),
        ])
        XCTAssertEqual(overview.prepared, .init(count: 2, value: 20, fromBoerse: 0))
        XCTAssertEqual(overview.handedOver, .init(count: 1, value: 15, fromBoerse: 0))
        XCTAssertEqual(overview.online, .init(count: 2, value: 40, fromBoerse: 1))
        XCTAssertEqual(overview.sold, .init(count: 2, value: 65, fromBoerse: 1))
    }

    func testOhneEigenenPreisKeinWert() {
        let overview = StandOverview.make([entry(.online, own: nil)])
        XCTAssertEqual(overview.online.count, 1)
        XCTAssertEqual(overview.online.value, 0, "kein Marktwert, keine Orientierung")
    }

    func testVerkauftOhneBoersenVermerkZaehltAlsEigeneAngabe() {
        let overview = StandOverview.make([entry(.none, sold: true, soldPrice: 12)])
        XCTAssertEqual(overview.sold, .init(count: 1, value: 12, fromBoerse: 0))
    }

    func testWeitesterStandUeberAlleBoersen() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        item.stageRaw = SaleStage.priced.rawValue
        XCTAssertEqual(item.bestStand, .none)
        let now = Date(timeIntervalSince1970: 1_796_644_800)
        item.recordHandedOver(.vinted, now: now)
        XCTAssertEqual(item.bestStand.kind, .handedOver)
        item.recordListed(.ebay, listed: true, now: now)
        XCTAssertEqual(item.bestStand, BoerseStand(kind: .online, source: .user))
    }
}
