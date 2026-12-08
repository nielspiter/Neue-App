import XCTest
import SwiftUI
@testable import GainPlate

/// GP-0101 (D271): Plus-Blatt in Stufe 2 – Kacheln, „Zuletzt“ nur mit Daten, große Schrift, Tippflächen.
final class Z2Gp0101PlusSheetTests: XCTestCase {
    private func defaults(stage2: Bool, newSurface: Bool = true) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0101-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    func testOnlyStage2OfNewSurface() {
        XCTAssertTrue(Z2PlusSheet.isOn(defaults: defaults(stage2: true)))
        XCTAssertFalse(Z2PlusSheet.isOn(defaults: defaults(stage2: false)))
        XCTAssertFalse(Z2PlusSheet.isOn(defaults: defaults(stage2: true, newSurface: false)))
    }

    func testTilesAndRows() {
        let all = NewEntryChoice.visible(exerciseOffered: true, weightOffered: true)
        // GP-0180 (Masterplan Nr. 1, E13): nur Mahlzeiten; Training und Gewicht weder Kachel noch Zeile.
        XCTAssertEqual(Z2PlusSheet.tiles(from: all), [.photo, .barcode, .search, .saved])
        XCTAssertEqual(Z2PlusSheet.rows(from: all), [])
        let noTraining = NewEntryChoice.visible(exerciseOffered: false, weightOffered: true)
        XCTAssertEqual(Z2PlusSheet.tiles(from: noTraining), [.photo, .barcode, .search, .saved])
    }

    func testRecentOnlyWithData() {
        XCTAssertFalse(Z2PlusSheet.showsRecent([]))
        XCTAssertEqual(Z2PlusSheet.recentNames(names: [], dates: []), [])
        let t = Date(timeIntervalSince1970: 1_800_000_000)
        let names = ["Reis", "Apfel", "Reis", "Skyr", "Brot", ""]
        let dates = (0..<6).map { t.addingTimeInterval(Double($0) * 60) }
        let recent = Z2PlusSheet.recentNames(names: names, dates: dates)
        XCTAssertEqual(recent.count, 3)
        XCTAssertEqual(recent, ["Brot", "Skyr", "Reis"])
        XCTAssertEqual(Z2PlusSheet.recentLine(recent), "Brot · Skyr · Reis")
        XCTAssertTrue(Z2PlusSheet.showsRecent(recent))
        // Tagessummen zählen nicht.
        XCTAssertEqual(Z2PlusSheet.recentNames(names: ["Tag"], dates: [t], skip: [true]), [])
    }

    func testBigTextStacksTiles() {
        XCTAssertFalse(Z2PlusSheet.stacked(for: .large))
        XCTAssertFalse(Z2PlusSheet.stacked(for: .xxxLarge))
        XCTAssertTrue(Z2PlusSheet.stacked(for: .accessibility1))
        XCTAssertTrue(Z2PlusSheet.stacked(for: .accessibility5))
    }

    func testTapTargetsAtLeast44() {
        XCTAssertGreaterThanOrEqual(Z2PlusSheet.minTap, 44)
        XCTAssertGreaterThanOrEqual(Z2PlusSheet.tileMinHeight, 44)
    }

    func testTextsExistInBothLanguages() {
        for key in ["s2.np45.recent.title", "s2.np45.recent.hint"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }
}
