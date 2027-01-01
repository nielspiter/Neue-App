import PhotoCore
import SwiftUI
import UIKit
import XCTest
@testable import Lichtung

/// Neue Gestaltung der ersten Durchsicht (`LookVariant.bold`): der Schalter, echte Gruppen und die Funde.
@MainActor
final class BoldStartTests: XCTestCase {
    private func item(_ id: String, favorite: Bool = false) -> LibItem {
        LibItem(id: id, bytes: 1_000_000, date: nil, isVideo: false, duration: 0, pixelWidth: 10, pixelHeight: 10, isFavorite: favorite)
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

    func testDeletingAllDataForgetsTheLook() throws {
        let name = "lichtung-test-" + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set("bold", forKey: LookVariant.storageKey)
        let store = LibraryStore(demo: false, library: FakeLibrary(["a"]), defaults: defaults, cancelReminder: {}, folder: ownFolder,
                                 scanner: { LibraryReport() })
        store.resetLocalData()
        XCTAssertNil(defaults.object(forKey: LookVariant.storageKey))
    }

    // MARK: Start nach der Durchsicht

    /// Die vier Töne unterscheiden sich in der Helligkeit, hell und dunkel: So kommt es nicht auf den Farbton an.
    func testClearTonesDifferInLightness() {
        let areas: [AreaKind] = [.series, .duplicates, .oldScreenshots, .expired]
        for style in [UIUserInterfaceStyle.light, .dark] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            let levels: [Double] = areas.map { lightness(UIColor(LStyle.clearTone($0)).resolvedColor(with: traits)) }.sorted()
            for (low, high) in zip(levels, levels.dropFirst()) { XCTAssertGreaterThan(high - low, 18, "\(levels)") }
        }
        XCTAssertNotNil(LStyle.clearEdge(.oldScreenshots))
        XCTAssertNil(LStyle.clearEdge(.series))
    }

    /// Helligkeit L* von 0 bis 100.
    private func lightness(_ color: UIColor) -> Double {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: nil)
        func linear(_ value: CGFloat) -> Double {
            let v = Double(value)
            return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
        }
        let y: Double = 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
        return 116 * pow(y, 1.0 / 3.0) - 16
    }

    func testPictureTakesTheRoomOfMissingAreas() {
        XCTAssertEqual(BoldStart.pictureHeight(large: false, screen: 667, rows: 4), 64)
        XCTAssertEqual(BoldStart.pictureHeight(large: false, screen: 667, rows: 2), 154)
        XCTAssertEqual(BoldStart.pictureHeight(large: false, screen: 852, rows: 4), 102)
        XCTAssertEqual(BoldStart.pictureHeight(large: false, screen: 912, rows: 1), 222)
        XCTAssertEqual(BoldStart.pictureHeight(large: true, screen: 667, rows: 1), 150)
    }

    func testNotCountedStandsApart() {
        let report = DemoLibrary.report()
        XCTAssertEqual(NotCounted.areas(report, shown: .series), [.videos, .blurry])
        XCTAssertEqual(NotCounted.areas(report, shown: .videos), [.blurry])
        XCTAssertTrue(NotCounted.areas(LibraryReport(), shown: nil).isEmpty)
        XCTAssertTrue(NotCounted.heading(2_430_000_000).contains(Fmt.size(ByteSum(bytes: 2_430_000_000, isEstimate: false))))
        XCTAssertFalse(NotCounted.heading(0).contains("0"))
    }

    /// Ein Bildfeld haben nur Serien und Duplikate, und nur mit echtem Fund.
    func testFieldsOnlyWithFinds() {
        let report = DemoLibrary.report()
        XCTAssertEqual(BoldStart.fields(report), [.series, .duplicates])
        var noCopies = report
        noCopies.duplicates = []
        XCTAssertEqual(BoldStart.fields(noCopies), [.series])
        XCTAssertTrue(BoldStart.fields(LibraryReport()).isEmpty)
    }

    /// In jeder Gruppe bleibt genau das Bild, das die App vorschlägt, und mindestens eines kann gehen.
    func testGroupsShowTheProposal() {
        let report = DemoLibrary.report()
        let series = PictureGroup.all(.series, report, most: 3)
        XCTAssertEqual(series.count, 3)
        for (group, source) in zip(series, report.series) {
            XCTAssertEqual(group.stays.id, source.members[source.keepIndex].id)
            XCTAssertFalse(group.goes.contains { $0.id == group.stays.id })
            XCTAssertTrue((2...3).contains(group.pictures.count))
            XCTAssertEqual(group.pictures.first?.id, group.stays.id)
        }
        XCTAssertTrue(PictureGroup.all(.oldScreenshots, report, most: 3).isEmpty, "einzelne Bilder sind keine Gruppe")
    }

    /// Verschonte Kopien und Favoriten gehen nicht; bleibt nichts zum Gehen, gibt es keine Gruppe.
    func testSparedCopiesAreNotShownAsGoing() {
        var report = LibraryReport()
        report.duplicates = [DuplicateGroup(items: [item("o"), item("k1"), item("k2"), item("fav", favorite: true)])]
        report.spared = ["k1"]
        let groups = PictureGroup.all(.duplicates, report, most: 3)
        XCTAssertEqual(groups.map(\.stays.id), ["fav"])
        XCTAssertEqual(groups.first?.goes.map(\.id), ["o", "k2"])
        report.spared = ["o", "k1", "k2"]
        XCTAssertTrue(PictureGroup.all(.duplicates, report, most: 3).isEmpty)
        XCTAssertTrue(BoldStart.fields(report).isEmpty)
    }

    func testFindsForgottenAfterTheScan() async throws {
        let name = "lichtung-test-" + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let store = LibraryStore(demo: false, library: FakeLibrary(["a"]), defaults: defaults, cancelReminder: {}, folder: ownFolder,
                                 scanner: { LibraryReport() })
        store.access = .full
        store.isScanning = true
        var part = LibraryReport()
        part.duplicates = [DuplicateGroup(items: [item("o"), item("k")])]
        store.showFinds(LibraryStore.finds(shown: part), report: part, epoch: 0)
        XCTAssertEqual(store.finds.map(\.id), ["k"])
        XCTAssertEqual(store.foundSoFar?.duplicates.count, 1)
        store.isScanning = false
        await store.scan()
        XCTAssertTrue(store.finds.isEmpty)
        XCTAssertNil(store.foundSoFar)
    }

    func testPicturesStayTappable() {
        for screen in [667, 812, 852, 912, 956] as [CGFloat] {
            for large in [false, true] {
                XCTAssertGreaterThanOrEqual(BoldStart.tileHeight(large: large, screen: screen), 44)
                XCTAssertGreaterThanOrEqual(BoldStart.rows(large: large, screen: screen), 1)
            }
        }
        XCTAssertEqual(BoldStart.rows(large: false, screen: 667), 2)
        XCTAssertEqual(BoldStart.rows(large: false, screen: 912), 3)
    }
}
