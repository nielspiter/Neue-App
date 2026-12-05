import XCTest
@testable import GainPlate

/// Paket P0 des Neuaufbaus: Schalter für die neue Oberfläche, alte Bereiche abschalten statt löschen.
final class NewSurfaceTests: XCTestCase {
    func testOffByDefaultUntilMainFlowIsChecked() {
        XCTAssertFalse(NewSurface.released)
        let defaults = UserDefaults(suiteName: "new-surface-\(UUID().uuidString)")!
        XCTAssertFalse(NewSurface.isOn(defaults: defaults))
        defaults.set(true, forKey: NewSurface.defaultsKey)
        XCTAssertTrue(NewSurface.isOn(defaults: defaults))
    }

    func testNewSurfaceHasThreeTabsAndLegacyKeepsAllFour() {
        XCTAssertEqual(NewSurface.visibleTabs(on: true), ["today", "progress", "profile"])
        XCTAssertEqual(NewSurface.visibleTabs(on: false), ["today", "diary", "progress", "profile"])
        XCTAssertTrue(Set(NewSurface.tabs).isSubset(of: Set(NewSurface.legacyTabs)))
    }

    func testJumpToSwitchedOffTabLandsOnToday() {
        XCTAssertEqual(NewSurface.resolvedTab("diary", on: true), "today")
        XCTAssertEqual(NewSurface.resolvedTab("diary", on: false), "diary")
        XCTAssertEqual(NewSurface.resolvedTab("progress", on: true), "progress")
    }

    /// Test-Fassung ab Werk EIN, ein gespeichertes Aus gilt aber (Zurückwechseln).
    func testFallbackOnlyWithoutStoredChoice() {
        let defaults = UserDefaults(suiteName: "ns-fallback-\(UUID().uuidString)")!
        XCTAssertTrue(NewSurface.isOn(defaults: defaults, fallback: true))
        defaults.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(NewSurface.isOn(defaults: defaults, fallback: true))
        XCTAssertFalse(NewSurface.testDefault(receipt: nil))
    }

    /// D66: die Merker der neuen Oberfläche sind genannt (und werden mit „Alles löschen“ entfernt).
    func testPrefsKeysListed() {
        XCTAssertEqual(Set(NewSurfacePrefs.allKeys), ["ns.barcodeIntroSeen", "ns.kcalShowsEaten"])
        XCTAssertFalse(NewSurfacePrefs.allKeys.contains(NewSurface.defaultsKey))
    }
}
