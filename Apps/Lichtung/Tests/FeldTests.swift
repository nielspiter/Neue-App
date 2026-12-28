import XCTest
@testable import Lichtung

/// „Fläche ist Speicherplatz“ (25.12.2026): Rechnung zum Feld, gerundete Beträge, Strichband.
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

    /// Strichband: ein Strich je Bild, nach Bereichen getrennt, nichts ragt hinaus oder überlappt.
    func testBandHasOneStrokePerPhoto() {
        let size = CGSize(width: 353, height: 44)
        let counts = [106, 63, 212, 5]
        let band = SpaceLayout.band(counts.map { Array(repeating: PassMark.goes, count: $0) }, in: size, rows: 4)
        XCTAssertEqual(band.strokes.count, 386)
        XCTAssertEqual(band.slots.count, 4)
        for slot in band.slots { XCTAssertGreaterThanOrEqual(slot.width, 43.99, "gut zu sehen") }
        for (a, b) in zip(band.slots, band.slots.dropFirst()) { XCTAssertLessThan(a.maxX, b.minX) }
        var first = 0
        for (count, slot) in zip(counts, band.slots) {
            for stroke in band.strokes[first..<(first + count)] { XCTAssertTrue(slot.insetBy(dx: -0.01, dy: -0.01).contains(stroke.rect)) }
            first += count
        }
        XCTAssertEqual(band.strokes.map(\.rect.maxX).max() ?? 0, 353, accuracy: 0.01, "schließt rechts bündig ab")
        XCTAssertEqual(band.strokes[1].rect.minX, band.strokes[0].rect.minX, accuracy: 0.01, "erst nach unten, dann nach rechts")
    }

    /// Sehr viele Bilder: Ein Strich steht für mehrere, in jedem Bereich für gleich viele. Sehr kleine Flächen stürzen nicht ab.
    func testBandGroupsManyPhotosEvenly() {
        let size = CGSize(width: 353, height: 44)
        let band = SpaceLayout.band([8000, 4000].map { Array(repeating: PassMark.goes, count: $0) }, in: size, rows: 4)
        XCTAssertLessThan(band.strokes.count, 700)
        let left = band.strokes.filter { $0.rect.minX < band.slots[1].minX - 1 }.count
        XCTAssertEqual(Double(left) / Double(band.strokes.count - left), 2, accuracy: 0.05)
        for stroke in band.strokes { XCTAssertTrue(CGRect(origin: .zero, size: size).insetBy(dx: -0.01, dy: -0.01).contains(stroke.rect)) }
        XCTAssertTrue(SpaceLayout.band([], in: size).strokes.isEmpty)
        XCTAssertTrue(SpaceLayout.band([[]], in: size).strokes.isEmpty)
        XCTAssertTrue(SpaceLayout.band([[.goes]], in: .zero).strokes.isEmpty)
        XCTAssertFalse(SpaceLayout.band([Array(repeating: .goes, count: 500)], in: CGSize(width: 1, height: 10)).strokes.isEmpty)
        // Wenige Bilder stehen beisammen statt über die ganze Breite verstreut.
        XCTAssertLessThan(SpaceLayout.band([[.stays, .goes, .goes]], in: size).strokes[2].rect.maxX, 30)
    }

    /// Start und Strichband zählen dieselben Bilder, jedes einmal.
    func testBandCountsMatchTheBigNumber() {
        let report = DemoLibrary.report()
        XCTAssertEqual(LibraryReport.counted.map { report.photos($0).count }, [5, 106, 63, 212])
        XCTAssertEqual(LibraryReport.counted.reduce(0) { $0 + report.photos($1).count }, report.proposedCount)
    }

    /// „Gelöscht“: Jedes gelöschte Bild zählt einmal, sein Bereich im Balken wird grau, und der Platz heißt nie schon frei.
    @MainActor
    func testBarAfterDeleting() {
        let report = DemoLibrary.report(), items = DemoLibrary.deleted(report)
        var after = report
        after.remove(Set(items.map(\.id)))
        let result = DeletionResult(bytes: ByteSum(items).bytes, count: items.count, area: .series, date: .now,
                                    areas: LibraryStore.areas(for: items, before: report, after: after))
        XCTAssertEqual(result.areas.reduce(0) { $0 + $1.freedCount }, 106)
        XCTAssertEqual(result.areas.reduce(0) { $0 + $1.remainingCount }, 280)
        // Derselbe Balken wie auf dem Start: gleiche Abschnitte nach Speicherplatz, der gelöschte Bereich ganz grau, die anderen gar nicht.
        let bytes = result.areas.map(\.total)
        XCTAssertEqual(bytes, StartView.rows(report).map { report.bytes($0) })
        let gone = SpaceLayout.goneShares(bytes, freed: result.areas.map(\.freed))
        XCTAssertEqual(gone, result.areas.map { $0.kind == .series ? 1 : 0 })
        XCTAssertEqual(result.headline, TCount("gone.photos", 106))
        XCTAssertEqual(result.freeLine, T("balance.helpLine", Fmt.bytes(result.bytes)))
        XCTAssertEqual(DeletionResult(bytes: 1, count: 1, area: nil, date: .now).headline, T("gone.mixed.one"))
    }

    /// Teilweise gelöscht: nach Speicherplatz geteilt, und beides bleibt zu sehen.
    func testGoneSharesFollowBytes() {
        let shares = SpaceLayout.goneShares([400, 200, 30], freed: [100, 1, 30])
        XCTAssertEqual(shares[0], 0.25, accuracy: 0.001)
        XCTAssertEqual(shares[1], 0.1, accuracy: 0.001, "wenig Gelöschtes bleibt zu sehen")
        XCTAssertEqual(shares[2], 1, accuracy: 0.001)
        XCTAssertEqual(SpaceLayout.goneShares([1000], freed: [999])[0], 0.9, accuracy: 0.001, "ein kleiner Rest bleibt zu sehen")
        XCTAssertEqual(SpaceLayout.goneShares([10, 5], freed: []), [0, 0])
        XCTAssertEqual(SpaceLayout.goneShares([0, 5], freed: [5, 0]), [0, 0])
    }

    /// In jeder Serie bleibt mindestens ein Strich schwarz: das beste Bild.
    func testSeriesStrokes() {
        for s in DemoLibrary.report().series {
            XCTAssertEqual(s.strokes.count, s.members.count)
            XCTAssertEqual(s.strokes[s.keepIndex], .stays)
            XCTAssertEqual(s.strokes.filter { $0 == .goes }.count, s.deletable().count)
        }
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

    /// Balken je Monat: Die Längen verhalten sich wie die Beträge (280 MB zu 1,72 GB), der größte füllt die Breite.
    func testMonthsKeepTheirRatio() {
        let bars = SpaceLayout.lengths([2200, 1900, 1720, 280], width: 220)
        XCTAssertEqual(bars.count, 4)
        XCTAssertEqual(bars[0], 220, accuracy: 0.01)
        XCTAssertEqual(bars[3] / bars[2], 280.0 / 1720.0, accuracy: 0.001)
        XCTAssertEqual(bars[1] / bars[0], 1900.0 / 2200.0, accuracy: 0.001)
        XCTAssertEqual(SpaceLayout.lengths([1_000_000, 1], width: 220)[1], 3, "Sehr wenig bleibt sichtbar")
        XCTAssertEqual(SpaceLayout.lengths([5, 0], width: 220), [220, 0])
        XCTAssertEqual(SpaceLayout.lengths([0, 0], width: 220), [0, 0])
        XCTAssertTrue(SpaceLayout.lengths([], width: 220).isEmpty)
    }

    /// Balken der großen Zahl: Breite ist Speicherplatz, nicht Bilderzahl; auch der kleinste Bereich ist zu sehen.
    @MainActor
    func testSpaceBandFollowsBytes() {
        let r = DemoLibrary.report()
        let bytes = StartView.rows(r).map { r.bytes($0) }
        let parts = SpaceLayout.segments(bytes, width: 353)
        XCTAssertEqual(parts.count, 4)
        XCTAssertEqual(parts[0].start, 0, accuracy: 0.01)
        XCTAssertEqual(parts[3].end, 353, accuracy: 0.01, "schließt rechts bündig ab")
        XCTAssertEqual(parts[3].width, 12, accuracy: 0.01, "11 MB: das Mindestmaß")
        for i in 0..<3 { XCTAssertEqual(parts[i + 1].start - parts[i].end, 2, accuracy: 0.01) }
        // Die übrigen teilen sich den Rest genau nach Größe, jede samt ihrer Lücke.
        let ratio = Double(bytes[0]) / Double(bytes[2])
        XCTAssertEqual(Double((parts[0].width + 2) / (parts[2].width + 2)), ratio, accuracy: 0.01)
        XCTAssertGreaterThan(parts[1].width, parts[2].width, "63 Kopien belegen mehr als 212 Screenshots")
        XCTAssertEqual(SpaceLayout.segments([5], width: 353), [SpaceLayout.Segment(start: 0, width: 353)])
        XCTAssertTrue(SpaceLayout.segments([], width: 353).isEmpty)
        XCTAssertEqual(SpaceLayout.segments([5, 3], width: 0).map(\.width), [0, 0])
        for part in SpaceLayout.segments([1, 1, 1], width: 5) { XCTAssertGreaterThanOrEqual(part.width, 0) }
    }

    /// Unter dem nächsten Schritt steht jeder andere gezählte Bereich einmal, der größte oben. Videos haben ihren eigenen Block.
    @MainActor
    func testStartRowsBySize() {
        let r = DemoLibrary.report()
        XCTAssertEqual(StartView.others(r, next: .series), [.duplicates, .oldScreenshots, .expired])
        XCTAssertEqual(StartView.others(r, next: .videos), [.series, .duplicates, .oldScreenshots, .expired])
        XCTAssertTrue(StartView.others(LibraryReport(), next: nil).isEmpty)
        // Die Bildfläche zeigt das Bild, das bleibt, und zwei, die gehen.
        XCTAssertEqual(NextPicture.parts(.series, r).map(\.sign), [.stays, .goes, .goes])
        XCTAssertEqual(NextPicture.parts(.videos, r).count, 3)
        XCTAssertTrue(NextPicture.parts(.series, LibraryReport()).isEmpty)
    }

    /// Im Band gewählt: Bildfläche und Hauptknopf folgen; ein leerer Bereich fällt auf den Vorschlag zurück.
    @MainActor
    func testPickedGroupLeads() {
        let r = DemoLibrary.report()
        XCTAssertEqual(StartView.primary(r, goal: "series", picked: .duplicates)?.area, .duplicates)
        XCTAssertEqual(StartView.primary(LibraryReport(), picked: .duplicates)?.area, nil)
        let parts = StartView.bandParts(r)
        XCTAssertEqual(parts.map(\.area), [.series, .duplicates, .oldScreenshots, .expired])
        XCTAssertEqual(parts.map(\.count), [106, 63, 212, 5])
        XCTAssertEqual(parts.map(\.bytes), parts.map { r.bytes($0.area) })
    }

    /// Tippflächen: gleiche Breite insgesamt, der schmale Abschnitt wird größer, die Mitte jedes Abschnitts trifft ihn selbst.
    func testTouchWidths() {
        let drawn: [CGFloat] = [147, 143, 50, 13]
        let touch = SpaceLayout.touchWidths(drawn)
        XCTAssertEqual(touch.reduce(0, +), 353, accuracy: 0.01)
        XCTAssertGreaterThanOrEqual(touch[3], 32)
        var a: CGFloat = 0, b: CGFloat = 0
        for (d, t) in zip(drawn, touch) {
            let middle = a + d / 2
            XCTAssertGreaterThan(middle, b)
            XCTAssertLessThan(middle, b + t)
            a += d
            b += t
        }
        XCTAssertEqual(SpaceLayout.touchWidths([]), [])
        XCTAssertEqual(SpaceLayout.touchWidths([353]), [353])
    }

    /// Die Tippflächen beginnen mit ihrer Fläche und füllen zusammen die ganze Breite.
    func testSlotWidthsFillTheBar() {
        let parts = SpaceLayout.segments([1054, 1008, 361, 11], width: 353)
        let slots = SpaceLayout.slotWidths(parts)
        XCTAssertEqual(slots.reduce(0, +), 353, accuracy: 0.01)
        XCTAssertEqual(slots[0], parts[1].start, accuracy: 0.01)
        XCTAssertEqual(slots[3], parts[3].width, accuracy: 0.01)
        XCTAssertTrue(SpaceLayout.slotWidths([]).isEmpty)
    }

    func testLines() {
        XCTAssertEqual(SpaceLayout.lines([1, 2, 3, 4, 5], of: 3), [[1, 2, 3], [4, 5]])
        XCTAssertTrue(SpaceLayout.lines([Int](), of: 5).isEmpty)
        XCTAssertTrue(SpaceLayout.lines([1], of: 0).isEmpty)
    }

    /// Leerer Start: volle Reihen eigener Fotos, nichts Vorgemerktes, kein Motiv doppelt.
    @MainActor
    func testEmptyStartShowsKeptPhotos() {
        let r = DemoLibrary.empty()
        let shown = StartView.newest(r, without: [])
        XCTAssertEqual(shown.count, 12)
        XCTAssertEqual(Set(shown.compactMap { $0.demo?.palette }).count, 12)
        let first = r.items[0].id
        XCTAssertFalse(StartView.newest(r, without: [first]).contains { $0.id == first })
        XCTAssertTrue(StartView.newest(LibraryReport(), without: []).isEmpty)
    }

    /// Was in den Beispielen „Abholcode“ heißt, hat auch einen.
    func testDemoPickupCodesAreReal() {
        let pickups = DemoLibrary.report().expired.filter { $0.kind == .parcelCode }
        XCTAssertEqual(pickups.count, 3)
        XCTAssertTrue(pickups.contains { $0.item.demo?.head == "SENDUNG 7731" })
    }

    /// Strichleiste: Zusammengefasst heißt offen, solange eines offen ist, und rot, sobald eines geht.
    func testStrokes() {
        XCTAssertEqual(PassMark.strokes([.stays, .goes, .open], limit: 10), [.stays, .goes, .open])
        XCTAssertEqual(PassMark.strokes([.stays, .goes, .open, .goes, .stays, .stays], limit: 3), [.goes, .open, .stays])
        XCTAssertEqual(PassMark.strokes(Array(repeating: .stays, count: 1000), limit: 117).count, 117)
        XCTAssertTrue(PassMark.strokes([], limit: 5).isEmpty)
        XCTAssertEqual(PassMark.strokes([.stays, .stays, .stays, .goes], limit: 2), [.stays, .goes])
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
        let store = LibraryStore(demo: false, library: library, defaults: defaults, cancelReminder: {}, folder: ownFolder)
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
