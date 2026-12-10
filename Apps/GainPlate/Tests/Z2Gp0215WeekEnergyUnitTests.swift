import XCTest
@testable import GainPlate

/// GP-0215 (Prüfung Robustheit 8.12., Befund 2): Wochenkarte in Stufe 2 nennt Durchschnitt und gesprochene Tageszeile in
/// derselben Energie-Einheit wie Balken und Ziel-Linie (D281). In kcal und außerhalb von Stufe 2 bleibt alles wie bisher.
final class Z2Gp0215WeekEnergyUnitTests: XCTestCase {
    private let day = NewProgressSummary.DayBar(date: Date(timeIntervalSince1970: 1_800_000_000), eaten: 2000, target: 2500,
                                                hasEntries: true, isToday: false)

    /// GP-0348: Die Wahl kJ steht wirklich im Speicher (wie bei Nutzern). Vorher lief der Test mit gespeicherten kcal und
    /// übersah, dass `T()` die schon umgerechnete Zahl ein zweites Mal umrechnete.
    private func withStoredKilojoules(_ body: () throws -> Void) rethrows {
        let defaults = UserDefaults.standard
        let previous = defaults.object(forKey: Units.energyKey)
        defaults.set(Units.Energy.kJ.rawValue, forKey: Units.energyKey)
        defer {
            if let previous = previous { defaults.set(previous, forKey: Units.energyKey) } else { defaults.removeObject(forKey: Units.energyKey) }
        }
        try body()
    }

    func testDayLineInKilojoules() {
        withStoredKilojoules {
            let line = NewProgressSummary.a11yDayLine(day, weekday: "Montag", energy: .kJ)
            XCTAssertTrue(line.contains(Units.symbol(.kJ)), line)
            XCTAssertFalse(line.contains("kcal"), line)
            XCTAssertTrue(line.contains(Z2Units.energyNumber(2000, unit: .kJ)), line)
            XCTAssertTrue(line.contains(Z2Units.energyNumber(2500, unit: .kJ)), line)
            // Nicht doppelt: 2.500 kcal = 10.460 kJ, nie 43.765 kJ.
            XCTAssertFalse(line.contains(Units.number(2500 * Units.kJPerKcal * Units.kJPerKcal, decimals: 0, signed: false)), line)
        }
    }

    func testDayLineUnchangedInKcalOrWithoutUnit() {
        let plain = NewProgressSummary.a11yDayLine(day, weekday: "Montag")
        XCTAssertEqual(NewProgressSummary.a11yDayLine(day, weekday: "Montag", energy: .kcal), plain)
        XCTAssertTrue(plain.contains("kcal"))
        var empty = day
        empty.hasEntries = false
        XCTAssertEqual(NewProgressSummary.a11yDayLine(empty, weekday: "Montag", energy: .kJ),
                       NewProgressSummary.a11yDayLine(empty, weekday: "Montag"))
    }

    func testAverageFollowsTheUnitOnlyInStage2() {
        let kj = Z2Units.weekAverageText(2000, on: true, unit: .kJ)
        XCTAssertTrue(kj.contains(Units.symbol(.kJ)))
        XCTAssertFalse(kj.contains("kcal"))
        // GP-0348: auch mit kJ im Speicher genau einmal umgerechnet (2.000 kcal = 8.368 kJ).
        withStoredKilojoules {
            let stored = Z2Units.weekAverageText(2000, on: true)
            XCTAssertTrue(stored.contains(Z2Units.energyNumber(2000, unit: .kJ)), stored)
            XCTAssertFalse(stored.contains("kcal"), stored)
        }
        XCTAssertEqual(Z2Units.weekAverageText(2000, on: false, unit: .kJ), T("ns.week.average", 2000.0.whole))
        XCTAssertEqual(Z2Units.weekAverageText(2000, on: true, unit: .kcal), T("ns.week.average", 2000.0.whole))
    }

    func testViewUsesTheHelpers() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/NewProgressView.swift")
        let code = try String(contentsOf: url, encoding: .utf8)
        XCTAssertTrue(code.contains("Z2Units.weekAverageText(average, on: Z2Units.isOn())"))
        XCTAssertFalse(code.contains("T(\"ns.week.average\", average.whole)"))
        XCTAssertTrue(code.contains("energy: Z2Units.isOn() ? Units.energy : nil"))
    }
}
