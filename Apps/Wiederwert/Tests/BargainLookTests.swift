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

    /// Design 21.12.2026 (D5): Zeiger nur mit Vergleichspreis, in der Mitte bei gleichem Preis.
    func testScalePointsOnlyWithComparison() {
        XCTAssertNil(BargainScale.position(asking: 45, comparison: nil))
        XCTAssertNil(BargainScale.position(asking: nil, comparison: 40))
        XCTAssertEqual(BargainScale.position(asking: 40, comparison: 40) ?? -1, 0.5, accuracy: 0.001)
        XCTAssertEqual(BargainScale.position(asking: 10, comparison: 40), 0)
        XCTAssertEqual(BargainScale.position(asking: 100, comparison: 40), 1)
        XCTAssertLessThan(BargainScale.position(asking: 38, comparison: 45) ?? 1, 0.5)
    }

    /// D6: kurzer Name in der Menüleiste, damit alle Einträge einzeilig bleiben.
    func testTabNameIsOneShortWord() {
        XCTAssertFalse(T("tab.bargain").contains(" "))
        XCTAssertLessThanOrEqual(T("tab.bargain").count, 10)
    }
}
