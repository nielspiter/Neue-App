import XCTest
@testable import Stilfaden

final class TableRegionTests: XCTestCase {
    private let table: String = "Datum;Name;Wert\n1.1.2027;\"Tee; \"\"grün\"\"\";1,50\n"

    func testDecimalCommaKeepsTheSemicolon() {
        XCTAssertEqual(TableRegion.adapted(table, locale: Locale(identifier: "de_DE")), table)
    }

    func testDecimalPointUsesTheCommaAndKeepsEveryCellWhole() {
        let expected: String = "Datum,Name,Wert\n1.1.2027,\"Tee; \"\"grün\"\"\",1.50\n"
        XCTAssertEqual(TableRegion.adapted(table, locale: Locale(identifier: "en_US")), expected)
    }

    /// Schweiz: Dezimalpunkt, aber Excel trennt dort mit Semikolon.
    func testSwitzerlandKeepsTheSemicolon() {
        XCTAssertEqual(TableRegion.adapted(table, locale: Locale(identifier: "de_CH")), table)
    }

    func testTextWithCommaStaysTextAndThousandsStayWhole() {
        let text: String = "Brot, Käse;1,500;-2,5;\"668,99\"\n"
        XCTAssertEqual(TableRegion.adapted(text, locale: Locale(identifier: "en_US")), "\"Brot, Käse\",\"1,500\",-2.5,\"668.99\"\n")
    }

    /// Der Schrank als Tabelle: Trennzeichen und Kommazeichen passen beide zur Region des iPhones.
    @MainActor
    func testClosetTableFollowsTheRegion() {
        let garment = Garment(name: "Hemd, weiß", category: .top, colorName: "Weiß", colorHex: "#FFFFFF", formality: 3, warmth: .medium, price: 40)
        let american: String = ClosetTable(garments: [garment], locale: Locale(identifier: "en_US")).text
        XCTAssertTrue(american.contains("\n\"Hemd, weiß\","), american)
        XCTAssertTrue(american.contains(",40.00,"), american)
        XCTAssertFalse(american.contains(";"), american)
        let german: String = ClosetTable(garments: [garment], locale: Locale(identifier: "de_DE")).text
        XCTAssertTrue(german.contains("\nHemd, weiß;"), german)
        XCTAssertTrue(german.contains(";40,00;"), german)
    }
}
