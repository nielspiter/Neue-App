import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0087 (D257): Chips „Zuletzt“ und „Gespeichert“ im Suchen-Blatt, nur Stufe 2.
final class Z2Gp0087SearchChipsTests: XCTestCase {
    private func suite() throws -> UserDefaults {
        try XCTUnwrap(UserDefaults(suiteName: "test.z2Chips.\(UUID().uuidString)"))
    }

    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    func testShownOnlyInStage2OfNewSurface() throws {
        let d = try suite()
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2SearchChip.isShown(defaults: d, fallback: false, stage2Fallback: false), "Stufe 1: aus")
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2SearchChip.isShown(defaults: d, fallback: false, stage2Fallback: false), "Stufe 2: an")
        d.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(Z2SearchChip.isShown(defaults: d, fallback: false, stage2Fallback: false), "alte Oberfläche: aus")
    }

    func testWithoutChipSectionsAreUnchanged() {
        for saved in 0...2 { for recent in 0...2 {
            XCTAssertEqual(Z2SearchChip.sections(selected: nil, savedCount: saved, recentCount: recent, describeOffered: true),
                           NewSearchLogic.idleSections(savedCount: saved, recentCount: recent, describeOffered: true))
        } }
    }

    func testChipShowsOnlyItsSectionWithExistingData() {
        XCTAssertEqual(Z2SearchChip.sections(selected: .recent, savedCount: 3, recentCount: 2, describeOffered: true),
                       [.recent, .describe])
        XCTAssertEqual(Z2SearchChip.sections(selected: .saved, savedCount: 3, recentCount: 2, describeOffered: true),
                       [.saved, .describe])
        XCTAssertEqual(Z2SearchChip.sections(selected: .saved, savedCount: 0, recentCount: 2, describeOffered: true),
                       [.describe])
    }

    func testEmptyChipShowsEmptyState() {
        XCTAssertEqual(Z2SearchChip.emptyChip(selected: .saved, savedCount: 0, recentCount: 4), .saved)
        XCTAssertEqual(Z2SearchChip.emptyChip(selected: .recent, savedCount: 4, recentCount: 0), .recent)
        XCTAssertNil(Z2SearchChip.emptyChip(selected: .saved, savedCount: 1, recentCount: 0))
        XCTAssertNil(Z2SearchChip.emptyChip(selected: nil, savedCount: 0, recentCount: 0))
    }

    func testTapTogglesSelection() {
        XCTAssertEqual(Z2SearchChip.toggled(nil, tapped: .recent), .recent)
        XCTAssertEqual(Z2SearchChip.toggled(.recent, tapped: .saved), .saved)
        XCTAssertNil(Z2SearchChip.toggled(.saved, tapped: .saved))
    }

    func testTextsExistInGermanAndEnglishAndAreCalm() throws {
        for language in ["de", "en"] {
            let t = try table(language)
            for chip in Z2SearchChip.allCases {
                let title: String = try XCTUnwrap(t[chip.titleKey], "\(language): \(chip.titleKey)")
                XCTAssertFalse(title.isEmpty)
                let empty: String = try XCTUnwrap(t[chip.emptyKey], "\(language): \(chip.emptyKey)")
                XCTAssertNil(empty.rangeOfCharacter(from: .decimalDigits), "\(language): Zahl im leeren Zustand")
                XCTAssertFalse(empty.contains("!"))
                XCTAssertEqual(NewSurfaceWording.approxCount(empty), 0)
            }
        }
    }
}
