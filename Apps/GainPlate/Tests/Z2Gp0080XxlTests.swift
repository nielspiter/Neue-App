import XCTest
import SwiftUI
@testable import GainPlate

/// GP-0080 (D250): Größte Schrift in Stufe 2. Die Entscheidungen „untereinander“, „eine Zeile“ und „Symbol-Platz“
/// sind reine Funktionen; Stufe 1 und normale Schrift bleiben unverändert.
final class Z2Gp0080XxlTests: XCTestCase {
    private let normal: [DynamicTypeSize] = [.xSmall, .small, .medium, .large, .xLarge, .xxLarge, .xxxLarge]
    private let accessibility: [DynamicTypeSize] = [.accessibility1, .accessibility2, .accessibility3, .accessibility4, .accessibility5]

    func testStackedOnlyFromAccessibilitySizes() {
        for size in normal { XCTAssertFalse(Z2XxlLayout.stacked(for: size), "\(size)") }
        for size in accessibility { XCTAssertTrue(Z2XxlLayout.stacked(for: size), "\(size)") }
    }

    func testStageOneNeverStacks() {
        for size in normal + accessibility {
            XCTAssertFalse(Z2XxlLayout.stacked(for: size, stage2: false), "\(size)")
            XCTAssertTrue(Z2XxlLayout.keepsSingleLine(for: size, stage2: false), "\(size)")
            XCTAssertEqual(Z2XxlLayout.iconWidth(base: 28, for: size, stage2: false), 28)
        }
    }

    func testStageTwoNormalSizesUnchanged() {
        for size in normal {
            XCTAssertFalse(Z2XxlLayout.stacked(for: size, stage2: true), "\(size)")
            XCTAssertTrue(Z2XxlLayout.keepsSingleLine(for: size, stage2: true), "\(size)")
            XCTAssertEqual(Z2XxlLayout.iconWidth(base: 36, for: size, stage2: true), 36)
        }
    }

    func testStageTwoLargestSizesStackAndWrap() {
        for size in accessibility {
            XCTAssertTrue(Z2XxlLayout.stacked(for: size, stage2: true), "\(size)")
            XCTAssertFalse(Z2XxlLayout.keepsSingleLine(for: size, stage2: true), "\(size)")
            XCTAssertNil(Z2XxlLayout.iconWidth(base: 28, for: size, stage2: true), "\(size)")
        }
    }

    func testCappedRangeOnlyInStageTwo() {
        XCTAssertEqual(Z2XxlLayout.cappedRange(stage2: true).upperBound, .xxxLarge)
        XCTAssertEqual(Z2XxlLayout.cappedRange(stage2: false).upperBound, .accessibility5)
        XCTAssertEqual(Z2XxlLayout.cappedRange(stage2: false).lowerBound, .xSmall)
    }
}
