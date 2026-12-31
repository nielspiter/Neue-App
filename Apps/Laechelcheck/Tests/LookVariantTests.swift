import SwiftData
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

    /// Wie in den beiden Entwürfen: vier Fotos und „Heute“, oder drei Fotos, „Foto 3“ und „Foto 4“.
    func testTilesMatchTheDrafts() {
        let normal = TileRow(photos: 4, counting: 3)
        XCTAssertEqual(normal.photos, 4)
        XCTAssertEqual(normal.later, [])
        let poor = TileRow(photos: 3, counting: 2)
        XCTAssertEqual(poor.photos, 3)
        XCTAssertEqual(poor.next, 3)
        XCTAssertEqual(poor.later, [4])
        XCTAssertEqual(TileRow(photos: 1, counting: 1).later, [3, 4])
    }

    func testThereAreNeverMoreThanFiveTiles() {
        for photos in 0...20 {
            for counting in 0...photos {
                let row = TileRow(photos: photos, counting: counting)
                XCTAssertLessThanOrEqual(row.photos + 1 + row.later.count, TileRow.most, "\(photos), \(counting)")
                XCTAssertEqual(row.photos, min(photos, 4))
                XCTAssertTrue(row.later.allSatisfy { $0 > row.next && $0 <= ShadeTrend.photosForMeans })
            }
        }
    }

    func testPhotoFitsSmallAndLargePhones() {
        XCTAssertEqual(TileRow.photoHeight(screen: 482, isSmall: true), 170)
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

    /// Ein Foto ohne Blatt kann zählen, auf der Kachel steht dann aber „Ohne Blatt“ statt eines Ausschnitts.
    func testPhotoWithoutPaperIsKnown() throws {
        let bare = try check(paper: false)
        XCTAssertEqual(bare.analysis?.conditions.paper, false)
        XCTAssertNotEqual(T("reason.noPaper"), "reason.noPaper")
    }
}
