import XCTest
import SwiftUI
@testable import GainPlate

/// GP-0004: Diagramm- und Ringgrößen wachsen mit der Systemschrift.
final class NewTypeScalingTests: XCTestCase {
    private let ordered: [DynamicTypeSize] = [
        .xSmall, .small, .medium, .large, .xLarge, .xxLarge, .xxxLarge,
        .accessibility1, .accessibility2, .accessibility3, .accessibility4, .accessibility5]

    func testStandardSizeKeepsBaseValues() {
        XCTAssertEqual(NewTypeScaling.chartHeight(base: 140, size: .large), 140)
        XCTAssertEqual(NewTypeScaling.chartHeight(base: 160, size: .large), 160)
        XCTAssertEqual(NewTypeScaling.ringSide(size: .large), 150)
    }

    func testHeightsNeverShrinkAndGrowAtLargestSize() {
        var last: CGFloat = 0
        for size in ordered {
            let h = NewTypeScaling.chartHeight(base: 160, size: size)
            XCTAssertGreaterThanOrEqual(h, last)
            last = h
        }
        XCTAssertGreaterThan(NewTypeScaling.chartHeight(base: 140, size: .accessibility5), 140 * 2)
        XCTAssertGreaterThan(NewTypeScaling.ringSide(size: .accessibility5), 150 * 2)
    }
}
