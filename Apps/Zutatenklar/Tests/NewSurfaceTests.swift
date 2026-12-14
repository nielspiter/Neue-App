import XCTest
@testable import Zutatenklar

/// Paket ZK-0004: Schalter für die neue Oberfläche, ab 14.12.2026 ab Werk an (Platz 1 der Entwurfsseite).
final class NewSurfaceTests: XCTestCase {
    private func freshDefaults(_ name: String) throws -> UserDefaults {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    func testOnWithoutArgument() throws {
        XCTAssertFalse(NewSurface.released)
        XCTAssertTrue(NewSurface.factoryDefault)
        XCTAssertTrue(NewSurface.isOn(defaults: try freshDefaults("zk.newSurface.off")))
    }

    /// Startargument `-newSurface YES` landet als Text im Speicher und muss einschalten.
    func testOnWithLaunchArgumentText() throws {
        let defaults = try freshDefaults("zk.newSurface.arg")
        defaults.set("YES", forKey: NewSurface.defaultsKey)
        XCTAssertTrue(NewSurface.isOn(defaults: defaults))
        defaults.set("NO", forKey: NewSurface.defaultsKey)
        XCTAssertFalse(NewSurface.isOn(defaults: defaults, fallback: true))
        defaults.set(true, forKey: NewSurface.defaultsKey)
        XCTAssertTrue(NewSurface.isOn(defaults: defaults))
    }

    /// Der Ab-Werk-Wert gilt nur ohne gespeicherte Wahl.
    func testFallbackOnlyWithoutStoredChoice() throws {
        let defaults = try freshDefaults("zk.newSurface.fallback")
        XCTAssertTrue(NewSurface.isOn(defaults: defaults, fallback: true))
        defaults.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(NewSurface.isOn(defaults: defaults, fallback: true))
    }

    func testSurfaceStyleValuesAreConsistent() {
        let style = SurfaceStyle.current
        XCTAssertEqual(style.spacing.scale, style.spacing.scale.sorted())
        XCTAssertEqual(style.buttonShape, .rounded)
        XCTAssertEqual(style.buttonRadius, 14)
        XCTAssertEqual(style.accent, SurfaceColor(light: 0x1F4FD8, dark: 0x6B8CFF))
        XCTAssertGreaterThan(style.cardRadius, style.buttonRadius)
    }
}
