import XCTest
@testable import GainPlate

/// GP-0296 (Soll-Video 9.12.2026, Paket 6): Profil umsortiert und leicht umbenannt, ohne dass eine Zeile verloren geht.
final class Z2Gp0296ProfileOrderTests: XCTestCase {

    func testPlanComesFirstAndNoRowIsLost() {
        let rows = NewProfileRows.rows(gate: .normal)
        let grouped = NewProfileRows.grouped(rows, protection: false, order: Z2ProfileOrder.groupOrder)
        XCTAssertEqual(grouped.first?.group, .goals)
        XCTAssertEqual(Set(grouped.flatMap(\.rows)), Set(rows))
        XCTAssertEqual(grouped.flatMap(\.rows).count, rows.count)
    }

    func testProtectionStillPutsHelpFirst() {
        let grouped = NewProfileRows.grouped(NewProfileRows.Row.allCases, protection: true, order: Z2ProfileOrder.groupOrder)
        XCTAssertEqual(grouped.first?.group, .help)
    }

    func testRenamedRowsHaveNewNamesOthersKeepTheirs() {
        for row in NewProfileRows.Row.allCases {
            let key = Z2ProfileOrder.titleKey(row, on: true)
            XCTAssertNotEqual(T(key), key, "\(row)")
            if Z2ProfileOrder.renamed.contains(row) {
                XCTAssertNotEqual(T(key), T(row.titleKey), "\(row) heißt anders")
            } else {
                XCTAssertEqual(key, row.titleKey)
            }
            XCTAssertEqual(Z2ProfileOrder.titleKey(row, on: false), row.titleKey)
        }
        // Wege der UI-Tests bleiben.
        XCTAssertFalse(Z2ProfileOrder.renamed.contains(.angaben))
        XCTAssertFalse(Z2ProfileOrder.renamed.contains(.data))
        for group in NewProfileRows.Group.allCases {
            XCTAssertNotEqual(T(Z2ProfileOrder.groupTitleKey(group)), Z2ProfileOrder.groupTitleKey(group))
        }
    }
}
