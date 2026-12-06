import XCTest
@testable import Wiederwert

/// Paket WW-0002: Schalter für die nahe Fassung. Ab Werk aus, Startargument `-newSurface YES` schaltet ein.
final class NewSurfaceTests: XCTestCase {
    private func freshDefaults(_ name: String) throws -> UserDefaults {
        let suite = "\(name)-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    func testOffByDefault() throws {
        XCTAssertFalse(NewSurface.released)
        let defaults = try freshDefaults("ww-ns-default")
        XCTAssertNil(defaults.object(forKey: NewSurface.defaultsKey))
        XCTAssertFalse(NewSurface.isOn(defaults: defaults))
    }

    /// Startargument `-newSurface YES` landet als Text „YES“ im Speicher und muss einschalten (Lehre vom 5.12.).
    func testLaunchArgumentTextYesTurnsOn() throws {
        let defaults = try freshDefaults("ww-ns-text")
        defaults.set("YES", forKey: NewSurface.defaultsKey)
        XCTAssertTrue(NewSurface.isOn(defaults: defaults))
        defaults.set("NO", forKey: NewSurface.defaultsKey)
        XCTAssertFalse(NewSurface.isOn(defaults: defaults))
    }

    func testBoolValues() throws {
        let defaults = try freshDefaults("ww-ns-bool")
        defaults.set(true, forKey: NewSurface.defaultsKey)
        XCTAssertTrue(NewSurface.isOn(defaults: defaults))
        defaults.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(NewSurface.isOn(defaults: defaults, fallback: true))
    }

    /// Der Ab-Werk-Wert gilt nur, wenn nichts gespeichert ist.
    func testFallbackOnlyWithoutStoredChoice() throws {
        let defaults = try freshDefaults("ww-ns-fallback")
        XCTAssertTrue(NewSurface.isOn(defaults: defaults, fallback: true))
        defaults.removeObject(forKey: NewSurface.defaultsKey)
        XCTAssertFalse(NewSurface.isOn(defaults: defaults, fallback: false))
    }

    func testTestFlightDefaultOnlyForSandboxReceipt() {
        // In Test-Läufen (DEBUG) immer aus; die Unterscheidung TestFlight/App Store gilt nur in der Release-Fassung.
        XCTAssertFalse(NewSurface.testDefault(receipt: URL(fileURLWithPath: "/tmp/receipt")))
        XCTAssertFalse(NewSurface.testDefault(receipt: nil))
    }
}
