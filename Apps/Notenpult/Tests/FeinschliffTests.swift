import SwiftUI
import UIKit
import XCTest
@testable import Notenpult

// MARK: - K1, K2, K3

@MainActor
final class EditedPieceTests: XCTestCase {
    private func piece() -> Piece {
        var piece = Piece.manual(title: "Test", bars: 32, timeSignature: "4/4", target: 80)
        piece.isStraight = true
        for i in piece.sections.indices { piece.sections[i].area = PhotoArea(pageIndex: 0, top: 0.1 + 0.2 * Double(i), bottom: 0.28 + 0.2 * Double(i)) }
        return piece
    }

    /// K1: Abschnitte 1–7 und 8–15 statt 1–8 und 9–16: Der Ausschnitt zeigt weiter die alten acht Takte und läuft darum nicht mit.
    func testMovedSectionDoesNotFollowUntilItIsMarkedAgain() throws {
        var moved = self.piece()
        moved.setEnd(moved.sections[0].id, bar: 7)
        moved.setEnd(moved.sections[1].id, bar: 15)
        XCTAssertEqual(moved.sections[1].bars, 8, "Die Zahl der Takte verrät nichts")
        let read = [SheetStaves(systems: [0...1], left: 0, right: 1, lines: [StaffLine(pitch: 0.01, left: 0, right: 1, bars: (1..<8).map { Double($0) / 8 }, free: [], ink: [])])]
        XCTAssertNil(SheetStaves.barsToFollow(read, expected: 8, isStraight: moved.isStraight(in: moved.sections[1])))
        XCTAssertNil(moved.isStraight(in: moved.sections[0]))
        XCTAssertEqual(moved.isStraight(in: moved.sections[3]), true, "Die anderen laufen weiter mit")
        XCTAssertEqual(moved.isStraight(in: nil), true, "Das ganze Stück auch")
        let stored = try JSONDecoder().decode(Piece.self, from: JSONEncoder().encode(moved))
        XCTAssertFalse(stored.sections[1].showsItsBars, "bleibt gespeichert")

        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = PieceStore(folder: folder)
        store.add(moved)
        store.setArea(PhotoArea(pageIndex: 0, top: 0.3, bottom: 0.5), pieceID: moved.id, sectionID: moved.sections[1].id)
        let marked = try XCTUnwrap(store.piece(moved.id))
        XCTAssertEqual(SheetStaves.barsToFollow(read, expected: 8, isStraight: marked.isStraight(in: marked.sections[1])), 8, "neu markiert")

        moved.setEnd(moved.sections[0].id, bar: 8)
        moved.setEnd(moved.sections[1].id, bar: 16)
        XCTAssertTrue(moved.sections.allSatisfy(\.showsItsBars), "Alles wie vorher: Es läuft wieder mit")
    }

    func testSplitAndMergedSectionsKnowWhatTheyShow() {
        var piece = self.piece()
        piece.setEnd(piece.sections[0].id, bar: 8)
        XCTAssertTrue(piece.sections.allSatisfy(\.showsItsBars), "Dieselbe Grenze noch einmal ändert nichts")
        piece.mergeWithNext(piece.sections[0].id)
        XCTAssertTrue(piece.sections[0].showsItsBars, "Zwei Ausschnitte zusammen zeigen alle 16 Takte")
        piece.split(piece.sections[0].id, after: 8)
        XCTAssertFalse(piece.sections[0].showsItsBars)
        XCTAssertNil(piece.sections[1].area)
        // Nur die Grenze dazwischen verschoben: Zusammen sind es wieder genau die gezeigten Takte.
        var moved = self.piece()
        moved.setEnd(moved.sections[0].id, bar: 6)
        moved.mergeWithNext(moved.sections[0].id)
        XCTAssertTrue(moved.sections[0].showsItsBars)
        // Die zweite Hälfte hat kein Foto: Der Ausschnitt zeigt nur die ersten acht.
        var half = self.piece()
        half.sections[1].area = nil
        half.mergeWithNext(half.sections[0].id)
        XCTAssertFalse(half.sections[0].showsItsBars)
    }

    /// Eine andere Taktzahl oder eine neue Seite nimmt die Angabe „geht durch“ zurück.
    func testNewBarsAndPagesTakeTheStatementBack() throws {
        var same = self.piece()
        same.setTotalBars(32)
        XCTAssertEqual(same.isStraight, true)
        same.setTotalBars(30)
        XCTAssertNil(same.isStraight)
        var longer = self.piece()
        longer.setEnd(longer.sections[3].id, bar: 34)
        XCTAssertNil(longer.isStraight)
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = PieceStore(folder: folder), piece = self.piece()
        store.add(piece)
        store.addPages([SheetSketch(size: CGSize(width: 600, height: 800), lines: 4, pitch: 6).image], to: piece.id)
        XCTAssertEqual(store.piece(piece.id)?.photoFiles?.count, 1)
        XCTAssertNil(try XCTUnwrap(store.piece(piece.id)).isStraight)
    }

    /// K2: Von Hand geblättert und gedreht: Der erste sichtbare Takt steht auch in der anderen Lage da, und zurück ist es dieselbe Seite.
    func testTurningThePhoneKeepsTheBar() throws {
        let quer = [LandscapeMeasures(size: CGSize(width: 734, height: 372), insets: EdgeInsets(top: 0, leading: 59, bottom: 21, trailing: 59), isSmall: false),
                    LandscapeMeasures(size: CGSize(width: 667, height: 375), insets: EdgeInsets(), isSmall: true)]
        for sketch in [SheetSketch(), SheetSketch(lines: 5, staves: 2, pitch: 10)] {
            let picture = SheetPicture(sketch.image), staves = [picture.staves]
            for (m, size) in zip(quer, [(CGFloat(393), CGFloat(500)), (375, 415)]) {
                let pages = NotePages([(picture.staves, picture.size)], width: size.0, limit: size.1, keepsBars: true), stretches = m.stretches([picture])
                XCTAssertGreaterThan(pages.windows.count, 1)
                XCTAssertGreaterThan(stretches.count, 1)
                func upright(_ place: NotePlace) -> Int { place.index(count: pages.windows.count) { pages.window(ofBar: $0) } }
                func wide(_ place: NotePlace) -> Int { place.index(count: stretches.count) { PracticeLandscape.stretch(ofBar: $0, stretches, staves) } }
                for window in pages.windows.indices {
                    var place = NotePlace()
                    place.show(window, bar: pages.firstBar(ofWindow: window))
                    XCTAssertEqual(upright(place), window)
                    place.turn()
                    let line = try XCTUnwrap(SheetStaves.place(ofBar: place.bar, in: staves)).line
                    XCTAssertTrue(stretches[wide(place)].lines.contains(line), "Takt \(place.bar) ist quer zu sehen")
                    place.turn()
                    XCTAssertTrue(pages.windows[upright(place)].contains { pages.rows[$0].contains(place.bar) })
                    XCTAssertGreaterThanOrEqual(upright(place), window, "nicht wieder vorn")
                }
                for index in stretches.indices {
                    var place = NotePlace()
                    let bar = SheetStaves.firstBar(ofLine: stretches[index].lines.lowerBound, in: staves)
                    place.show(index, bar: bar)
                    place.turn()
                    XCTAssertTrue(pages.windows[upright(place)].contains { pages.rows[$0].contains(bar) }, "Takt \(bar) ist hochkant zu sehen")
                    XCTAssertEqual(wide(place), index)
                }
            }
        }
        XCTAssertEqual(NotePlace().index(count: 0) { _ in nil }, 0)
    }

    /// K3: Quer geht es nach der letzten Stelle vorn weiter, wie hochkant; zurück bleibt es vorn stehen.
    func testLandscapeStartsAgainAfterTheLastLines() {
        let picture = SheetPicture(SheetSketch().image)
        let m = LandscapeMeasures(size: CGSize(width: 667, height: 375), insets: EdgeInsets(), isSmall: true), count = m.stretches([picture]).count
        XCTAssertEqual(PageLine.turned(count - 1, by: 1, count: count), 0)
        XCTAssertEqual(PageLine.turned(0, by: -1, count: count), 0)
        XCTAssertEqual(SheetStaves.firstBar(ofLine: 1, in: [picture.staves]), 0)
        XCTAssertEqual(SheetStaves.firstBar(ofLine: 3, in: [picture.staves]), 8)
        XCTAssertEqual(SheetStaves.firstBar(ofLine: 9, in: [picture.staves, picture.staves]), 32)
    }
}

// MARK: - Die Note berührt nie Text

@MainActor
final class NoteKeepsClearTests: XCTestCase {
    /// Höhe des sicheren Bereichs: vom kleinen iPhone bis zum größten.
    private let phones: [CGFloat] = [647, 716, 728, 759, 763, 778, 814, 860]

    /// Auf jeder Stufe und an jeder Stelle jedes Sprungs bleibt der Hals im Rahmen der Treppe.
    private func check(_ g: LadderGeometry, _ name: String) {
        for step in stride(from: CGFloat(0), through: CGFloat(max(0, g.count - 1)), by: 0.05) {
            XCTAssertGreaterThanOrEqual(g.foot(at: step).y - g.note, -0.01, "\(name), Stufe \(step)")
        }
    }

    func testNoteStaysBelowTheTempo() throws {
        // Unterkante der Ziffern in ihrer Zeile.
        let font = try XCTUnwrap(UIFont(name: NotenpultStyle.face(.light), size: PracticeMeasures.figure))
        let baseline: CGFloat = (PracticeMeasures.row - font.lineHeight) / 2 + font.ascender
        XCTAssertGreaterThanOrEqual(PracticeMeasures.row - baseline, 4, "So viel bleibt mindestens zwischen Zahl und Note")
        for height in phones {
            let m = PracticeMeasures(height: height, isSmall: height < 700)
            for width in [CGFloat(272), 327, 345, 392] {
                for count in [1, 2, 3, 9, 15, 30, 53] {
                    let g = LadderGeometry(count: count, size: CGSize(width: width, height: m.stairs), noteHeight: PracticeMeasures.note)
                    check(g, "\(height), \(count) Stufen")
                    XCTAssertGreaterThanOrEqual(g.note, 26, "Sie bleibt gut zu sehen")
                    if count > 1 { XCTAssertGreaterThan(g.center(0).y - g.center(count - 1).y, 14, "Es bleibt eine Treppe") }
                }
            }
        }
    }

    /// Pult, ohne Noten, größte Schrift (56 hoch, ohne Beschriftung), Begrüßung und Bezahlseite.
    func testEveryLadderKeepsItsNoteInside() {
        for height in stride(from: CGFloat(56), through: 560, by: 4) {
            for note in [CGFloat(34), 46, 50, 52, 58, 64, 70, 96] {
                for labels in [true, false] where labels == false || height >= 74 {
                    for count in [2, 11, 15] { check(LadderGeometry(count: count, size: CGSize(width: 327, height: height), noteHeight: note, hasLabels: labels), "\(height), Note \(note)") }
                }
            }
        }
        XCTAssertGreaterThanOrEqual(Bezahlseite.air, 12, "unter „NotaVolta Plus“")
    }

    /// Taktlinie: Auch am höchsten Punkt des Sprungs bleibt die Note unter dem, was darüber steht.
    func testHoppingNoteStaysInsideItsLine() {
        for (digits, tallest, air) in [(CGFloat(15), CGFloat(96), CGFloat(28)), (24, 96, 40), (20, 150, 34), (20, 104, 46), (20, 180, 46), (24, 180, 46), (26, 84, 46), (15, 160, 28)] {
            for height in stride(from: CGFloat(80), through: 420, by: 10) {
                for count in [1, 2, 3, 4, 6, 9, 12, 16] {
                    for width in [CGFloat(129), 190, 345] {
                        let g = BeatLineGeometry(count: count, size: CGSize(width: width, height: height), thickness: 4, digits: digits, tallest: tallest, air: air)
                        let top = g.foot(BeatMoment(beat: 0, share: 0.9), leap: 0.2).y - g.noteHeight
                        XCTAssertGreaterThanOrEqual(top, -0.01, "\(height) hoch, Zahlen \(digits), \(count) Schläge")
                    }
                }
            }
        }
        // Steht sie nur da, darf sie größer sein.
        let still = BeatLineGeometry(count: 4, size: CGSize(width: 150, height: 62), thickness: 4, digits: 15, tallest: 46, air: 28, hops: false)
        XCTAssertGreaterThanOrEqual(still.foot(nil, leap: 0).y - still.noteHeight, 0)
        XCTAssertGreaterThanOrEqual(still.noteHeight, 28)
    }

    /// Kleines iPhone: drei Reihen und in Worten, dass es vier sind; alle anderen zeigen alle vier.
    func testMissingRowIsNamed() throws {
        let ready = SheetStraightener.prepare([try XCTUnwrap(DemoContent.photo)], piece: DemoContent.etude(now: Date(), practiced: true))
        let picture = SheetPicture(try XCTUnwrap(SectionCrop.crop(ready.photos[0], try XCTUnwrap(ready.piece.sections[1].area))))
        for (width, height) in [(CGFloat(375), CGFloat(647)), (375, 728), (390, 763), (393, 759), (402, 778), (414, 814), (440, 860)] {
            let m = PracticeMeasures(height: height, isSmall: height < 700)
            let pages = NotePages([(picture.staves, picture.size)], width: width, limit: m.limit(title: 34), keepsBars: true)
            XCTAssertEqual(pages.windows.first, height < 700 ? 0..<3 : 0..<4, "\(width) × \(height)")
        }
        XCTAssertEqual(RowsLine.text(0..<3, 4), T("quer.lines", 1, 3, 4))
        XCTAssertEqual(RowsLine.text(3..<4, 4), T("quer.line", 4, 4))
        XCTAssertLessThanOrEqual(TextFit.width(RowsLine.text(27..<29, 40), 15, weight: .regular) + 50, 320 - 2 * NoteRows.margin)
    }
}

// MARK: - Nicht erkannte Noten

@MainActor
final class PlainSheetTests: XCTestCase {
    /// Punkte, die auf keinen Fall fehlen dürfen: Anfang und Ende der Notenlinien jeder Zeile, auf dem Foto.
    private func ends(_ sketch: SheetSketch) -> [CGPoint] {
        let w = sketch.size.width, h = sketch.size.height, step = (h - 200) / CGFloat(sketch.lines), scale: CGFloat = sketch.table ? 0.86 : 1
        let turn = sketch.turn * .pi / 180, deep: CGFloat = CGFloat(sketch.staves - 1) * 10 * sketch.pitch + 4 * sketch.pitch
        return (0..<sketch.lines).flatMap { line -> [CGPoint] in
            let top: CGFloat = 130 + CGFloat(line) * step
            return [CGPoint(x: 90, y: top), CGPoint(x: w - 80, y: top), CGPoint(x: 90, y: top + deep), CGPoint(x: w - 80, y: top + deep)].map { p in
                let x = (p.x - w / 2) * scale, y = (p.y - h / 2) * scale
                return CGPoint(x: x * cos(turn) - y * sin(turn) + w / 2, y: x * sin(turn) + y * cos(turn) + h / 2)
            }
        }
    }

    private func cut(_ image: UIImage) -> SheetCut? { image.cgImage.flatMap { GrayMap($0, width: 1200) }.flatMap { SheetCut($0) } }

    /// Schief, im Schatten, auf dem Tisch, Klavier, eng: Entweder ist die Lage genau erkannt und keine Notenlinie fehlt, oder es bleibt das
    /// ganze Foto.
    func testCutNeverLosesNotes() throws {
        var found = 0
        for turn in [CGFloat(-9), -2, 0, 6] {
            for table in [false, true] {
                for shade in [SheetSketch.Shade.none, .side, .hand] {
                    for (lines, staves, pitch) in [(8, 1, CGFloat(12)), (5, 2, 10), (8, 1, 9)] {
                        let sketch = SheetSketch(lines: lines, staves: staves, pitch: pitch, shade: shade, turn: turn, table: table)
                        guard let cut = self.cut(sketch.image) else { continue }
                        found += 1
                        let name = "\(turn) Grad, Tisch \(table), \(shade), \(staves) Systeme"
                        XCTAssertEqual(cut.angle * 180 / .pi, Double(turn), accuracy: 0.4, name)
                        for point in ends(sketch) { XCTAssertTrue(cut.frame.contains(cut.straight(point)), "\(name): \(point) fehlt") }
                    }
                }
            }
        }
        XCTAssertGreaterThan(found, 12, "Meistens gelingt es")
    }

    /// Das Beispielfoto, wie es ist, im Schatten und verwackelt: Alle acht Notenzeilen bleiben ganz im Bild.
    func testExamplePhotosKeepEveryLine() throws {
        let photo = try XCTUnwrap(DemoContent.photo)
        let read = SheetPicture(photo).staves
        XCTAssertEqual(read.lines.count, 8)
        for kind in ["", "shadow", "blurred"] {
            guard let image = kind.isEmpty ? photo : DemoContent.hardPhoto(kind), let cut = self.cut(image) else { continue }
            for (line, system) in zip(read.lines, read.systems) {
                for x in [line.left, line.right] {
                    // Das Blatt liegt etwas schief: Geprüft wird die Mitte der Zeile, an beiden Enden.
                    let y = (system.lowerBound + system.upperBound) / 2
                    XCTAssertTrue(cut.frame.contains(cut.straight(CGPoint(x: CGFloat(x) * cut.map.width, y: CGFloat(y) * cut.map.height))), "\(kind) \(x) \(y)")
                }
            }
        }
    }

    /// Schief auf dem hellen Tisch: gerade, ohne Tisch, auf dem Grund der App, und es beginnt mit der ersten Zeile des Abschnitts.
    func testTiltedSheetIsStraightAndWithoutTable() throws {
        let photo = try XCTUnwrap(DemoContent.hardPhoto("tilted"))
        let cut = try XCTUnwrap(self.cut(photo))
        XCTAssertEqual(cut.angle * 180 / .pi, 8, accuracy: 0.5)
        XCTAssertLessThanOrEqual(cut.frame.width, 0.8 * cut.map.width, "nie breiter als das Papier")
        let sheet = PlainSheet(photo)
        XCTAssertTrue(sheet.isPrint)
        for (image, isLight) in [(sheet.light, true), (sheet.dark, false)] {
            let map = try XCTUnwrap(GrayMap(try XCTUnwrap(image.cgImage), width: 600))
            for i in [0, map.width - 1, map.width * (map.height - 1), map.width * map.height - 1] {
                if isLight { XCTAssertGreaterThan(map.pixels[i], 245) } else { XCTAssertLessThan(map.pixels[i], 40) }
            }
        }
        // Dieselbe Stelle auf dem schiefen Foto und auf dem geraden Blatt.
        let sketch = SheetSketch(turn: 3), flat = try XCTUnwrap(self.cut(sketch.image)), line = ends(sketch)[8]
        let share = Double((flat.straight(line).y - flat.frame.minY) / flat.frame.height)
        XCTAssertEqual(flat.start(Double(line.y / sketch.size.height)), share, accuracy: 0.01)
    }

    /// Ohne Notenlinien ist nichts sicher: das ganze Foto; dunkel ist es gedämpft.
    func testUnclearPhotoStaysWhole() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let photo = UIGraphicsImageRenderer(size: CGSize(width: 900, height: 1200), format: format).image { context in
            for y in stride(from: 0, to: 1200, by: 6) {
                for x in stride(from: 0, to: 900, by: 6) {
                    UIColor(white: CGFloat((x * 7919 + y * 104_729) % 97) / 97, alpha: 1).setFill()
                    context.fill(CGRect(x: x, y: y, width: 6, height: 6))
                }
            }
        }
        let sheet = PlainSheet(photo)
        XCTAssertEqual(sheet.start(0.3), 0.3)
        if !sheet.isPrint {
            XCTAssertTrue(sheet.light === photo)
            func mean(_ image: UIImage) throws -> Double {
                let map = try XCTUnwrap(GrayMap(try XCTUnwrap(image.cgImage), width: 300))
                return map.pixels.reduce(0.0) { $0 + Double($1) } / Double(map.pixels.count)
            }
            XCTAssertEqual(try mean(sheet.dark) / mean(photo), 0.65, accuracy: 0.05)
        }
    }

    /// Nicht erkannte Zeilen: Die Fläche endet in einer weißen Lücke. Gibt es keine, blendet sie unten weich aus.
    func testRollNeverCutsALineInHalf() throws {
        let gaps: [ClosedRange<CGFloat>] = [0...10, 60...80, 130...150, 200...220]
        XCTAssertEqual(SheetRoll.end(gaps, top: 0, height: 180, total: 260), 140)
        XCTAssertEqual(SheetRoll.end(gaps, top: 5, height: 130, total: 260), 130, "schon in der Lücke")
        XCTAssertEqual(SheetRoll.end(gaps, top: 0, height: 260, total: 260), 260, "alles zu sehen")
        XCTAssertNil(SheetRoll.end([], top: 0, height: 180, total: 260))
        XCTAssertNil(SheetRoll.end([0...10], top: 0, height: 180, total: 260), "nie nur ein schmaler Rest")

        let piece = DemoContent.etude(now: Date(), practiced: true), photo = try XCTUnwrap(DemoContent.hardPhoto("tilted")), sheet = PlainSheet(photo)
        XCTAssertGreaterThanOrEqual(sheet.gaps.count, 7, "Zwischen acht Zeilen liegen sieben Lücken")
        let roll = SheetRoll(sheets: [sheet], start: sheet.start(try XCTUnwrap(piece.sections[1].area).top), place: RollPlace())
        for height in stride(from: CGFloat(180), through: 340, by: 20) { XCTAssertNotNil(roll.end(375, height: height), "\(height)") }

        func view(_ endsInGap: Bool, _ place: RollPlace) -> PhotoRollView {
            let view = PhotoRollView(zoom: 5)
            view.frame = CGRect(x: 0, y: 0, width: 345, height: 200)
            view.endsInGap = endsInGap
            view.show([photo], start: 0, place: place)
            view.layoutIfNeeded()
            return view
        }
        XCTAssertTrue(view(false, RollPlace()).isFading)
        XCTAssertNotNil(view(false, RollPlace()).layer.mask)
        XCTAssertNil(view(true, RollPlace()).layer.mask)
        let place = RollPlace()
        place.isMoved = true
        XCTAssertTrue(view(true, place).isFading, "Nach eigenem Rollen steht unten wieder irgendetwas")
    }

    /// Beim Start wird die Fläche höher: Oben bleibt derselbe Takt stehen, auch nahe am Ende des Blatts und nach eigenem Rollen.
    func testRollKeepsItsPlaceOnStart() throws {
        let photo = try XCTUnwrap(DemoContent.photo)
        func view(_ height: CGFloat, _ start: Double, _ place: RollPlace) -> PhotoRollView {
            let view = PhotoRollView(zoom: 5)
            view.frame = CGRect(x: 0, y: 0, width: 345, height: height)
            view.show([photo], start: start, place: place)
            view.layoutIfNeeded()
            return view
        }
        for start in [0, 0.3, 0.9] {
            let place = RollPlace(), before = view(300, start, place), after = view(430, start, place)
            XCTAssertEqual(before.contentOffset.y, after.contentOffset.y, accuracy: 1, "\(start)")
            XCTAssertLessThanOrEqual(before.contentOffset.y, before.contentSize.height - 300 + 1)
        }
        // Kommt gleich die hohe Fläche, beginnt sie trotzdem dort, wo die niedrige begonnen hätte.
        let direct = PhotoRollView(zoom: 5)
        direct.frame = CGRect(x: 0, y: 0, width: 345, height: 430)
        direct.show([photo], start: 0.3, place: RollPlace(), resting: 300)
        direct.layoutIfNeeded()
        XCTAssertEqual(direct.contentOffset.y, view(300, 0.3, RollPlace()).contentOffset.y, accuracy: 1)
        let place = RollPlace()
        _ = view(300, 0.3, place)
        place.top = 0.5
        place.zoom = 2
        let zoomed = view(430, 0.3, place)
        XCTAssertEqual(zoomed.zoomScale, 2, accuracy: 0.01)
        XCTAssertEqual(zoomed.contentOffset.y, 0.5 * zoomed.contentSize.height, accuracy: 1)
    }
}

// MARK: - Worte statt Zeichen

@MainActor
final class PlainWordsTests: XCTestCase {
    override func setUp() async throws { UserDefaults.standard.set("de", forKey: AppSprache.key) }
    override func tearDown() async throws { UserDefaults.standard.removeObject(forKey: AppSprache.key) }

    /// „zurück auf Tempo 72“ hat immer einen sichtbaren Grund: Zählt ein „Nochmal“, steht es bei der Frage in einem Satz.
    func testLastTryIsASentence() {
        let id = UUID(), ladder = TempoLadder(start: 64, target: 120)
        var state = SectionState(status: .shaky, currentBpm: 76)
        XCTAssertNil(PracticeView.lastTry(state, passes: []))
        state = ladder.again(state)
        XCTAssertEqual(PracticeView.lastTry(state, passes: []), "Zuletzt mit Tempo 76: nochmal.", "auch von einem früheren Tag")
        XCTAssertEqual(PracticeView.lastTry(state, passes: [PracticePass(clean: false, bpm: 80, sectionID: id)]), "Zuletzt mit Tempo 80: nochmal.")
        XCTAssertTrue(VerdictText(ladder, state).again.contains("72"))
        state = ladder.again(state)
        XCTAssertNil(PracticeView.lastTry(state, passes: [PracticePass(clean: false, bpm: 76, sectionID: id)]), "Es ging schon zurück; der Knopf nennt kein kleineres Tempo")
    }

    func testFirstPageAndEmptyStandSayPhotograph() {
        XCTAssertTrue(T("q.welcome.line").hasPrefix("Fotografiere"))
        XCTAssertTrue(T("pult.empty.text").hasPrefix("Fotografiere"))
        XCTAssertEqual(T("scan.button"), "Noten fotografieren")
        XCTAssertEqual(T("add.manual"), "Ohne Foto anlegen")
    }
}
