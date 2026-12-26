import XCTest
import SwiftUI
import PhotoCore
@testable import GainPlate

/// GP-0381: Der Monat im Kalender und die Bezahlseite in größter Schrift.
@MainActor
final class Z2Gp0381TellerTests: XCTestCase {
    /// GP-0385: Im Monat ist jeder Tag ein Ring: voll im Bereich und darüber, sonst so weit, wie gegessen wurde.
    func testMonthRingShowsTheFillLevel() throws {
        func plate(_ kcal: Double) throws -> Z2PlateDay {
            try XCTUnwrap(Z2PlateDay.make(portions: [.init(id: UUID(), name: "A", kcal: kcal, protein: 0)],
                                          shownEaten: kcal, goal: 2_840, low: 2_740, high: 3_000))
        }
        let half = try plate(1_500)
        XCTAssertEqual(Z2DayRing.filled(Z2DayMark(has: true, level: .inside, plate: try plate(2_800)), isRunning: false), 1)
        XCTAssertEqual(Z2DayRing.filled(Z2DayMark(has: true, level: .over, plate: try plate(3_400)), isRunning: false), 1)
        XCTAssertEqual(Z2DayRing.filled(Z2DayMark(has: true, level: .below, plate: half), isRunning: false), half.eatenEnd, accuracy: 0.0001)
        XCTAssertLessThan(half.eatenEnd, 0.6)
        XCTAssertEqual(Z2DayRing.filled(Z2DayMark(has: true, level: nil, plate: nil), isRunning: false), 0)
    }

    func testPaywallShowsNoMonthlyPriceInLargestType() {
        XCTAssertNil(Recipe.paywall(largeType: true).monthlyPriceFormat)
        XCTAssertNotNil(Recipe.paywall().monthlyPriceFormat)
    }
}
