import XCTest
import SwiftUI
import PhotoCore
@testable import GainPlate

/// GP-0381: Die Erklärung der blauen Fläche und die Bezahlseite in größter Schrift.
@MainActor
final class Z2Gp0381TellerTests: XCTestCase {
    func testBlueLegendOnlyWithAPieceWithoutPhoto() throws {
        let id = UUID()
        let plate = try XCTUnwrap(Z2PlateDay.make(portions: [.init(id: id, name: "A", kcal: 600, protein: 0)],
                                                  shownEaten: 600, goal: 3_000))
        let plain = Z2DayMark(has: true, level: nil, plate: plate)
        let pictured = Z2DayMark(has: true, level: nil, plate: plate, photos: [id: UIImage()])
        XCTAssertTrue(Z2CalendarPanel.hasPlainPiece([pictured, plain]))
        XCTAssertFalse(Z2CalendarPanel.hasPlainPiece([pictured]))
        XCTAssertFalse(Z2CalendarPanel.hasPlainPiece([Z2DayMark(has: true, level: nil, plate: nil)]))
    }

    func testPaywallShowsNoMonthlyPriceInLargestType() {
        XCTAssertNil(Recipe.paywall(largeType: true).monthlyPriceFormat)
        XCTAssertNotNil(Recipe.paywall().monthlyPriceFormat)
    }
}
