import PhotoCore
import XCTest
@testable import Lichtung

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, das Bildfeld auf dem Start, echte Gruppen und die Funde der ersten Durchsicht.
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

    // MARK: Bildfeld

    private let field = CGSize(width: 335, height: 292)

    /// Jeder Bereich mit Betrag steht im Feld, der größte zuerst; zusammen ergeben sie die große Zahl.
    func testEveryCountedAreaIsInTheField() {
        let report = DemoLibrary.report()
        let areas = SaldoPlan.areas(report)
        XCTAssertEqual(areas, [.series, .duplicates, .oldScreenshots, .expired])
        XCTAssertEqual(areas.reduce(Int64(0)) { $0 + report.bytes($1) }, report.proposedBytes)
        let plan = SaldoPlan.make(areas, width: 335, minima: [118, 130], isLarge: false)
        XCTAssertEqual(plan.blocks, [.series, .duplicates])
        XCTAssertEqual(plan.strip, [.oldScreenshots, .expired])
        XCTAssertFalse(plan.stacks)
        XCTAssertTrue(SaldoPlan.areas(LibraryReport()).isEmpty)
    }

    func testOnlyVideosFillTheField() {
        var report = LibraryReport()
        report.videos = DemoLibrary.report().videos
        XCTAssertEqual(SaldoPlan.areas(report), [.videos])
        var both = DemoLibrary.report()
        both.expired = []
        both.duplicates = []
        both.oldScreenshots = []
        XCTAssertEqual(SaldoPlan.areas(both), [.series], "neben gezählten Bereichen stehen Videos nur in ihrer Zeile")
    }

    func testNamesThatDoNotFitStandBelowEachOther() {
        let areas: [AreaKind] = [.oldScreenshots, .series]
        XCTAssertFalse(SaldoPlan.make(areas, width: 335, minima: [165, 165], isLarge: false).stacks)
        XCTAssertTrue(SaldoPlan.make(areas, width: 335, minima: [170, 165], isLarge: false).stacks)
        XCTAssertTrue(SaldoPlan.make(areas, width: 335, minima: [118, 118], isLarge: true).stacks)
        XCTAssertFalse(SaldoPlan.make([.series], width: 335, minima: [170], isLarge: false).stacks)
    }

    /// Bei normaler Schrift passen in jeder Sprache je zwei Namen nebeneinander, auch auf dem kleinsten iPhone.
    func testNamesFitSideBySideInEveryLanguage() throws {
        for code in LichtLanguage.codes {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"), code)
            let bundle = try XCTUnwrap(Bundle(path: path), code)
            let widths: [CGFloat] = LibraryReport.counted.map { area in
                SaldoField.nameWidth(bundle.localizedString(forKey: "area." + area.rawValue, value: "", table: nil), size: 20)
            }
            let two: [CGFloat] = Array(widths.sorted(by: >).prefix(2))
            XCTAssertLessThanOrEqual(two.reduce(0, +) + SaldoLayout.gap, 335, code)
        }
    }

    /// Ein bis vier Bereiche, auch winzige: Das Feld ist ganz gefüllt, nichts überlappt, jedes Stück ist zu treffen.
    func testFieldIsFullAndEveryPieceCanBeTapped() {
        let cases: [([Int64], [Int64])] = [([1_050], []), ([1_050, 1_010], []), ([5_000, 1], []), ([1_050, 1_010], [361]),
                                           ([1_050, 1_010], [361, 11]), ([9_000_000, 2], [1, 1]), ([500, 500], [500, 500])]
        for size in [field, CGSize(width: 400, height: 460), CGSize(width: 335, height: SaldoLayout.least)] {
            for (blocks, strip) in cases {
                let frames = SaldoLayout.frames(blocks: blocks, strip: strip, in: size, minima: blocks.map { _ in 118 })
                let all: [CGRect] = frames.blocks + frames.strip
                XCTAssertEqual(all.count, blocks.count + strip.count)
                XCTAssertEqual(all.map(\.maxY).max() ?? 0, size.height, accuracy: 0.5)
                XCTAssertEqual(frames.blocks.last?.maxX ?? 0, size.width, accuracy: 0.5)
                if !strip.isEmpty { XCTAssertEqual(frames.strip.last?.maxX ?? 0, size.width, accuracy: 0.5) }
                for (i, rect) in all.enumerated() {
                    XCTAssertGreaterThanOrEqual(rect.width, SaldoLayout.touch)
                    XCTAssertGreaterThanOrEqual(rect.height, SaldoLayout.touch)
                    for other in all.dropFirst(i + 1) { XCTAssertFalse(rect.intersects(other)) }
                }
                for block in frames.blocks { XCTAssertGreaterThanOrEqual(block.width, 118) }
            }
        }
    }

    func testBiggerAreaGetsTheBiggerBlock() {
        let widths = SaldoLayout.widths([3_000, 2_000], length: 335, minima: [118, 118])
        XCTAssertGreaterThan(widths[0], widths[1])
        XCTAssertEqual(widths[0] / 331, 0.6, accuracy: 0.01)
    }

    func testTilesStayInsideAndVisible() {
        for count in 0...9 {
            for size in [CGSize(width: 118, height: 240), CGSize(width: 335, height: 292), CGSize(width: 167, height: 120)] {
                let tiles = SaldoLayout.blockTiles(count, in: size)
                XCTAssertLessThanOrEqual(tiles.count, count)
                XCTAssertEqual(tiles.isEmpty, count == 0)
                for tile in tiles {
                    XCTAssertLessThanOrEqual(tile.maxX, size.width + 0.5)
                    XCTAssertLessThanOrEqual(tile.maxY, size.height + 0.5)
                    XCTAssertGreaterThanOrEqual(min(tile.width, tile.height), SaldoLayout.touch)
                }
            }
            for width in [44, 120, 335] as [CGFloat] {
                let tiles = SaldoLayout.stripTiles(count, in: CGSize(width: width, height: 44))
                XCTAssertLessThanOrEqual(tiles.count, min(7, count))
                XCTAssertEqual(tiles.isEmpty, count == 0)
                if let last = tiles.last { XCTAssertEqual(last.maxX, width, accuracy: 0.5) }
            }
        }
    }

    /// Passt alles, steht „Unscharf“ mit auf der Seite. Sonst enden die großen Videos am Rand, und keine Zeile steht halb da.
    func testFieldTakesTheRoomThatIsLeft() {
        let tall = SaldoLayout.height(page: 679, head: 141, after: 120, tail: 57, width: 380)
        XCTAssertLessThanOrEqual(141 + tall + 120 + 57 + 16, 679)
        XCTAssertGreaterThanOrEqual(tall, SaldoLayout.least)
        let short = SaldoLayout.height(page: 516, head: 107, after: 105, tail: 51, width: 335)
        XCTAssertEqual(107 + short + 105, 514)
        XCTAssertEqual(SaldoLayout.height(page: 0, head: 0, after: 0, tail: 0, width: 335), SaldoLayout.least)
        XCTAssertEqual(SaldoLayout.height(page: 300, head: 200, after: 200, tail: 0, width: 335), SaldoLayout.least, "dann rollt die Seite")
    }

    /// Zeichen: bleibt und geht nur in echten Gruppen, Papierkorb bei Abgelaufenem, nichts bei dem, was man selbst wählt.
    func testSignsSayWhatHappens() {
        let report = DemoLibrary.report()
        for area in [AreaKind.series, .duplicates] {
            let parts = SaldoPictures.block(area, report)
            XCTAssertTrue(parts.first?.sign == .stays)
            XCTAssertGreaterThan(parts.count, 1)
            XCTAssertTrue(parts.dropFirst().allSatisfy { $0.sign == .goes })
        }
        XCTAssertTrue(SaldoPictures.block(.expired, report).allSatisfy { $0.sign == .goes })
        XCTAssertTrue(SaldoPictures.block(.oldScreenshots, report).allSatisfy { $0.sign == nil })
        XCTAssertTrue(SaldoPictures.strip(.expired, report).allSatisfy { $0.sign == nil })
        let away = Set(report.proposal(.duplicates).map(\.id))
        for part in SaldoPictures.block(.duplicates, report) where part.sign == .goes { XCTAssertTrue(away.contains(part.id)) }
    }

    /// Sind die größten Gruppen verschont, zeigt das Feld die nächste.
    func testSparedCopiesNeverLookLikeTheyGo() {
        var report = LibraryReport()
        report.duplicates = (0..<25).map { DuplicateGroup(items: [item("o\($0)"), item("k\($0)")]) }
        report.spared = Set((0..<24).map { "k\($0)" })
        XCTAssertEqual(SaldoPictures.block(.duplicates, report).map(\.id), ["o24", "k24"])
    }

    /// In jeder Gruppe bleibt genau das Bild, das die App vorschlägt, und mindestens eines kann gehen.
    func testGroupsShowTheProposal() {
        let report = DemoLibrary.report()
        let series = PictureGroup.all(.series, report, most: 3)
        XCTAssertEqual(series.count, 3)
        for (group, source) in zip(series, report.series) {
            XCTAssertEqual(group.stays.id, source.members[source.keepIndex].id)
            XCTAssertFalse(group.goes.contains { $0.id == group.stays.id })
            XCTAssertFalse(group.goes.isEmpty)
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
        XCTAssertTrue(SaldoPlan.areas(report).isEmpty)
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
}
