import XCTest
@testable import Wiederwert

/// WW-0205: Zuordnung „Alle auf alle“ / einzeln, mit klarem „OK“.
final class WW0205AssignmentTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)

    private func items(_ count: Int) throws -> [ClosetItem] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return (0..<count).map { _ in ClosetItem(analysis: analysis, photo: nil, strategy: .fair) }
    }

    func testAlleAufAlle() throws {
        let things = try items(3)
        let plan = BoerseAssignment.make(items: things, boersen: [.vinted, .kleinanzeigen])
        XCTAssertEqual(plan.mode, .allOnAll)
        XCTAssertEqual(plan.adCount, 6)
        XCTAssertTrue(plan.canConfirm)
        XCTAssertEqual(plan.boersen(for: things[0].id), [.kleinanzeigen, .vinted], "feste Reihenfolge")
        XCTAssertEqual(plan.confirm(on: things, now: now), 6)
        XCTAssertEqual(things[1].stand(on: .vinted).kind, .prepared)
        XCTAssertEqual(FlowSteps.current(FlowSteps.counts(items: things, pendingPhotos: 0)), .check, "danach: Anzeigen prüfen")
    }

    func testEinzelnMitSperreBisJedeSacheEineBoerseHat() throws {
        let things = try items(2)
        var plan = BoerseAssignment.make(items: things, boersen: [.vinted, .ebay])
        plan.toggle(BoardCell(itemID: things[0].id, boerse: .ebay))  // wechselt zu „einzeln“, nimmt eBay bei Sache 1 heraus
        XCTAssertEqual(plan.mode, .individual)
        XCTAssertEqual(plan.boersen(for: things[0].id), [.vinted])
        XCTAssertEqual(plan.adCount, 3)
        plan.toggle(BoardCell(itemID: things[1].id, boerse: .vinted))
        plan.toggle(BoardCell(itemID: things[1].id, boerse: .ebay))
        XCTAssertEqual(plan.incompleteItems, [things[1].id])
        XCTAssertFalse(plan.canConfirm, "Sache 2 ohne Börse: kein OK")
        XCTAssertEqual(plan.confirm(on: things, now: now), 0)
        plan.toggle(BoardCell(itemID: things[1].id, boerse: .ebay))
        XCTAssertTrue(plan.canConfirm)
        XCTAssertEqual(plan.confirm(on: things, now: now), 2)
    }

    func testSchonEingestelltZaehltNie() throws {
        let things = try items(1)
        things[0].recordListed(.vinted, listed: true, now: now)
        let plan = BoerseAssignment.make(items: things, boersen: [.vinted, .ebay])
        XCTAssertEqual(plan.boersen(for: things[0].id), [.ebay])
        XCTAssertEqual(plan.confirm(on: things, now: now), 1)
        XCTAssertEqual(things[0].stand(on: .vinted).kind, .online, "vorhandener Stand bleibt")
        let only = BoerseAssignment.make(items: things, boersen: [.vinted])
        XCTAssertFalse(only.canConfirm, "nur bei Börsen, wo die Sache schon ist: nichts zuzuordnen")
    }
}
