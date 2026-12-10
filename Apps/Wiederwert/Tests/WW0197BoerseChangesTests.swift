import XCTest
@testable import Wiederwert

/// WW-0197: geänderte Felder seit der letzten Übergabe je Börse.
final class WW0197BoerseChangesTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)

    private func step(_ field: BoerseField, _ value: String) -> BoerseStep {
        BoerseStep(field: field, value: value, source: .boerseWord, copies: true)
    }

    func testNurGeaenderteUndNeueFelder() {
        let before = [step(.title, "Aran-Pullover"), step(.price, "30 €"), step(.description, "Warm.")]
        let snapshot = BoerseChanges.snapshot(before)
        let after = [step(.title, "Aran-Pullover"), step(.price, "25 €"), step(.description, "Warm."), step(.size, "M")]
        XCTAssertEqual(BoerseChanges.changed(after, since: snapshot), [.price, .size])
        XCTAssertEqual(BoerseChanges.changed(before, since: snapshot), [], "nichts geändert")
        XCTAssertEqual(BoerseChanges.removed([step(.title, "Aran-Pullover")], since: snapshot), [.description, .price])
    }

    func testOhneGemerkteUebergabeNichtsBekannt() {
        XCTAssertEqual(BoerseChanges.changed([step(.title, "x")], since: nil), [])
        XCTAssertEqual(BoerseChanges.removed([], since: nil), [])
    }

    func testUebergabeMerktWerteJeBoerseAuchWennOnline() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        let first = [step(.title, "A"), step(.price, "30 €")]
        item.recordHandedOver(.kleinanzeigen, now: now, values: BoerseChanges.snapshot(first))
        item.recordListed(.kleinanzeigen, listed: true, now: now)
        let edited = [step(.title, "A"), step(.price, "25 €")]
        XCTAssertEqual(item.changedFields(edited, on: .kleinanzeigen), [.price])
        XCTAssertEqual(item.changedFields(edited, on: .vinted), [], "andere Börse: nichts bekannt")
        // Erneut übergeben (Änderung übernommen): Stand bleibt online, Werte sind neu gemerkt.
        item.recordHandedOver(.kleinanzeigen, now: now, values: BoerseChanges.snapshot(edited))
        XCTAssertEqual(item.stand(on: .kleinanzeigen).kind, .online)
        XCTAssertEqual(item.changedFields(edited, on: .kleinanzeigen), [])
    }
}
