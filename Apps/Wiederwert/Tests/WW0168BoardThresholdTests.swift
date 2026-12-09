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

    // WW-0180: Die frühere Quelltext-Prüfung der Verdrahtung im Stapel ist ersetzt durch den Überblick, der tafelfähige
    // Teile zählt (`WW0174LueckenTests.testUeberblickZaehltTafelfaehige`), und den UI-Rundgang bis zur Tafel
    // (`HauptwegeUITests.testDreiTeileZweitesTeilUndTafel`, im Nachweis-Lauf).
}
