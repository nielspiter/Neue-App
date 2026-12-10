import XCTest
import SwiftUI
@testable import Wiederwert

/// Paket WW-0043: Profil-Zeilen von Wiederwert in beiden Zuständen des Schalters. Aus = bisherige Werte, ein = Werte der nahen Fassung.
final class WW0043ProfileSurfaceTests: XCTestCase {
    private let style = SurfaceStyle.current

    func testOffKeepsLegacyValues() {
        XCTAssertNil(ProfileSurface.rowVerticalInset(on: false))
        XCTAssertNil(ProfileSurface.rowHorizontalInset(on: false))
        XCTAssertNil(ProfileSurface.titleFont(on: false))
        XCTAssertEqual(ProfileSurface.noteSpacing(on: false), 4)
        XCTAssertEqual(ProfileSurface.noteFont(on: false), .footnote)
    }

    func testOnUsesSurfaceStyleValues() {
        XCTAssertEqual(ProfileSurface.rowVerticalInset(on: true), style.spacing.cozy)
        XCTAssertEqual(ProfileSurface.rowHorizontalInset(on: true), style.spacing.m)
        XCTAssertEqual(ProfileSurface.titleFont(on: true), .body)
        XCTAssertEqual(ProfileSurface.noteSpacing(on: true), style.spacing.s)
        // WW-0060 (Leitfaden Frage 15): Erklärzeile in der Rolle „Zusatz“ (13), nicht 15.
        XCTAssertEqual(ProfileSurface.noteFont(on: true), .footnote)
    }

    /// Der Schalter selbst: beide Zustände sind über `NewSurface.isOn(defaults:)` erreichbar.
    func testSwitchStatesReachable() throws {
        let suite = "ww43-\(UUID().uuidString)"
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
