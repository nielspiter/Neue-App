import XCTest
@testable import Wiederwert

/// WW-0202: Ältere Anzeigen ohne übergebene Werte heißen „unbekannt“.
final class WW0202HandoverKnowledgeTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)
    private func step(_ field: BoerseField, _ value: String) -> BoerseStep {
        BoerseStep(field: field, value: value, source: .boerseWord, copies: true)
    }

    func testFaelle() {
        let steps = [step(.title, "A"), step(.price, "12 €")]
        XCTAssertEqual(HandoverKnowledge.of(nil, steps: steps), .notHandedOver)
        XCTAssertEqual(HandoverKnowledge.of(BoerseListing(boerse: .vinted, status: .prepared), steps: steps), .notHandedOver)
        // Älter: online, aber ohne gemerkte Werte.
        XCTAssertEqual(HandoverKnowledge.of(BoerseListing(boerse: .vinted, status: .listed), steps: steps), .unknown)
        var handed = BoerseListing(boerse: .vinted, status: .handedOver)
        handed.handedOverValues = BoerseChanges.snapshot(steps)
        XCTAssertEqual(HandoverKnowledge.of(handed, steps: steps), .unchanged)
        let edited = [step(.title, "A"), step(.price, "10 €")]
        XCTAssertEqual(HandoverKnowledge.of(handed, steps: edited), .changed(changed: [.price], removed: []))
        XCTAssertEqual(HandoverKnowledge.of(handed, steps: [step(.title, "A")]), .changed(changed: [], removed: [.price]))
        // Verkauft oder entfernt: nichts mehr zu aktualisieren.
        XCTAssertEqual(HandoverKnowledge.of(BoerseListing(boerse: .vinted, status: .sold), steps: steps), .notHandedOver)
    }

    func testAltbestandAusFruherenFeldernIstUnbekannt() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        item.listedBoersenRaw = BoerseListed.setting("", .kleinanzeigen, listed: true)
        XCTAssertEqual(item.handoverKnowledge([step(.title, "A")], on: .kleinanzeigen), .unknown)
    }
}
