import XCTest
@testable import Wiederwert

/// WW-0168 (Masterplan Nr. 1, Kaskade): Häkchen-Tafel ab 2 Teilen und 2 Börsen, auch vor der Börsen-Einrichtung.
final class WW0168BoardThresholdTests: XCTestCase {
    func testSchwellen() {
        XCTAssertFalse(BoerseBoard.menuShown(eligibleCount: 1, boersenCount: 3, surfaceOn: true), "ein Teil: keine Tafel")
        XCTAssertFalse(BoerseBoard.menuShown(eligibleCount: 5, boersenCount: 1, surfaceOn: true), "eine Börse: keine Tafel")
        XCTAssertTrue(BoerseBoard.menuShown(eligibleCount: 2, boersenCount: 2, surfaceOn: true))
        XCTAssertFalse(BoerseBoard.menuShown(eligibleCount: 2, boersenCount: 2, surfaceOn: false), "alte Oberfläche")
    }

    func testVorDerEinrichtungMitVorauswahl() {
        XCTAssertGreaterThanOrEqual(Boerse.preselected(for: .de).count, 2, "Vorauswahl reicht für die Tafel")
    }

    func testStapelNutztDieRegel() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/StackView.swift")
        let source = try String(contentsOf: url, encoding: .utf8)
        XCTAssertTrue(source.contains("BoerseBoard.menuShown(eligibleCount:"))
        XCTAssertFalse(source.contains("BoerseSetup.isDone(), !BoerseSetup.load().chosen.isEmpty"))
    }
}
