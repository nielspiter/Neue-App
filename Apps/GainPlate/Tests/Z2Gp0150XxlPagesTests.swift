import XCTest
import SwiftUI
@testable import GainPlate

/// GP-0150 (D303): Größte Schrift auf den neuen Seiten. Die Entscheidung läuft über dieselben reinen Funktionen wie
/// bei GP-0080; Stufe 1 und normale Schrift bleiben unverändert, der Kalender wird nur in Stufe 2 gedeckelt.
final class Z2Gp0150XxlPagesTests: XCTestCase {
    private let all: [DynamicTypeSize] = [.xSmall, .small, .medium, .large, .xLarge, .xxLarge, .xxxLarge,
                                          .accessibility1, .accessibility2, .accessibility3, .accessibility4, .accessibility5]

    func testWrapLineOnlyFromAccessibilitySizesInStageTwo() {
        for size in all {
            XCTAssertTrue(Z2XxlLayout.keepsSingleLine(for: size, stage2: false), "Stufe 1 \(size)")
            XCTAssertEqual(Z2XxlLayout.keepsSingleLine(for: size, stage2: true), !size.isAccessibilitySize, "Stufe 2 \(size)")
        }
    }

    func testCalendarCapOnlyInStageTwo() {
        XCTAssertEqual(Z2XxlLayout.cappedRange(stage2: true).upperBound, .xxxLarge)
        XCTAssertEqual(Z2XxlLayout.cappedRange(stage2: false).upperBound, .accessibility5)
    }

    func testCalendarCapKeepsNormalSizes() {
        let range: ClosedRange<DynamicTypeSize> = Z2XxlLayout.cappedRange(stage2: true)
        for size in all where !size.isAccessibilitySize { XCTAssertTrue(range.contains(size), "\(size)") }
    }
}
