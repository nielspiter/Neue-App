import XCTest
@testable import Wiederwert

/// WW-0267 (Soll-Video A3): Übersicht mit Zahlen und Werten im neuen Ablauf, Werte nur aus eigenen Angaben.
final class WW0267OverviewValuesTests: XCTestCase {
    func testWerteImNeuenAblauf() {
        XCTAssertTrue(StartNumbers.valuesOn(showPrice: false, newFlow: true))
        XCTAssertTrue(StartNumbers.valuesOn(showPrice: true, newFlow: false))
        XCTAssertFalse(StartNumbers.valuesOn(showPrice: false, newFlow: false), "ab Werk unverändert")
    }

    /// Ein Teil nur mit Orientierung (kein bestätigter Preis) bringt keinen Wert in die Kachel.
    func testNurEigenePreise() {
        let overview = StandOverview.make([
            StandOverview.Entry(best: .none, isSold: false, ownValue: nil, soldPrice: 0),
            StandOverview.Entry(best: .none, isSold: false, ownValue: 30, soldPrice: 0),
        ])
        let tiles = StartNumbers.tiles(overview, currency: "EUR", showValues: true)
        let prepared = tiles.first { $0.id == "prepared" }
        XCTAssertEqual(prepared?.count, "2")
        XCTAssertNotNil(prepared?.value)
        XCTAssertNil(tiles.first { $0.id == "online" }?.value, "leere Kachel ohne Wert")
    }

    func testQuelltext() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let stack = try String(contentsOf: app.appendingPathComponent("Sources/Views/StackView.swift"), encoding: .utf8)
        XCTAssertTrue(stack.contains("showValues: StartNumbers.valuesOn(showPrice: showPrice),"))
    }
}
