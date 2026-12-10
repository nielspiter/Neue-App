import XCTest
@testable import GainPlate

/// GP-0310 (D227): Schutzfall gegen die Neuerungen GP-0289 bis GP-0309. Keine Bedarfs-, Bereichs- oder Restzahlen im
/// Schutzfall und bei „wenige Zahlen“; Wochen-Mitteilung bleibt ruhig.
final class Z2Gp0310ProtectionTests: XCTestCase {
    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    func testProfileHidesPlanCardAndRangeScreen() throws {
        let profile = try source("Sources/Views/NewProfileView.swift")
        XCTAssertTrue(profile.contains("if row == .goals, Z2TargetRange.isOn(), !gate.numberFree {"))
        XCTAssertTrue(profile.contains("let cardShown: Bool = Z2TargetRange.isOn() && !gate.numberFree"))
        XCTAssertTrue(profile.contains("if Z2ProfilePlanCard.isOn(), !gate.numberFree {"))
    }

    func testTodayRangeOnlyWithNumbers() throws {
        let today = try source("Sources/Views/NewTodayView.swift")
        XCTAssertTrue(today.contains("if showsNumbers, Z2Balance.isOn() {"), "Bilanz und Sollbereich nur mit Zahlen")
        XCTAssertTrue(ProtectionGate.display(.todayDayCard, GateState(protection: true)) != .full)
    }

    func testMealsRoomNeedsNumbers() throws {
        let meals = try source("Sources/Views/Z2MealsTabView.swift")
        XCTAssertTrue(meals.contains("guard showsNumbers, let plan = planStore.plan else { return nil }"))
        XCTAssertFalse(EntryNumbers.inRows(GateState(protection: true)), "Schutzfall: keine Zahlen in Zeilen, kein Rest")
    }

    func testProgressRangeCardsNeedWeekNumbers() {
        XCTAssertFalse(ProtectionGate.showsNumbers(.foodHistory, GateState(protection: true)))
    }

    func testWeeklyReportCalmInProtection() {
        var s = WeeklyDigest.Summary(loggedDays: 5, averageKcal: 2_500, hasEstimates: false, daysInTarget: 1,
                                     daysWithTarget: 5, budget: false, trendChangeKg: nil)
        s.daysInRange = 3
        XCTAssertEqual(WeeklyDigest.body(s, state: GateState(protection: true)), T("p5.report.neutral"))
    }

    func testStreakNeverInProtection() {
        XCTAssertFalse(ProtectionGate.shows(.streaks, GateState(protection: true)))
    }
}
