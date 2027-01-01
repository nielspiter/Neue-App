import XCTest
@testable import Zyklus

final class TableRegionTests: XCTestCase {
    private let table: String = "Datum;Name;Wert\n1.1.2027;\"Tee; \"\"grün\"\"\";1,50\n"

    func testDecimalCommaKeepsTheSemicolon() {
        XCTAssertEqual(TableRegion.adapted(table, locale: Locale(identifier: "de_DE")), table)
    }

    func testDecimalPointUsesTheCommaAndKeepsEveryCellWhole() {
        let expected: String = "Datum,Name,Wert\n1.1.2027,\"Tee; \"\"grün\"\"\",1.50\n"
        XCTAssertEqual(TableRegion.adapted(table, locale: Locale(identifier: "en_US")), expected)
    }

    /// Was mit Region USA gesichert wurde, lässt sich wieder einlesen.
    func testImportReadsTheCommaTableToo() {
        let comma: String = TableRegion.adapted(table, locale: Locale(identifier: "en_US"))
        // Dieselben Zellen; nur die Zahl trägt den Punkt der Region.
        XCTAssertEqual(CycleReport.parse(comma).map { $0.map { $0 == "1.50" ? "1,50" : $0 } }, CycleReport.parse(table))
        XCTAssertEqual(CycleReport.parse(table).last, ["1.1.2027", "Tee; \"grün\"", "1,50"])
    }

    /// Schweiz: Dezimalpunkt, aber Excel trennt dort mit Semikolon.
    func testSwitzerlandKeepsTheSemicolon() {
        XCTAssertEqual(TableRegion.adapted(table, locale: Locale(identifier: "de_CH")), table)
    }

    func testTextWithCommaStaysTextAndThousandsStayWhole() {
        let text: String = "Brot, Käse;1,500;-2,5;\"668,99\"\n"
        XCTAssertEqual(TableRegion.adapted(text, locale: Locale(identifier: "en_US")), "\"Brot, Käse\",\"1,500\",-2.5,\"668.99\"\n")
    }
}
