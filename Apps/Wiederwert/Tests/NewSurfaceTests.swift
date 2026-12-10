import XCTest
@testable import Wiederwert

/// Paket WW-0002: Schalter für die nahe Fassung. Seit WW-0273 (Stufe A) freigegeben, also ab Werk an. Die Regel für den
/// gespeicherten Wert (Startargument `-newSurface YES/NO`) prüfen die Tests mit `released: false`: Sie gilt wieder, sobald
/// der Rückweg (`released = false`) genommen wird.
final class NewSurfaceTests: XCTestCase {
    private func freshDefaults(_ name: String) throws -> UserDefaults {
        let suite = "\(name)-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    /// WW-0273: freigegeben, ab Werk an; ohne Freigabe (Rückweg) wieder aus.
    func testOnByDefaultAfterRelease() throws {
        XCTAssertTrue(NewSurface.released)
        let defaults = try freshDefaults("ww-ns-default")
        XCTAssertNil(defaults.object(forKey: NewSurface.defaultsKey))
        XCTAssertTrue(NewSurface.isOn(defaults: defaults))
        XCTAssertFalse(NewSurface.isOn(defaults: defaults, released: false), "Rückweg: ohne Freigabe ab Werk aus")
        // Nach der Freigabe zählt ein gespeichertes NO nicht mehr (Regel aus WW-0057).
        defaults.set("NO", forKey: NewSurface.defaultsKey)
        XCTAssertTrue(NewSurface.isOn(defaults: defaults))
    }

    /// Startargument `-newSurface YES` landet als Text „YES“ im Speicher und muss einschalten (Lehre vom 5.12.).
    func testLaunchArgumentTextYesTurnsOn() throws {
        let defaults = try freshDefaults("ww-ns-text")
        defaults.set("YES", forKey: NewSurface.defaultsKey)
        XCTAssertTrue(NewSurface.isOn(defaults: defaults, released: false))
        defaults.set("NO", forKey: NewSurface.defaultsKey)
        XCTAssertFalse(NewSurface.isOn(defaults: defaults, released: false))
    }

    func testBoolValues() throws {
        let defaults = try freshDefaults("ww-ns-bool")
        defaults.set(true, forKey: NewSurface.defaultsKey)
        XCTAssertTrue(NewSurface.isOn(defaults: defaults, released: false))
        defaults.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(NewSurface.isOn(defaults: defaults, fallback: true, released: false))
    }

    /// Der Ab-Werk-Wert gilt nur, wenn nichts gespeichert ist.
    func testFallbackOnlyWithoutStoredChoice() throws {
        let defaults = try freshDefaults("ww-ns-fallback")
        XCTAssertTrue(NewSurface.isOn(defaults: defaults, fallback: true, released: false))
        defaults.removeObject(forKey: NewSurface.defaultsKey)
        XCTAssertFalse(NewSurface.isOn(defaults: defaults, fallback: false, released: false))
    }

    func testTestFlightDefaultOnlyForSandboxReceipt() {
        // In Test-Läufen (DEBUG) immer aus; die Unterscheidung TestFlight/App Store gilt nur in der Release-Fassung.
        XCTAssertFalse(NewSurface.testDefault(receipt: URL(fileURLWithPath: "/tmp/receipt")))
        XCTAssertFalse(NewSurface.testDefault(receipt: nil))
    }
}
