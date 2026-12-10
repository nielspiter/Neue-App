import XCTest
@testable import GainPlate

/// GP-0325/GP-0326: Zeilen mit zwei Texten brechen bei größter Schrift um (Z2TwoPart); Sollbänder haben eine Kante in
/// voller Farbe (Fläche allein unter 3:1 gegen die Karte).
final class Z2Gp0325ReadabilityTests: XCTestCase {
    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    func testTwoPartRows() throws {
        for path in ["Sources/Views/Z2RangeViews.swift", "Sources/Views/Z2BalanceCard.swift", "Sources/Views/Z2ProgressCards.swift",
                     "Sources/Views/Z2RecalculateView.swift", "Sources/Views/Z2ProfilePlanCard.swift"] {
            XCTAssertTrue(try source(path).contains("Z2TwoPart("), path)
        }
    }

    func testBandsHaveEdge() throws {
        for path in ["Sources/Views/Z2RangeViews.swift", "Sources/Views/Z2ProgressRangeCards.swift", "Sources/Views/Z2GoalRangeView.swift"] {
            XCTAssertTrue(try source(path).contains(".overlay(Rectangle().strokeBorder(style.balanceGood.color, lineWidth: 1.5))"), path)
        }
    }
}
