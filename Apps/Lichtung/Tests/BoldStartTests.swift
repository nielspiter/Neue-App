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

    /// Je Bereich eine eigene Farbe: gut zu sehen in Hell und Dunkel, und keine zwei gleichen sich.
    func testEveryAreaHasItsOwnTone() {
        let areas: [AreaKind] = [.series, .duplicates, .oldScreenshots, .expired]
        for style in [UIUserInterfaceStyle.light, .dark] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            let ground: Double = luminance(UIColor(LStyle.bg).resolvedColor(with: traits))
            let colors: [UIColor] = areas.map { UIColor(LStyle.clearTone($0)).resolvedColor(with: traits) }
            for color in colors { XCTAssertGreaterThanOrEqual(contrast(luminance(color), ground), 3) }
            for first in colors.indices {
                for second in colors.indices where second > first {
                    XCTAssertGreaterThan(distance(colors[first], colors[second]), 0.25, "\(areas[first]) \(areas[second])")
                }
            }
        }
    }

    /// Die beiden kleinen Fotos tragen ein Schild zusammen und sind auf keinem iPhone flache Streifen.
    func testSmallPhotosShareOneSign() {
        func part(_ id: String, _ sign: Sign.Kind) -> NextPicture.Part {
            let item = LibItem(id: id, bytes: 1, date: nil, isVideo: false, duration: 0, pixelWidth: 10, pixelHeight: 10)
            return NextPicture.Part(item: item, sign: sign)
        }
        let three: [NextPicture.Part] = [part("a", .stays), part("b", .goes), part("c", .goes)]
        XCTAssertTrue(NextPicture.sharesSign(three))
        XCTAssertFalse(NextPicture.sharesSign(Array(three.prefix(2))), "ein einzelnes Foto trägt sein eigenes")
        XCTAssertFalse(NextPicture.sharesSign([three[1], three[2], three[0]]), "eines davon bleibt")
        XCTAssertFalse(NextPicture.sharesSign([]))
        for screen in [667, 812, 852, 874, 912, 956] as [CGFloat] {
            for rows in 1...4 {
                let height: CGFloat = BoldStart.pictureHeight(large: false, screen: screen, rows: rows)
                let small: CGFloat = NextPicture.isSideBySide(height) ? height : (height - SpaceLayout.gap) / 2
                XCTAssertGreaterThanOrEqual(small, 98, "\(screen) \(rows)")
            }
        }
    }

    /// „Mit Serien beginnen“ nur, wenn danach noch etwas kommt.
    func testButtonSaysThatItIsTheFirstStep() {
        let report = DemoLibrary.report()
        XCTAssertEqual(StartView.beginTitle(.series, report), T("start.begin.series"))
        for area in StartView.steps(report) {
            let key: String = "start.begin.\(area.rawValue)"
            XCTAssertNotEqual(T(key), key)
        }
        var onlySeries = LibraryReport()
        onlySeries.series = report.series
        XCTAssertEqual(StartView.beginTitle(.series, onlySeries), T("start.review.series"))
    }

    /// Nur die neue Gestaltung nennt, was abgelaufen ist.
    func testExpiredSaysWhatItHolds() {
        XCTAssertEqual(AreaKind.expired.name(isClear: false), AreaKind.expired.title)
        XCTAssertEqual(AreaKind.expired.name(isClear: true), T("area.expired.clear"))
        XCTAssertEqual(AreaKind.series.name(isClear: true), AreaKind.series.title)
    }

    private func distance(_ a: UIColor, _ b: UIColor) -> Double {
        func parts(_ color: UIColor) -> [CGFloat] {
            var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0
            color.getRed(&red, green: &green, blue: &blue, alpha: nil)
            return [red, green, blue]
        }
        let squares: [Double] = zip(parts(a), parts(b)).map { Double(($0 - $1) * ($0 - $1)) }
        return squares.reduce(0, +).squareRoot()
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
        XCTAssertEqual(BoldStart.pictureHeight(large: false, screen: 667, rows: 4), 116)
        XCTAssertEqual(BoldStart.pictureHeight(large: false, screen: 667, rows: 2), 206)
        XCTAssertEqual(BoldStart.pictureHeight(large: false, screen: 852, rows: 4), 132)
        XCTAssertEqual(BoldStart.pictureHeight(large: false, screen: 912, rows: 1), 270)
        XCTAssertEqual(BoldStart.pictureHeight(large: true, screen: 667, rows: 1), 150)
    }

    /// Nur große Videos: Das Bild füllt den Platz von Balken und Zeilen.
    func testVideosFillThePage() {
        XCTAssertEqual(BoldStart.videoHeight(large: false, screen: 667, rows: 0, hasMore: true), 256)
        XCTAssertEqual(BoldStart.videoHeight(large: false, screen: 912, rows: 0, hasMore: true), 370)
        XCTAssertEqual(BoldStart.videoHeight(large: false, screen: 912, rows: 1, hasMore: false), 395)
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
