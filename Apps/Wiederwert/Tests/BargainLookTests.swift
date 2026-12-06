import XCTest
@testable import Wiederwert

/// WW-0034: „Angebot prüfen“ nutzt mit neuer Oberfläche die Werte aus `SurfaceStyle`, mit alter bleibt alles wie bisher.
final class BargainLookTests: XCTestCase {
    func testOldSurfaceKeepsPreviousValues() {
        let look = BargainLook.make(newSurface: false)
        XCTAssertEqual(look.spacing, 16)
        XCTAssertEqual(look.sideMargin, 16)
        XCTAssertNil(look.cardRadius)
        XCTAssertNil(look.buttonHeight)
        XCTAssertFalse(look.largeFigures)
    }

    func testNewSurfaceTakesValuesFromSurfaceStyle() {
        let style = SurfaceStyle.current
        let look = BargainLook.make(newSurface: true, style: style)
        XCTAssertEqual(look.spacing, style.spacing.m)
        XCTAssertEqual(look.sideMargin, style.spacing.m)
        XCTAssertEqual(look.cardRadius, style.cardRadius)
        XCTAssertEqual(look.buttonHeight, style.effectiveButtonHeight)
        XCTAssertGreaterThanOrEqual(look.buttonHeight ?? 0, SurfaceStyle.minButtonHeight)
        XCTAssertTrue(look.largeFigures)
    }

    func testLowButtonStyleStillGetsMinimumHeight() {
        var style = SurfaceStyle.stage1
        style.buttonHeight = 30
        XCTAssertEqual(BargainLook.make(newSurface: true, style: style).buttonHeight, SurfaceStyle.minButtonHeight)
    }

    /// Die Ansicht liest den Schalter nur über `NewSurface.isOn`, nie den Schlüssel roh.
    func testViewNeverReadsRawKey() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/BargainView.swift")
        let source = try String(contentsOf: url, encoding: .utf8)
        XCTAssertFalse(source.contains("forKey: \"newSurface\""))
        XCTAssertFalse(source.contains("defaultsKey"))
    }
}
