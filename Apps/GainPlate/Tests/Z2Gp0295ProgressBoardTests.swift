import XCTest
@testable import GainPlate

/// GP-0295 (Soll-Video 9.12.2026, Paket 5): Regeln der neuen Fortschritt-Karten (Gewichtsweg, BMI-Skala, Tageskalorien,
/// Energiebilanz), ohne Bildschirm.
final class Z2Gp0295ProgressBoardTests: XCTestCase {

    private let base = Date(timeIntervalSince1970: 1_765_000_000)

    private func day(_ offset: Int, eaten: Double, target: Double = 2_500, has: Bool = true) -> NewProgressSummary.DayBar {
        NewProgressSummary.DayBar(date: base.addingTimeInterval(Double(offset) * 86_400), eaten: eaten, target: target,
                                  hasEntries: has, isToday: offset == 6)
    }

    func testBmiPositionIsClampedOnTheScale() {
        XCTAssertEqual(Z2ProgressBoard.bmiPosition(15), 0)
        XCTAssertEqual(Z2ProgressBoard.bmiPosition(25), 0.5, accuracy: 0.0001)
        XCTAssertEqual(Z2ProgressBoard.bmiPosition(40), 1)
        XCTAssertEqual(Z2ProgressBoard.bmiPosition(10), 0)
        XCTAssertEqual(Z2ProgressBoard.bmiLimits, [18.5, 25, 30], "gleiche Grenzen wie NewProgressSummary.bmiBand")
    }

    func testJourneyNeedsStartCurrentGoalAndADistance() {
        let journey = Z2ProgressBoard.journey(startKg: 70, currentKg: 72.5, goalKg: 76, progress: 0.42)
        XCTAssertEqual(journey?.changeKg ?? 0, 2.5, accuracy: 0.001)
        XCTAssertEqual(journey?.leftKg ?? 0, 3.5, accuracy: 0.001)
        XCTAssertNil(Z2ProgressBoard.journey(startKg: 70, currentKg: 70, goalKg: 70.2, progress: 0.1), "Halten: keine Strecke")
        XCTAssertNil(Z2ProgressBoard.journey(startKg: nil, currentKg: 70, goalKg: 76, progress: 0.1))
        XCTAssertEqual(Z2ProgressBoard.journey(startKg: 70, currentKg: 80, goalKg: 76, progress: 1.4)?.progress, 1)
    }

    func testDayRowsUseTheTodayRule() {
        let rows = Z2ProgressBoard.dayRows([day(0, eaten: 2_000), day(1, eaten: 2_500), day(2, eaten: 3_200),
                                            day(3, eaten: 0, has: false)], isBudget: false)
        XCTAssertEqual(rows.map(\.state), [.under, .inTarget, .over, nil])
        XCTAssertEqual(Z2ProgressBoard.daysInTarget(rows), 1)
        XCTAssertEqual(rows[1].share, 1 / 1.5, accuracy: 0.0001, "Soll-Strich bei zwei Dritteln der Leiste")
    }

    func testAverageCountsOnlyDaysWithEntries() {
        let week = [day(0, eaten: 2_000), day(1, eaten: 3_000), day(2, eaten: 0, has: false)]
        XCTAssertEqual(Z2ProgressBoard.averageEaten(week) ?? 0, 2_500, accuracy: 0.001)
        XCTAssertNil(Z2ProgressBoard.averageEaten([day(0, eaten: 0, has: false)]))
    }

    func testBalanceSignAndText() {
        let surplus = Z2ProgressBoard.balance(averageIntake: 2_900, expenditure: 2_600)
        XCTAssertEqual(surplus?.delta ?? 0, 300, accuracy: 0.001)
        let deficit = Z2ProgressBoard.balance(averageIntake: 2_000, expenditure: 2_600)
        XCTAssertNotEqual(Z2ProgressBoard.balanceText(surplus!), Z2ProgressBoard.balanceText(deficit!))
        XCTAssertNil(Z2ProgressBoard.balance(averageIntake: nil, expenditure: 2_600))
        XCTAssertNil(Z2ProgressBoard.balance(averageIntake: 2_000, expenditure: nil))
    }
}
