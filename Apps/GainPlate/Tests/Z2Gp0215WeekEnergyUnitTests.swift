import XCTest
@testable import GainPlate

/// GP-0215 (Prüfung Robustheit 8.12., Befund 2): Wochenkarte in Stufe 2 nennt Durchschnitt und gesprochene Tageszeile in
/// derselben Energie-Einheit wie Balken und Ziel-Linie (D281). In kcal und außerhalb von Stufe 2 bleibt alles wie bisher.
final class Z2Gp0215WeekEnergyUnitTests: XCTestCase {
    private let day = NewProgressSummary.DayBar(date: Date(timeIntervalSince1970: 1_800_000_000), eaten: 2000, target: 2500,
                                                hasEntries: true, isToday: false)

    func testDayLineInKilojoules() {
        let line = NewProgressSummary.a11yDayLine(day, weekday: "Montag", energy: .kJ)
        XCTAssertTrue(line.contains(Units.symbol(.kJ)), line)
        XCTAssertFalse(line.contains("kcal"), line)
        XCTAssertTrue(line.contains(Z2Units.energyNumber(2000, unit: .kJ)), line)
        XCTAssertTrue(line.contains(Z2Units.energyNumber(2500, unit: .kJ)), line)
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
