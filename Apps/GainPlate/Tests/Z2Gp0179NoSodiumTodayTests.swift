import XCTest
@testable import GainPlate

/// GP-0179 (GainPlate · Masterplan Nr. 1, E12): Kacheln auf „Heute“ ohne Natrium; Natrium bleibt in den Daten.
final class Z2Gp0179NoSodiumTodayTests: XCTestCase {
    private func meal(_ micros: [String: Double]) -> Meal {
        let m = Meal(date: Date(timeIntervalSince1970: 1_800_000_000), name: "Test", kcal: 400, protein: 20)
        m.micros = micros
        return m
    }

    func testTodayRingsWithoutSodium() {
        let micros = NewTodayMicros.make(meals: [meal(["fiber": 8, "sugars": 12, "sodium": 900])])
        for targets in [true, false] {
            let keys = Z2MicroRings.todayRings(from: micros, showsTargets: targets).map(\.key)
            XCTAssertEqual(keys, ["fiber", "sugars"])
            XCTAssertFalse(keys.contains("sodium"))
        }
        // Die Daten selbst behalten Natrium (Detail-Seiten zeigen es weiter).
        XCTAssertTrue(Z2MicroRings.rings(from: micros, showsTargets: true).map(\.key).contains("sodium"))
    }
}
