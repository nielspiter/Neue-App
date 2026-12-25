import XCTest
@testable import Lichtung

/// „Fläche ist Speicherplatz“ (25.12.2026): Rechnung zum Feld, gerundete Beträge, Strichleiste.
final class FeldTests: XCTestCase {
    private let size = CGSize(width: 353, height: 266)

    private func area(_ rects: [CGRect]) -> CGFloat { rects.reduce(0) { $0 + ($1.width + SpaceLayout.gap) * ($1.height + SpaceLayout.gap) } }

    /// Kein Rechteck ragt hinaus, keine zwei überlappen, zusammen füllen sie das Feld.
    private func check(_ rects: [CGRect], in size: CGSize, _ message: String, line: UInt = #line) {
        let whole = (size.width + SpaceLayout.gap) * (size.height + SpaceLayout.gap)
        XCTAssertEqual(area(rects), whole, accuracy: whole * 0.001, message, line: line)
        for (i, r) in rects.enumerated() {
            XCTAssertTrue(CGRect(origin: .zero, size: size).insetBy(dx: -0.01, dy: -0.01).contains(r), message, line: line)
            for other in rects.dropFirst(i + 1) {
                let cut = r.intersection(other)
                XCTAssertTrue(cut.isNull || cut.width < 0.01 || cut.height < 0.01, message, line: line)
            }
        }
    }

    func testAreasForAnyNumber() {
        XCTAssertTrue(SpaceLayout.areas([], in: size).isEmpty)
        XCTAssertEqual(SpaceLayout.areas([5], in: size), [CGRect(origin: .zero, size: size)])
        for bytes: [Int64] in [[5], [5, 3], [9, 5, 2], [1054, 1008, 361, 11], [1000, 1, 1, 1]] {
            let rects = SpaceLayout.areas(bytes, in: size)
            XCTAssertEqual(rects.count, bytes.count)
            check(rects, in: size, "\(bytes)")
        }
    }

    /// Ohne Mindestmaß stimmen die Flächen in Megabyte.
    func testAreasMatchBytes() {
        let rects = SpaceLayout.areas([1054, 1008], in: size)
        XCTAssertEqual((rects[0].width + 3) / (rects[1].width + 3), 1054.0 / 1008.0, accuracy: 0.001)
        XCTAssertGreaterThan(rects[0].width, rects[1].width)
    }

    /// Sehr Kleines bleibt sichtbar und antippbar.
    func testSmallAreasKeepTheirMinimum() {
        let rects = SpaceLayout.areas([1054, 1008, 361, 11], in: size)
        XCTAssertGreaterThanOrEqual(rects[3].width, SpaceLayout.minStrip - SpaceLayout.gap - 0.01)
        XCTAssertGreaterThanOrEqual(rects[3].height, SpaceLayout.minStripHeight - SpaceLayout.gap - 0.01)
        XCTAssertEqual(rects[2].minY, rects[3].minY, accuracy: 0.01)
    }

    func testTilesFillTheirArea() {
        let rect = CGRect(x: 10, y: 20, width: 170, height: 210)
        for count in 1...4 {
            let tiles = SpaceLayout.tiles(count, in: rect)
            XCTAssertEqual(tiles.count, count)
            check(tiles.map { $0.offsetBy(dx: -10, dy: -20) }, in: rect.size, "\(count)")
        }
        XCTAssertTrue(SpaceLayout.tiles(0, in: rect).isEmpty)
    }

    /// Mit Beschriftung sind die Blöcke weiter auseinander, füllen aber dieselbe Breite.
    func testBlocksWithWiderGap() {
        let rects = SpaceLayout.areas([1054, 1008, 361, 11], in: size, gap: 12)
        XCTAssertEqual(rects[1].minX - rects[0].maxX, 12, accuracy: 0.01)
        XCTAssertEqual(rects[2].minY - rects[0].maxY, 12, accuracy: 0.01)
        XCTAssertEqual(rects[1].maxX, size.width, accuracy: 0.01)
        XCTAssertEqual(rects[3].maxX, size.width, accuracy: 0.01)
        XCTAssertEqual(rects[3].maxY, size.height, accuracy: 0.01)
        // Der Name „Abgelaufen“ passt unter den kleinsten Block.
        XCTAssertGreaterThanOrEqual(rects[3].width, 96)
        // Wenige große Bilder statt vieler kleiner.
        XCTAssertLessThanOrEqual(rects.map { SpaceLayout.tileCount(in: $0) }.reduce(0, +), 8)
    }

    /// Das Motiv bleibt im Ausschnitt, und am Rand entsteht nie eine Lücke.
    func testCropKeepsTheSubject() {
        let frame = CGSize(width: 170, height: 68), dog = CGSize(width: 685, height: 900)
        for focus in [CGPoint(x: 0.5, y: 0), CGPoint(x: 0.5, y: 0.15), PhotoCrop.center, CGPoint(x: 1, y: 1)] {
            let place = PhotoCrop.place(dog, in: frame, focus: focus)
            XCTAssertTrue(place.insetBy(dx: -0.01, dy: -0.01).contains(CGRect(origin: .zero, size: frame)))
            XCTAssertEqual(place.width / place.height, 685.0 / 900.0, accuracy: 0.001)
        }
        let head = PhotoCrop.place(dog, in: frame, focus: CGPoint(x: 0.5, y: 0.15))
        let y = head.minY + head.height * 0.15
        XCTAssertTrue((0...frame.height).contains(y), "Der Kopf ist zu sehen")
        XCTAssertTrue(PhotoCrop.cutsMuch(dog, in: frame))
        XCTAssertFalse(PhotoCrop.cutsMuch(CGSize(width: 340, height: 136), in: frame))
        XCTAssertEqual(PhotoCrop.place(.zero, in: frame, focus: PhotoCrop.center), CGRect(origin: .zero, size: frame))
    }

    /// Anteil als Striche: gerundet, aber nie leer oder voll, wenn er es nicht ist.
    func testShareAsStrokes() {
        func blue(_ part: Int, _ whole: Int) -> Int { PassMark.share(part, of: whole).filter { $0 == .goes }.count }
        XCTAssertEqual(PassMark.share(112, of: 386).count, 100)
        XCTAssertEqual(blue(112, 386), 29)
        XCTAssertEqual(blue(1, 5000), 1)
        XCTAssertEqual(blue(4999, 5000), 99)
        XCTAssertEqual(blue(0, 150), 0)
        XCTAssertEqual(blue(150, 150), 100)
        XCTAssertEqual(PassMark.share(1, of: 1), [.goes])
        XCTAssertTrue(PassMark.share(0, of: 0).isEmpty)
    }

    /// „Gelöscht“: Die Beträge an den Flächen ergeben zusammen „Kann noch weg“.
    @MainActor
    func testBalanceCaptions() {
        let result = DeletionResult(bytes: 1_054_000_000, count: 106, area: .series, date: .now, areas: [
            DeletionResult.Area(kind: .series, freed: 1_054_000_000, remaining: 0),
            DeletionResult.Area(kind: .duplicates, freed: 0, remaining: 1_008_000_000)
        ])
        let captions = BalanceView.captions(result, report: nil)
        XCTAssertEqual(captions["series"]?.value, T("balance.title"))
        XCTAssertEqual(captions["duplicates"]?.value, Fmt.bytes(1_008_000_000))
        XCTAssertEqual(captions["duplicates"]?.title, AreaKind.duplicates.title)
    }

    func testVideoField() {
        let bytes: [Int64] = [1840, 1210, 890, 760, 720, 640, 410, 330, 310]
        let field = SpaceLayout.videos(bytes, width: 353)
        XCTAssertEqual(field.tiles.count, 9)
        check(field.tiles, in: CGSize(width: 353, height: field.height), "Videos")
        // Nach Größe geordnet: Das größte Video hat die größte Fläche.
        let first = field.tiles[0].width * field.tiles[0].height
        for tile in field.tiles.dropFirst() { XCTAssertGreaterThanOrEqual(first + 1, tile.width * tile.height) }
        XCTAssertTrue(SpaceLayout.videos([], width: 353).tiles.isEmpty)
        XCTAssertEqual(SpaceLayout.videos([5], width: 353).tiles.count, 1)
    }

    func testChunks() {
        XCTAssertTrue(SpaceLayout.chunks([Int]()).isEmpty)
        XCTAssertEqual(SpaceLayout.chunks(Array(0..<12)).map(\.count), [12])
        XCTAssertEqual(SpaceLayout.chunks(Array(0..<20)).map(\.count), [9, 9, 2])
        XCTAssertEqual(SpaceLayout.chunks(Array(0..<20)).flatMap { $0 }, Array(0..<20))
    }

    func testMonths() throws {
        let size = CGSize(width: 353, height: 148)
        let field = SpaceLayout.months([2200, 1900, 1720], current: 280, in: size)
        XCTAssertEqual(field.past.count, 3)
        let now = try XCTUnwrap(field.current)
        XCTAssertEqual(now.maxY, 148, accuracy: 0.01)
        XCTAssertEqual(now.minX, field.past[2].minX, accuracy: 0.01)
        XCTAssertLessThanOrEqual(field.past[2].maxY + SpaceLayout.gap, now.minY + 0.01)
        XCTAssertNil(SpaceLayout.months([5], current: 0, in: size).current)
        XCTAssertTrue(SpaceLayout.months([], current: 0, in: size).past.isEmpty)
        XCTAssertEqual(SpaceLayout.months([], current: 7, in: size).current?.size, size)
        XCTAssertEqual(SpaceLayout.months([1, 2, 3, 4, 5], current: 6, in: size).past.count, 5)
    }

    /// Strichleiste: Zusammengefasst heißt offen, solange eines offen ist, und blau, sobald eines geht.
    func testStrokes() {
        XCTAssertEqual(PassMark.strokes([.stays, .goes, .open], limit: 10), [.stays, .goes, .open])
        XCTAssertEqual(PassMark.strokes([.stays, .goes, .open, .goes, .stays, .stays], limit: 3), [.goes, .open, .stays])
        XCTAssertEqual(PassMark.strokes(Array(repeating: .stays, count: 1000), limit: 117).count, 117)
        XCTAssertTrue(PassMark.strokes([], limit: 5).isEmpty)
    }

    // MARK: Zahlen

    /// Zusammengezählt ergeben die Zeilen immer die gerundete Summe.
    func testAlignedRowsAddUp() {
        for rows: [Int64] in [[1_054_000_000, 1_004_000_000, 364_000_000, 14_000_000], [55_500_000, 44_500_000, 10_500_000], [1_005_000_000, 5_000_000]] {
            let fitted = ByteFormat.aligned(rows)
            let unit: Int64 = rows.reduce(0, +) >= 1_000_000_000 ? 10_000_000 : 1_000_000
            func rounded(_ v: Int64) -> Int64 { (v + unit / 2) / unit }
            XCTAssertEqual(fitted.map(rounded).reduce(0, +), rounded(rows.reduce(0, +)), "\(rows)")
            XCTAssertEqual(Array(fitted.dropFirst()), Array(rows.dropFirst()), "nur die größte Zeile gleicht aus")
        }
        XCTAssertEqual(ByteFormat.aligned([]), [])
        XCTAssertEqual(ByteFormat.aligned([3_000_000]), [3_000_000])
    }

    /// Die Beispieldaten sagen auf jeder Seite dasselbe.
    @MainActor
    func testDemoNumbersFit() {
        let de = Locale(identifier: "de_DE")
        func text(_ bytes: Int64) -> String { ByteFormat.string(bytes, locale: de).replacingOccurrences(of: "\u{00A0}", with: " ") }
        let r = DemoLibrary.report()
        XCTAssertEqual(text(r.proposedBytes), "2,43 GB")
        XCTAssertEqual(text(r.bytes(.series)), "1,05 GB")
        XCTAssertEqual(text(r.bytes(.duplicates)), "1,01 GB")
        XCTAssertEqual(text(r.bytes(.oldScreenshots)), "361 MB")
        XCTAssertEqual(text(r.bytes(.expired)), "11 MB")
        XCTAssertEqual(text(r.bytes(.videos)), "7,11 GB")
        XCTAssertEqual(r.proposal(.series).count, 106)
        XCTAssertEqual(r.count(.duplicates), 63)
        XCTAssertEqual(r.proposedCount, 386)
        XCTAssertEqual(text(r.proposedBytes - ByteSum(DemoLibrary.deleted(r)).bytes), "1,38 GB")
        let order = r.passOrder
        XCTAssertEqual(text(ByteSum(DemoLibrary.markedPlaces.map { order[$0] }).bytes), "29 MB")
        XCTAssertEqual(text(ByteSum(DemoLibrary.markedAtTheEnd.map { order[$0] }).bytes), "36 MB")
        XCTAssertEqual(text(DemoLibrary.ledger().totalFreed), "6,10 GB")
    }

    /// Duplikate stehen nach dem Umrechnen so, dass oben steht, was am meisten bringt.
    func testCopiesAreSortedBySize() {
        let groups = DemoLibrary.report().applying(Choices()).duplicates
        XCTAssertEqual(groups.count, 21)
        let sizes = groups.map { ByteSum($0.extras).bytes }
        XCTAssertEqual(sizes, sizes.sorted(by: >))
    }
}

/// Serien durchsehen heißt vormerken. Gelöscht wird erst der Stapel, und jede Entscheidung lässt sich zurücknehmen.
@MainActor
final class SerienVormerkenTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "lichtung.tests.vormerken"

    override func setUp() async throws {
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    private func item(_ id: String, favorite: Bool = false) -> LibItem {
        LibItem(id: id, bytes: 1_000_000, date: .now, isVideo: false, duration: 0, pixelWidth: 4032, pixelHeight: 3024, isFavorite: favorite)
    }

    private func store(_ items: [LibItem], best: String, library: FakeLibrary) throws -> LibraryStore {
        let members = items.map {
            SeriesMember(item: $0, metrics: ShotMetrics(sharpness: $0.id == best ? 1000 : 300, faceQuality: nil, eyesOpen: 0, faces: 0, brightness: 0.5))
        }
        var r = LibraryReport()
        r.series = [try XCTUnwrap(PhotoSeries.make(id: "s", members: members))]
        r.items = items
        let store = LibraryStore(demo: false, library: library, defaults: defaults, cancelReminder: {})
        store.report = r
        return store
    }

    func testMarkingDeletesNothingAndCanBeUndone() throws {
        let library = FakeLibrary(["a", "b", "c"])
        let store = try store([item("a"), item("b"), item("c")], best: "b", library: library)
        store.markSeries(try XCTUnwrap(store.report?.series.first))
        XCTAssertEqual(store.choices.trashIDs, ["a", "c"])
        XCTAssertEqual(store.trashItems().map(\.id), ["a", "c"])
        XCTAssertTrue(library.deleteCalls.isEmpty)
        XCTAssertTrue(store.report?.series.isEmpty ?? false, "Durchgesehen, steht nicht mehr in der Liste")
        XCTAssertEqual(store.report?.proposedBytes, 0, "Vorgemerktes zählt nicht mehr zur großen Zahl")
        store.undoPass()
        XCTAssertTrue(store.choices.trash.isEmpty)
        XCTAssertTrue(store.trashItems().isEmpty)
        XCTAssertEqual(store.report?.series.count, 1)
    }

    /// Favoriten kommen auch auf diesem Weg nie auf den Stapel.
    func testFavoritesAreNeverMarked() throws {
        let library = FakeLibrary(["a", "b", "c"], favorites: ["a"])
        let store = try store([item("a", favorite: true), item("b"), item("c")], best: "b", library: library)
        store.markSeries(try XCTUnwrap(store.report?.series.first))
        XCTAssertFalse(store.choices.trashIDs.contains("a"))
    }

    /// Verschwindet das bleibende Bild außerhalb der App, löscht der Stapel nicht still das letzte Bild der Serie.
    func testStackKeepsProtectingTheLastPhoto() async throws {
        let library = FakeLibrary(["a", "b", "c"])
        let store = try store([item("a"), item("b"), item("c")], best: "b", library: library)
        store.markSeries(try XCTUnwrap(store.report?.series.first))
        library.photos["b"] = nil
        let done = await store.delete(store.trashItems(), area: nil, premium: true)
        XCTAssertFalse(done)
        XCTAssertTrue(library.deleteCalls.isEmpty)
        XCTAssertEqual(Set(library.photos.keys), ["a", "c"])
    }

    /// „Doch behalten“ im Stapel nimmt genau dieses eine Bild heraus.
    func testKeepFromStack() async throws {
        let library = FakeLibrary(["a", "b", "c"])
        let store = try store([item("a"), item("b"), item("c")], best: "b", library: library)
        store.markSeries(try XCTUnwrap(store.report?.series.first))
        store.keep("a")
        XCTAssertEqual(store.trashItems().map(\.id), ["c"])
        let done = await store.delete(store.trashItems(), area: nil, premium: true)
        XCTAssertTrue(done)
        XCTAssertEqual(Set(library.photos.keys), ["a", "b"])
        XCTAssertEqual(store.lastDeletion?.kept.map(\.id), ["b"], "Das beste Bild der Serie bleibt")
    }
}
