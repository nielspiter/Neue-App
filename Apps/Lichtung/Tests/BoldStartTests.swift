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

    /// Zwei Töne: der gewählte Bereich und der Rest. Beide heben sich in Hell und Dunkel vom Grund ab und deutlich voneinander.
    func testTwoClearTones() {
        for style in [UIUserInterfaceStyle.light, .dark] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            let ground: Double = luminance(UIColor(LStyle.bg).resolvedColor(with: traits))
            let picked: Double = luminance(UIColor(LStyle.clearTone(isPicked: true)).resolvedColor(with: traits))
            let rest: Double = luminance(UIColor(LStyle.clearTone(isPicked: false)).resolvedColor(with: traits))
            XCTAssertGreaterThanOrEqual(contrast(picked, ground), 3)
            XCTAssertGreaterThanOrEqual(contrast(rest, ground), 3)
            XCTAssertGreaterThanOrEqual(contrast(picked, rest), 1.5)
        }
    }

    /// Rot ist nur der gewählte Bereich. Ohne Auswahl sind alle gezählten rot; was nicht gezählt wird, bleibt grau.
    func testTonesFollowTheChoice() {
        let areas: [AreaKind?] = [.oldScreenshots, nil, .expired]
        let red: Color = LStyle.clearTone(isPicked: true), grey: Color = LStyle.clearTone(isPicked: false)
        let traits = UITraitCollection(userInterfaceStyle: .light)
        func values(_ colors: [Color]) -> [Double] { colors.map { luminance(UIColor($0).resolvedColor(with: traits)) } }
        XCTAssertEqual(values(LStyle.clearTones(areas, selected: 2)), values([grey, grey, red]))
        XCTAssertEqual(values(LStyle.clearTones(areas, selected: nil)), values([red, grey, red]))
    }

    private func contrast(_ a: Double, _ b: Double) -> Double { (max(a, b) + 0.05) / (min(a, b) + 0.05) }

    /// Leuchtdichte von 0 bis 1.
    private func luminance(_ color: UIColor) -> Double {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: nil)
        func linear(_ value: CGFloat) -> Double {
            let v = Double(value)
            return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
    }

    func testPictureTakesTheRoomOfMissingAreas() {
        XCTAssertEqual(BoldStart.pictureHeight(large: false, screen: 667, rows: 4), 64)
        XCTAssertEqual(BoldStart.pictureHeight(large: false, screen: 667, rows: 2), 154)
        XCTAssertEqual(BoldStart.pictureHeight(large: false, screen: 852, rows: 4), 78)
        XCTAssertEqual(BoldStart.pictureHeight(large: false, screen: 912, rows: 1), 222)
        XCTAssertEqual(BoldStart.pictureHeight(large: true, screen: 667, rows: 1), 150)
    }

    /// Nur große Videos: Das Bild füllt den Platz von Balken und Zeilen.
    func testVideosFillThePage() {
        XCTAssertEqual(BoldStart.videoHeight(large: false, screen: 667, rows: 0, hasMore: true), 214)
        XCTAssertEqual(BoldStart.videoHeight(large: false, screen: 912, rows: 0, hasMore: true), 312)
        XCTAssertEqual(BoldStart.videoHeight(large: false, screen: 912, rows: 1, hasMore: false), 337)
        XCTAssertEqual(BoldStart.videoHeight(large: true, screen: 912, rows: 0, hasMore: true), 150)
    }

    func testNotCountedStandsApart() {
        let report = DemoLibrary.report()
        XCTAssertEqual(NotCounted.areas(report, shown: .series), [.videos, .blurry])
        XCTAssertEqual(NotCounted.areas(report, shown: .videos), [.blurry])
        XCTAssertTrue(NotCounted.areas(LibraryReport(), shown: nil).isEmpty)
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
