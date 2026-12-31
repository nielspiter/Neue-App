import SwiftData
import SwiftUI
import UIKit
import XCTest
import PhotoCore
@testable import Laechelcheck

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, die Kachelreihe und was dasteht, wenn das neueste Foto nicht zählt.
@MainActor
final class LookVariantTests: XCTestCase {
    private func check(lighting: String = "daylight", paper: Bool = true, light: LightCheck.Result? = nil) throws -> SmileCheck {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoSmile", withExtension: "json"))
        var analysis = try JSONDecoder().decode(SmileAnalysis.self, from: Data(contentsOf: url))
        analysis.photo.lighting = lighting
        analysis.photo.whiteReference = paper ? "paper_visible" : "none"
        return SmileCheck(analysis: analysis, photo: nil, light: light)
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testDeleteAllResetsTheLook() throws {
        let old = UserDefaults.standard.string(forKey: LookVariant.storageKey)
        defer { UserDefaults.standard.set(old, forKey: LookVariant.storageKey) }
        let container = try ModelContainer(for: SmileCheck.self, StainEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        UserDefaults.standard.set("bold", forKey: LookVariant.storageKey)
        AppReset.wipe(context: container.mainContext, badges: BadgeStore(badges: AppRecipe.badges))
        XCTAssertNil(UserDefaults.standard.object(forKey: LookVariant.storageKey))
    }

    /// Drei Fotos und der nächste Platz; mit weniger Fotos folgen die freien Plätze bis zum Vergleich.
    func testTilesMatchTheDrafts() {
        let normal = TileRow(photos: 4, counting: 3)
        XCTAssertEqual(normal.photos, 3)
        XCTAssertEqual(normal.later, [])
        let poor = TileRow(photos: 3, counting: 2)
        XCTAssertEqual(poor.photos, 3)
        XCTAssertEqual(poor.next, 3)
        XCTAssertEqual(poor.later, [])
        XCTAssertEqual(TileRow(photos: 1, counting: 1).later, [3, 4])
    }

    func testThereAreNeverMoreThanFourTiles() {
        for photos in 0...20 {
            for counting in 0...photos {
                let row = TileRow(photos: photos, counting: counting)
                XCTAssertLessThanOrEqual(row.photos + 1 + row.later.count, TileRow.most, "\(photos), \(counting)")
                XCTAssertEqual(row.photos, min(photos, 3))
                XCTAssertTrue(row.later.allSatisfy { $0 > row.next && $0 <= ShadeTrend.photosForMeans })
            }
        }
    }

    func testPhotoFitsSmallAndLargePhones() {
        XCTAssertEqual(TileRow.photoHeight(screen: 482, isSmall: true), 158)
        XCTAssertEqual(TileRow.photoHeight(screen: 0, isSmall: false), 150)
        XCTAssertEqual(TileRow.photoHeight(screen: 900, isSmall: false), 240)
    }

    func testNewestPoorPhotoLeadsThePage() throws {
        XCTAssertNil(SmileStory.newestPoor(nil))
        XCTAssertNil(SmileStory.newestPoor(try check(light: LightCheck.Result(warmth: 0, cast: .neutral))))
        let lamp = try check(lighting: "too_warm", light: LightCheck.Result(warmth: 0.3, cast: .warm))
        let story = try XCTUnwrap(SmileStory.newestPoor(lamp))
        XCTAssertEqual(story.title, T("poor.light"))
        XCTAssertEqual(story.detail, T("poor.paper.warm"))
        XCTAssertEqual(SmileStory.poorReason(lamp.analysis?.conditions, light: lamp.light), T("reason.too_warm"), "Grund auf der Kachel")
    }

    /// Texte jeder Sprache direkt aus den Dateien: Die App folgt der Sprache des iPhones.
    private func inEveryLanguage(_ check: (String, [String: String]) throws -> Void) throws {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: language))
            let texts = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            try check(language, texts)
        }
    }

    /// Auf dem schmalsten iPhone passt bei vier Kacheln jedes Wort mit mindestens 11 Punkt in seine Zeile: nichts wird getrennt.
    func testNoWordIsBrokenOnATile() throws {
        let room: CGFloat = TileFont.room(row: 375, tiles: TileRow.most)
        let words = ["tile.counts", "tile.countsRough", "tile.reason.too_warm", "tile.reason.too_cool", "tile.reason.paper.cool", "reason.flash",
                     "reason.too_dark", "tile.reason.mixed", "reason.covered", "reason.unclear", "reason.paper.warm", "reason.too_bright", "reason.noPaper"]
        let lines = ["tile.notCounted", "tile.again", "tile.then"]
        try inEveryLanguage { code, texts in
            for key in words {
                let text: String = try XCTUnwrap(texts[key], "\(code): \(key)")
                let size: CGFloat = TileFont.size(text, from: 13, weight: .semibold, room: room)
                XCTAssertGreaterThanOrEqual(size, 11)
                for word in text.split(separator: " ") {
                    XCTAssertLessThanOrEqual(TileFont.width(String(word), size, .semibold), room, "\(code), \(key): \(word)")
                }
            }
            for key in lines {
                let text: String = try XCTUnwrap(texts[key], "\(code): \(key)")
                let size: CGFloat = TileFont.size(text, from: 13, weight: .semibold, room: room, isOneLine: true)
                XCTAssertLessThanOrEqual(TileFont.width(text, size, .semibold), room, "\(code), \(key)")
            }
        }
        XCTAssertEqual(TileFont.size("Donaudampfschifffahrt", from: 13, weight: .semibold, room: 20), 11, "nie kleiner")
    }

    /// Zählt das neueste Foto nicht, stehen „Heute“ und eine Fotonummer nie nebeneinander.
    func testFreeTilesAreNotNumberedWhenAPhotoDoesNotCount() throws {
        let poor = TileRow(photos: 1, counting: 0)
        XCTAssertEqual(TileToday<EmptyView>.laterLabels(poor, isEveryPhotoCounted: false), [T("tile.then"), ""])
        let good = TileRow(photos: 1, counting: 1)
        XCTAssertEqual(TileToday<EmptyView>.laterLabels(good, isEveryPhotoCounted: true), [T("photo.number", 3), T("photo.number", 4)])
        try inEveryLanguage { code, texts in
            XCTAssertNotNil(texts["tile.again"], code)
            XCTAssertNotEqual(texts["tile.again"], texts["tab.today"], code)
        }
    }

    /// Die Kachel nennt denselben Grund wie die Seite, nur kürzer.
    func testTileReasonIsShort() throws {
        let lamp = try check(lighting: "too_warm")
        XCTAssertEqual(SmileStory.tileReason(lamp.analysis?.conditions, light: nil), T("tile.reason.too_warm"))
        let dark = try check(lighting: "too_dark")
        XCTAssertEqual(SmileStory.tileReason(dark.analysis?.conditions, light: nil), SmileStory.poorReason(dark.analysis?.conditions, light: nil))
        XCTAssertEqual(SmileStory.tileReason(nil, light: nil), T("reason.unclear"))
        XCTAssertNotEqual(T("tile.countsRough"), T("tile.counts"))
    }

    /// Ein Foto ohne Blatt kann zählen, auf der Kachel steht dann aber „Ohne Blatt“ statt eines Ausschnitts.
    func testPhotoWithoutPaperIsKnown() throws {
        let bare = try check(paper: false)
        XCTAssertEqual(bare.analysis?.conditions.paper, false)
        XCTAssertNotEqual(T("reason.noPaper"), "reason.noPaper")
    }
}
