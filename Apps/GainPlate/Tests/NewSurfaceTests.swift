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
        XCTAssertEqual(NewSurface.visibleTabs(on: true, mealsTab: false), ["today", "progress", "profile"])
        // GP-0294: Stufe 2 mit vier Reitern, Foto-Knopf in der Mitte.
        XCTAssertEqual(NewSurface.visibleTabs(on: true, mealsTab: true), ["today", "meals", "progress", "profile"])
        XCTAssertEqual(NewSurface.visibleTabs(on: false), ["today", "diary", "progress", "profile"])
        XCTAssertTrue(Set(NewSurface.tabs).isSubset(of: Set(NewSurface.legacyTabs)))
    }

    func testJumpToSwitchedOffTabLandsOnToday() {
        XCTAssertEqual(NewSurface.resolvedTab("diary", on: true, mealsTab: false), "today")
        XCTAssertEqual(NewSurface.resolvedTab("meals", on: true, mealsTab: false), "today")
        XCTAssertEqual(NewSurface.resolvedTab("meals", on: true, mealsTab: true), "meals")
        XCTAssertEqual(NewSurface.resolvedTab("diary", on: false), "diary")
        XCTAssertEqual(NewSurface.resolvedTab("progress", on: true, mealsTab: false), "progress")
    }

    /// Test-Fassung ab Werk EIN, ein gespeichertes Aus gilt aber (Zurückwechseln).
    func testFallbackOnlyWithoutStoredChoice() {
        let defaults = UserDefaults(suiteName: "ns-fallback-\(UUID().uuidString)")!
        XCTAssertTrue(NewSurface.isOn(defaults: defaults, fallback: true))
        defaults.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(NewSurface.isOn(defaults: defaults, fallback: true))
        XCTAssertFalse(NewSurface.testDefault, "Entwicklungs-Läufe: aus")
    }

    /// D66: die Merker der neuen Oberfläche sind genannt (und werden mit „Alles löschen“ entfernt).
    func testPrefsKeysListed() {
        XCTAssertEqual(Set(NewSurfacePrefs.allKeys), ["ns.barcodeIntroSeen", "ns.kcalShowsEaten", "ns.photoIntroSeen", "ns.todayMoreOpen"])
        XCTAssertFalse(NewSurfacePrefs.allKeys.contains(NewSurface.defaultsKey))
    }

    /// Startargument `-newSurface YES` landet als Text im Speicher; muss die neue Oberfläche einschalten.
    func testLaunchArgumentTextTurnsOn() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "test.newSurfaceArg"))
        defaults.removePersistentDomain(forName: "test.newSurfaceArg")
        XCTAssertFalse(NewSurface.isOn(defaults: defaults, fallback: false))
        XCTAssertTrue(NewSurface.isOn(defaults: defaults, fallback: true))
        defaults.set("YES", forKey: NewSurface.defaultsKey)
        XCTAssertTrue(NewSurface.isOn(defaults: defaults, fallback: false))
        defaults.set("NO", forKey: NewSurface.defaultsKey)
        XCTAssertFalse(NewSurface.isOn(defaults: defaults, fallback: true))
        defaults.set(true, forKey: NewSurface.defaultsKey)
        XCTAssertTrue(NewSurface.isOn(defaults: defaults, fallback: false))
    }

    /// D54: Kurzanleitung nur auf der neuen Oberfläche und nur einmal.
    func testPhotoIntroOnce() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "test.photoIntro"))
        defaults.removePersistentDomain(forName: "test.photoIntro")
        XCTAssertTrue(NewSurfacePrefs.needsPhotoIntro(newSurface: true, defaults: defaults))
        XCTAssertFalse(NewSurfacePrefs.needsPhotoIntro(newSurface: false, defaults: defaults))
        defaults.set(true, forKey: NewSurfacePrefs.photoIntroKey)
        XCTAssertFalse(NewSurfacePrefs.needsPhotoIntro(newSurface: true, defaults: defaults))
        // D82: „Hinweise wieder zeigen“ setzt beide Einweisungen zurück.
        defaults.set(true, forKey: NewSurfacePrefs.barcodeIntroKey)
        NewSurfacePrefs.resetIntros(defaults: defaults)
        XCTAssertTrue(NewSurfacePrefs.needsPhotoIntro(newSurface: true, defaults: defaults))
        XCTAssertFalse(defaults.bool(forKey: NewSurfacePrefs.barcodeIntroKey))
    }
}
