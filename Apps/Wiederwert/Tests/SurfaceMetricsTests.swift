import XCTest
@testable import Wiederwert

/// Paket WW-0024: gemeinsame Abstands-/Radius-Werte und Mindesthöhe (44 pt) der Hauptknöpfe der neuen Oberfläche.
final class SurfaceMetricsTests: XCTestCase {
    func testMinimumButtonHeightIs44() {
        XCTAssertEqual(SurfaceStyle.minButtonHeight, 44)
    }

    func testEffectiveButtonHeightNeverBelow44() {
        XCTAssertGreaterThanOrEqual(SurfaceStyle.stage1.effectiveButtonHeight, 44)
        XCTAssertGreaterThanOrEqual(SurfaceStyle.current.effectiveButtonHeight, 44)
        var low = SurfaceStyle.stage1
        low.buttonHeight = 30
        XCTAssertEqual(low.effectiveButtonHeight, 44)
        low.buttonHeight = 0
        XCTAssertGreaterThanOrEqual(low.effectiveButtonHeight, 44)
    }

    func testTallerButtonKeepsItsHeight() {
        var tall = SurfaceStyle.stage1
        tall.buttonHeight = 60
        XCTAssertEqual(tall.effectiveButtonHeight, 60)
    }

    func testSpacingScaleAscendingWithCozyBetweenSAndM() {
        let spacing = SurfaceStyle.current.spacing
        XCTAssertEqual(spacing.scale, spacing.scale.sorted())
        XCTAssertEqual(spacing.cozy, spacing.s + spacing.xs)
        XCTAssertEqual(spacing.cozy, 12)
        XCTAssertGreaterThan(spacing.cozy, spacing.s)
        XCTAssertLessThan(spacing.cozy, spacing.m)
    }

    func testRadiiArePositiveAndCardNotSmallerThanThumbnail() {
        let style = SurfaceStyle.current
        XCTAssertGreaterThan(style.thumbnailRadius, 0)
        XCTAssertGreaterThanOrEqual(style.cardRadius, style.thumbnailRadius)
    }
}
