import XCTest
import SwiftUI
@testable import GainPlate

/// GP-0063 (D233): Erscheinungsbild Hell/Dunkel/System nur in Stufe 2, lokal gespeichert, Standard System.
final class Z2Gp0063AppearanceTests: XCTestCase {
    private func defaults(stage2: Bool?, newSurface: Bool = true) -> UserDefaults {
        let name = "z2gp0063.\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        if let stage2 { d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey) }
        return d
    }

    func testDefaultIsSystem() {
        let d = defaults(stage2: true)
        XCTAssertEqual(Z2Appearance.stored(defaults: d), .system)
        XCTAssertNil(Z2Appearance.colorScheme(defaults: d))
    }

    func testSwitchingSavesAndGivesScheme() {
        let d = defaults(stage2: true)
        Z2Appearance.save(.dark, defaults: d)
        XCTAssertEqual(d.string(forKey: Z2Appearance.defaultsKey), "dark")
        XCTAssertEqual(Z2Appearance.stored(defaults: d), .dark)
        XCTAssertEqual(Z2Appearance.colorScheme(defaults: d), .dark)
        Z2Appearance.save(.light, defaults: d)
        XCTAssertEqual(Z2Appearance.colorScheme(defaults: d), .light)
        Z2Appearance.save(.system, defaults: d)
        XCTAssertNil(Z2Appearance.colorScheme(defaults: d))
    }

    func testWithoutStage2AlwaysSystem() {
        let off = defaults(stage2: false)
        Z2Appearance.save(.dark, defaults: off)
        XCTAssertFalse(Z2Appearance.isActive(defaults: off))
        XCTAssertNil(Z2Appearance.colorScheme(defaults: off))
        let oldSurface = defaults(stage2: true, newSurface: false)
        Z2Appearance.save(.light, defaults: oldSurface)
        XCTAssertFalse(Z2Appearance.isActive(defaults: oldSurface))
        XCTAssertNil(Z2Appearance.colorScheme(defaults: oldSurface))
    }

    func testUnknownStoredValueFallsBackToSystem() {
        let d = defaults(stage2: true)
        d.set("blau", forKey: Z2Appearance.defaultsKey)
        XCTAssertEqual(Z2Appearance.stored(defaults: d), .system)
        XCTAssertNil(Z2Appearance.colorScheme(defaults: d))
    }

    func testAllChoicesHaveTexts() {
        XCTAssertEqual(Z2Appearance.allCases, [.system, .light, .dark])
        for c in Z2Appearance.allCases { XCTAssertNotEqual(T(c.titleKey), c.titleKey) }
    }
}
