import XCTest
@testable import GainPlate

/// GP-0229 (Neubewertung 8.12. 14:00, Top 4): Pflichtfotos 7 (dunkel) und 8 (größte Schrift) haben dieselbe Prüfliste
/// wie die Grundfotos 1, 2, 4, 5, 6, deren dunkle bzw. große Fassungen sie zeigen; nur Nr. 3 bleibt ohne feste Liste.
final class Z2Gp0229ChecklistDarkXXLTests: XCTestCase {
    func testSevenAndEightCarryTheBaseTexts() {
        let base = [1, 2, 4, 5, 6].flatMap { Z2BelegChecklist.mussZeigen[$0] ?? [] }
        for n in [7, 8] {
            let list = Z2BelegChecklist.mussZeigen[n] ?? []
            XCTAssertEqual(Set(list), Set(base), "Nr. \(n)")
            XCTAssertEqual(Set(list).count, list.count, "Nr. \(n) ohne Doppelte")
        }
        XCTAssertTrue(Z2BelegChecklist.ohneListe.isEmpty)  // GP-0234: auch Nr. 3 hat eine Liste
    }

    func testDarkAndXXLShotsCoverTheseNumbers() {
        XCTAssertEqual(Z2BelegShots.alsoDarkAndXXL, [1, 2, 3, 4, 5, 6])
    }
}
