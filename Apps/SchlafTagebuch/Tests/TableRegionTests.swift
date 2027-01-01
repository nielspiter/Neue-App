import XCTest
@testable import SchlafTagebuch

final class TableRegionTests: XCTestCase {
    private let table: String = "Datum;Name;Wert\n1.1.2027;\"Tee; \"\"grün\"\"\";1,50\n"

    func testDecimalCommaKeepsTheSemicolon() {
        XCTAssertEqual(TableRegion.adapted(table, locale: Locale(identifier: "de_DE")), table)
    }

    func testDecimalPointUsesTheCommaAndKeepsEveryCellWhole() {
        let expected: String = "Datum,Name,Wert\n1.1.2027,\"Tee; \"\"grün\"\"\",\"1,50\"\n"
        XCTAssertEqual(TableRegion.adapted(table, locale: Locale(identifier: "en_US")), expected)
    }
}
