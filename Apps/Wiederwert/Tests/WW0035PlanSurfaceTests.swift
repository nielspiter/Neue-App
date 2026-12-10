import XCTest
import SwiftUI
@testable import Wiederwert

/// Paket WW-0035: Einnahmen und Fahrplan in beiden Zuständen des Schalters. Aus = bisherige Werte, ein = Werte der nahen Fassung.
final class WW0035PlanSurfaceTests: XCTestCase {
    private let style = SurfaceStyle.current

    func testOffKeepsLegacyValues() {
        XCTAssertEqual(PlanSurface.sectionSpacing(on: false), 16)
        XCTAssertEqual(PlanSurface.bottomPadding(on: false), 24)
        XCTAssertEqual(PlanSurface.cardPadding(on: false, legacy: 12), 12)
        XCTAssertEqual(PlanSurface.cardPadding(on: false, legacy: 16), 16)
        XCTAssertEqual(PlanSurface.rowRadius(on: false), 12)
    }

    func testOnUsesSurfaceStyleValues() {
        XCTAssertEqual(PlanSurface.sectionSpacing(on: true), style.spacing.m)
        XCTAssertEqual(PlanSurface.bottomPadding(on: true), style.spacing.l)
        XCTAssertEqual(PlanSurface.cardPadding(on: true, legacy: 12), style.spacing.m)
        XCTAssertEqual(PlanSurface.rowRadius(on: true), style.buttonRadius)
        XCTAssertGreaterThanOrEqual(style.effectiveButtonHeight, 44)
    }

    func testFiguresStackOnlyWhenOnAndLargestType() {
        for size in DynamicTypeSize.allCases {
            XCTAssertFalse(PlanSurface.stacksFigures(on: false, size: size), "aus: nie untereinander (\(size))")
            XCTAssertEqual(PlanSurface.stacksFigures(on: true, size: size), size.isAccessibilitySize)
        }
        XCTAssertFalse(PlanSurface.stacksFigures(on: true, size: .large))
        XCTAssertTrue(PlanSurface.stacksFigures(on: true, size: .accessibility3))
    }

    /// Der Schalter selbst: beide Zustände sind über `NewSurface.isOn(defaults:)` erreichbar.
    func testSwitchStatesReachable() throws {
        let suite = "ww35-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        // WW-0273: Ohne Freigabe (Rückweg) beide Zustände über den gespeicherten Wert; mit Freigabe immer an.
        defaults.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(NewSurface.isOn(defaults: defaults, released: false))
        XCTAssertTrue(NewSurface.isOn(defaults: defaults))
        defaults.set(true, forKey: NewSurface.defaultsKey)
        XCTAssertTrue(NewSurface.isOn(defaults: defaults, released: false))
    }
}
