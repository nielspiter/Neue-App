import SwiftUI
import UIKit
import XCTest
@testable import Notenpult

private func answer(_ fields: String) throws -> SheetMusicAnalysis {
    let json = "{\"is_sheet_music\":true,\"title\":\"Test\",\"time_signature\":\"4/4\",\"tempo_bpm\":100,\"tempo_unit\":\"quarter\"" + fields + "}"
    return try JSONDecoder().decode(SheetMusicAnalysis.self, from: Data(json.utf8))
}

// MARK: - M1: Mitlaufen nur, wenn das Stück durchgeht

@MainActor
final class FollowTests: XCTestCase {
    private func staves(_ sketch: SheetSketch) -> [SheetStaves] { [SheetPicture(sketch.image).staves] }

    /// 32 Takte sicher gelesen und laut Auswertung durchgehend: läuft mit. Dasselbe Blatt mit einem Wiederholungszeichen: nie, egal was die
    /// Auswertung sagt.
    func testRepeatSignsStopFollowing() {
        XCTAssertEqual(SheetStaves.barsToFollow(staves(SheetSketch()), expected: 32, isStraight: true), 32)
        let signs = [SheetSketch.Repeat(line: 1, bar: 3), SheetSketch.Repeat(line: 2, bar: 1), SheetSketch.Repeat(line: 7, bar: 3), SheetSketch.Repeat(line: 4, bar: 2, begins: true)]
        for sign in signs {
            for pitch in [CGFloat(9), 12] {
                for shade in [SheetSketch.Shade.none, .hand] {
                    let read = staves(SheetSketch(pitch: pitch, shade: shade, repeats: [sign]))
                    XCTAssertTrue(read[0].lines.contains(where: \.hasRepeat), "Zeile \(sign.line), Takt \(sign.bar), \(pitch), \(shade)")
                    XCTAssertNil(SheetStaves.barsToFollow(read, expected: read[0].lines.reduce(0) { $0 + $1.barCount }, isStraight: true))
                }
            }
        }
        // Am Zeilenende sind trotzdem alle 32 Takte gezählt: Die Zahl allein verrät nichts.
        XCTAssertTrue(SheetStaves.knowsBars(staves(SheetSketch(repeats: [signs[0]])), expected: 32))
        let piano = staves(SheetSketch(lines: 5, staves: 2, pitch: 10, repeats: [SheetSketch.Repeat(line: 1, bar: 3)]))
        XCTAssertNil(SheetStaves.barsToFollow(piano, expected: 20, isStraight: true))
    }

    /// Ohne Zeichen kein falscher Alarm: weder in gezeichneten Blättern noch im Beispiel mit seinen punktierten Vierteln.
    func testNotesAreNotTakenForRepeats() throws {
        for sketch in [SheetSketch(), SheetSketch(pitch: 9), SheetSketch(shade: .corner, turn: 2), SheetSketch(lines: 5, staves: 2, pitch: 10)] {
            XCTAssertFalse(staves(sketch)[0].lines.contains(where: \.hasRepeat))
        }
        let piece = DemoContent.etude(now: Date(), practiced: true)
        let ready = SheetStraightener.prepare([try XCTUnwrap(DemoContent.photo)], piece: piece)
        XCTAssertEqual(SheetStaves.barsToFollow([SheetPicture(ready.photos[0]).staves], expected: 32, isStraight: piece.isStraight), 32)
        for section in ready.piece.sections {
            let crop = SheetPicture(try XCTUnwrap(SectionCrop.crop(ready.photos[0], try XCTUnwrap(section.area)))).staves
            XCTAssertEqual(SheetStaves.barsToFollow([crop], expected: 8, isStraight: piece.isStraight), 8, section.title)
        }
    }

    /// Volta, D. C., mitgezählter Auftakt und Taktwechsel meldet die Auswertung. Fehlt die Angabe oder war das Blatt schlecht zu lesen, gilt
    /// das Stück nie als durchgehend.
    func testOnlyAPieceReadAsStraightIsFollowed() throws {
        let page = staves(SheetSketch())
        func follows(_ fields: String, bars: Int = 32) throws -> Int? {
            let piece = Piece.from(try answer(",\"total_bars\":\(bars)" + fields))
            return SheetStaves.barsToFollow(page, expected: piece.totalBars, isStraight: piece.isStraight)
        }
        XCTAssertEqual(try follows(",\"bar_flow\":\"straight\",\"confidence\":\"high\""), 32)
        XCTAssertNil(try follows(",\"bar_flow\":\"not_straight\",\"confidence\":\"high\""), "Volta, D. C., Auftakt mitgezählt, Taktwechsel")
        XCTAssertNil(try follows(",\"bar_flow\":\"straight\",\"confidence\":\"high\"", bars: 31), "Auftakt nicht mitgezählt: ein Strich mehr als Takte")
        XCTAssertNil(try follows(",\"bar_flow\":\"unknown\",\"confidence\":\"high\""))
        XCTAssertNil(try follows(",\"bar_flow\":\"straight\",\"confidence\":\"medium\""))
        XCTAssertNil(try follows(",\"bar_flow\":\"straight\",\"confidence\":\"high\",\"missing_photo\":\"Seite 2 fehlt\""))
        XCTAssertNil(try follows(",\"confidence\":\"high\""), "Antwort des alten Dienstes")
    }

    /// Alte Stücke haben die Angabe nicht, selbst angelegte auch nicht; eine andere Taktart nimmt sie zurück.
    func testOldPiecesAreTurnedByHand() throws {
        var piece = Piece.from(try answer(",\"total_bars\":32,\"bar_flow\":\"straight\",\"confidence\":\"high\""))
        XCTAssertEqual(piece.isStraight, true)
        XCTAssertEqual(try JSONDecoder().decode(Piece.self, from: JSONEncoder().encode(piece)).isStraight, true, "bleibt gespeichert")
        var old = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(piece)) as? [String: Any])
        old["isStraight"] = nil
        let stored = try JSONDecoder().decode(Piece.self, from: JSONSerialization.data(withJSONObject: old))
        XCTAssertNil(stored.isStraight)
        XCTAssertNil(SheetStaves.barsToFollow(staves(SheetSketch()), expected: 32, isStraight: stored.isStraight))
        XCTAssertNil(Piece.manual(title: "Test", bars: 32, timeSignature: "4/4", target: 80).isStraight)
        piece.setMeter("4/4")
        XCTAssertEqual(piece.isStraight, true, "dieselbe Taktart ändert nichts")
        piece.setMeter("3/4")
        XCTAssertNil(piece.isStraight)
    }

    /// Ein Tipp oder Wisch gilt immer; danach folgt die Anzeige dem Klick nicht mehr.
    func testTurningByHandWinsOverTheClick() {
        XCTAssertEqual(PlayPosition.following(3, bars: 8, repeats: true, isByHand: false), .bar(2))
        XCTAssertNil(PlayPosition.following(3, bars: 8, repeats: true, isByHand: true))
        XCTAssertNil(PlayPosition.following(3, bars: nil, repeats: true, isByHand: false))
        XCTAssertNil(PlayPosition.following(nil, bars: 8, repeats: true, isByHand: false))
        XCTAssertEqual(PageLine.turned(2, by: 1, count: 5), 3)
        XCTAssertEqual(PageLine.turned(2, by: -1, count: 5), 1)
        XCTAssertEqual(PageLine.turned(0, by: -1, count: 5), 0)
        XCTAssertEqual(PageLine.turned(4, by: 1, count: 5), 0, "Nach der letzten geht es vorn weiter")
        XCTAssertNil(PageLine.turned(0, by: 1, count: 1))
        XCTAssertEqual([-1, 0, 1, 7].map { PageLine.valid($0, count: 2) }, [0, 0, 1, 1], "Es steht nie eine leere Fläche da")
        XCTAssertTrue(PageLine.text(0, 3, isByHand: true)?.contains(T("practice.byHand")) ?? false, "Unter den Noten steht, wer blättert")
    }
}

// MARK: - M2: Der laufende Takt ist immer ganz zu sehen

@MainActor
final class WholeBarTests: XCTestCase {
    private struct Dice: RandomNumberGenerator {
        var state: UInt64
        mutating func next() -> UInt64 {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return state >> 16 | state << 48
        }
    }

    /// Erfundene Seiten: `perLine` Takte je Zeile, `systems` Notensysteme übereinander.
    private func pages(bars: Int, perLine: Int, systems: Int, _ dice: inout Dice) -> [(staves: SheetStaves, size: CGSize)] {
        var out: [(staves: SheetStaves, size: CGSize)] = [], left = bars
        let rows = max(1, 10 / systems)
        while left > 0 {
            let pitch = Double.random(in: 0.006...0.012, using: &dice), high: Double = Double(systems) * 9 * pitch / 1.4
            var lines: [StaffLine] = [], ranges: [ClosedRange<Double>] = []
            for row in 0..<rows where left > 0 {
                let count = min(left, perLine), top: Double = (Double(row) + 0.1) / Double(rows), step: Double = 0.88 / Double(count)
                left -= count
                let range = top...min(1, top + high)
                let inner = (0..<(count - 1)).map { i -> Double in 0.07 + (Double(i + 1) + Double.random(in: -0.15...0.15, using: &dice)) * step }
                let free = (0..<40).map { _ in Double.random(in: 0.1...0.94, using: &dice) }.sorted()
                lines.append(StaffLine(pitch: pitch, left: 0.07, right: 0.95, bars: inner, free: free, ink: [ClosedRange<Double>?](repeating: range, count: 120)))
                ranges.append(range)
            }
            out.append((SheetStaves(systems: ranges, left: 0.07, right: 0.95, lines: lines), CGSize(width: 1000, height: 1400)))
        }
        return out
    }

    /// Jeder Takt und der Takt vorweg: Alle seine Reihen stehen auf der gezeigten Seite, und die Seite passt in den Platz.
    private func check(_ pages: [(staves: SheetStaves, size: CGSize)], bars: Int, _ name: String) {
        // Platz beim Spielen: großes, mittleres und kleines iPhone, kleines mit größter Schrift, und absichtlich sehr wenig.
        for (width, limit) in [(CGFloat(440), CGFloat(600)), (393, 500), (375, 415), (375, 360), (393, 180)] {
            let shown = NotePages(pages, width: width, limit: limit, keepsBars: true)
            let room: CGFloat = shown.windows.count > 1 ? limit - NotePages.footer : limit
            for window in shown.windows {
                let height: CGFloat = shown.rows[window].map(\.height).reduce(0, +) + NoteRows.gap * CGFloat(window.count - 1)
                XCTAssertLessThanOrEqual(height, room + 0.01, "\(name), \(width) × \(limit)")
            }
            var last = 0
            for clicked in 0...bars {
                let bar = PlayPosition(clicked: clicked, bars: bars, repeats: true).bar, now = shown.window(ofBar: bar)
                let rows = shown.rows.indices.filter { shown.rows[$0].contains(bar) }
                XCTAssertFalse(rows.isEmpty, name)
                XCTAssertTrue(rows.allSatisfy { shown.windows[now].contains($0) }, "\(name), \(width) × \(limit), Takt \(bar)")
                XCTAssertGreaterThanOrEqual(now, last, "Es geht nie zurück")
                last = now
            }
        }
    }

    func testEveryBarOfEveryLayoutIsWhole() {
        var dice = Dice(state: 7)
        for bars in Array(1...24) + [31, 32, 48, 64, 99, 100, 128, 150, 199, 200] {
            for perLine in [1, 2, 3, 5] {
                for systems in 1...3 { check(pages(bars: bars, perLine: perLine, systems: systems, &dice), bars: bars, "\(bars) Takte, \(perLine) je Zeile, \(systems) Systeme") }
            }
        }
    }

    /// Der Fall aus der Prüfung: Klavier, zwei breite Takte je Zeile, zwei Reihen passen auf den Schirm.
    func testWidePianoBarsAreWhole() {
        for (sketch, bars) in [(SheetSketch(lines: 5, staves: 2, bars: 2, pitch: 10), 10), (SheetSketch(lines: 5, staves: 2, bars: 1, pitch: 10), 5), (SheetSketch(lines: 4, bars: 1, pitch: 9), 4)] {
            let picture = SheetPicture(sketch.image)
            XCTAssertTrue(picture.staves.isSure)
            // Lange Klavier-Striche sind schwer zu zählen; geprüft wird, was gelesen wurde.
            let read = picture.staves.lines.reduce(0) { $0 + $1.barCount }
            XCTAssertGreaterThanOrEqual(read, bars)
            check([(picture.staves, picture.size)], bars: read, "\(sketch.bars) Takte je Zeile")
        }
    }

    /// Quer: Die Zeile des laufenden Takts ist ganz zu sehen, der Strich liegt unter genau diesem Takt und berührt keine Note.
    func testLandscapeMarksTheBar() throws {
        let measures = [LandscapeMeasures(size: CGSize(width: 734, height: 372), insets: EdgeInsets(top: 0, leading: 59, bottom: 21, trailing: 59), isSmall: false),
                        LandscapeMeasures(size: CGSize(width: 667, height: 375), insets: EdgeInsets(), isSmall: true)]
        let example = SheetStraightener.prepare([try XCTUnwrap(DemoContent.photo)], piece: DemoContent.etude(now: Date(), practiced: true))
        let crops = try example.piece.sections.map { SheetPicture(try XCTUnwrap(SectionCrop.crop(example.photos[0], try XCTUnwrap($0.area)))) }
        for picture in crops + [SheetPicture(example.photos[0]), SheetPicture(SheetSketch(lines: 5, staves: 2, pitch: 10).image)] {
            let bars = picture.staves.lines.reduce(0) { $0 + $1.barCount }
            for m in measures {
                let stretches = m.stretches([picture])
                var last = CGRect.zero, lastLine = 0
                for bar in 0..<bars {
                    let place = try XCTUnwrap(SheetStaves.place(ofBar: bar, in: [picture.staves]))
                    let item = try XCTUnwrap(stretches.first { $0.lines.contains(place.line) })
                    let layout = StripLayout(image: picture.size, staves: picture.staves, range: item.range, width: m.size.width, margin: m.margin, lead: m.lead, limit: m.limit)
                    XCTAssertLessThanOrEqual(layout.height, m.limit + 0.01)
                    let mark = m.mark(place, item, picture)
                    XCTAssertGreaterThanOrEqual(mark.minY, layout.origin.y + CGFloat(place.bottom) * layout.image.height, "unter dem Druck des Takts")
                    if let next = place.next { XCTAssertLessThanOrEqual(mark.maxY, layout.origin.y + CGFloat(next) * layout.image.height, "über der nächsten Zeile") }
                    XCTAssertGreaterThanOrEqual(mark.minX, 0)
                    XCTAssertLessThanOrEqual(mark.maxX, m.size.width)
                    if place.line == lastLine { XCTAssertGreaterThan(mark.minX, last.maxX, "Takt für Takt nach rechts") }
                    last = mark
                    lastLine = place.line
                }
            }
        }
    }
}

// MARK: - K1, K2, K3 und was die Prüfer störte

@MainActor
final class QuietPracticeTests: XCTestCase {
    /// K1: Ein versehentliches „Start“ im ersten Takt wieder gestoppt lässt die offene Frage stehen.
    func testAccidentalStartKeepsTheQuestion() {
        var question = CleanQuestion()
        question.begin(asks: true)
        question.stop(inFirstBar: true)
        XCTAssertFalse(question.isOpen, "Noch nichts gespielt: keine Frage")
        question.begin(asks: true)
        question.stop(inFirstBar: false)
        XCTAssertTrue(question.isOpen)
        question.begin(asks: true)
        question.stop(inFirstBar: true)
        XCTAssertTrue(question.isOpen, "Der Durchgang davor ist noch zu beurteilen")
        question.close()
        question.begin(asks: true)
        question.stop(inFirstBar: true)
        XCTAssertFalse(question.isOpen, "Beantwortet oder übergangen: Sie kommt nicht wieder")
        question.begin(asks: false)
        question.stop(inFirstBar: false)
        XCTAssertFalse(question.isOpen, "Ganz durchspielen fragt nicht")
    }

    /// K2: Was auf dem Aufnahme-Knopf steht, passt immer, auch nach zehn Minuten; bei großer Schrift steht nur die Zeit da.
    func testRecordingTimeFitsItsButton() {
        XCTAssertEqual(RecordLabel.text("0:14", isLarge: true, room: 500), "0:14")
        for width in [CGFloat(320), 375, 393, 440] {
            let room = RecordLabel.half(width)
            for clock in ["0:14", "10:14"] {
                let text = RecordLabel.text(clock, isLarge: false, room: room)
                XCTAssertTrue(text.hasSuffix(clock))
                XCTAssertLessThanOrEqual(TextFit.width(text, 17) + 40, room)
            }
            // Beschriftung bei größter Schrift: höchstens 28.
            if width >= 375 { XCTAssertLessThanOrEqual(TextFit.width("10:14", 28) + 40, room) }
        }
    }

    /// K3: Zwölf Punkte passen nebeneinander, vierzig nicht.
    func testManyPagesAreANumber() {
        XCTAssertNil(PageLine.text(2, 12, isByHand: false))
        XCTAssertEqual(PageLine.text(2, 40, isByHand: false), T("sheet.page.number", 3, 40))
        XCTAssertLessThanOrEqual(CGFloat(NotePages.mostDots * 13 - 7), 320 - 2 * NoteRows.margin)
        XCTAssertLessThanOrEqual(TextFit.width(PageLine.text(39, 40, isByHand: true) ?? "", 15, weight: .regular), 320 - 2 * NoteRows.margin)
        XCTAssertLessThanOrEqual(TextFit.width(PageLine.text(39, 40, isByHand: false) ?? "", 15, weight: .regular), 320 - 2 * NoteRows.margin)
    }

    /// Haken und „Überspringen“ stehen nie zugleich da.
    func testChosenInstrumentGoesOnInsteadOfSkipping() {
        XCTAssertEqual(Einstieg.forward(""), T("setup.skip"))
        for item in Instrument.allCases { XCTAssertEqual(Einstieg.forward(item.rawValue), T("setup.next")) }
        XCTAssertNotEqual(T("setup.skip"), T("setup.next"))
    }

    /// Taktzahlen stehen links vor den Notenlinien; beim Üben rücken sie über den Zeilenanfang: Auch sie halten den Rand.
    func testBarNumbersKeepTheirDistance() throws {
        let ready = SheetStraightener.prepare([try XCTUnwrap(DemoContent.photo)], piece: DemoContent.etude(now: Date(), practiced: true))
        let picture = SheetPicture(try XCTUnwrap(SectionCrop.crop(ready.photos[0], try XCTUnwrap(ready.piece.sections[1].area))))
        XCTAssertGreaterThanOrEqual(NoteRows.margin, 16)
        for width in [CGFloat(375), 393] {
            for row in NoteRows.rows([(picture.staves, picture.size)], width: width) {
                let line = try XCTUnwrap(picture.staves.lines.first { row.from >= $0.left - 0.001 && ($0.reach(row.from, row.to)?.lowerBound ?? 1) >= row.range.lowerBound })
                if row.from <= line.left { XCTAssertEqual(row.start, line.left - line.overhang, accuracy: 0.0001) }
                XCTAssertLessThanOrEqual(CGFloat(row.to - row.start) * row.image.width, width - 2 * NoteRows.margin + 0.5)
            }
        }
        for line in picture.staves.lines {
            let number = try XCTUnwrap(line.number, "„9“ und „13“ ragen vor die Linien")
            XCTAssertLessThan(number.left, line.left)
            XCTAssertGreaterThan(number.right, number.left)
            XCTAssertEqual(line.overhang, 0, "Eine Taktzahl schiebt die Zeile nicht ein")
        }
    }

    /// Schatten mit harter Kante: Danach ist nicht mehr Grau im Bild als ohne Schatten.
    func testShadowLeavesNoGreyWedge() throws {
        /// Anteil der Kacheln, in denen kein einziger Punkt Papier ist: Notenköpfe und Balken, oder eben graue Flächen.
        func grey(_ photo: UIImage) throws -> Double {
            let ready = SheetStraightener.prepare([photo], piece: DemoContent.etude(now: Date(), practiced: true))
            let crop = try XCTUnwrap(SectionCrop.crop(ready.photos[0], try XCTUnwrap(ready.piece.sections[1].area)))
            let page = try XCTUnwrap(SheetPaper.page(crop)), map = try XCTUnwrap(GrayMap(try XCTUnwrap(page.light.cgImage), width: 1200))
            var all = 0, dull = 0
            for top in stride(from: 0, to: map.height - 9, by: 10) {
                for left in stride(from: 0, to: map.width - 9, by: 10) {
                    var most: UInt8 = 0
                    for y in top..<(top + 10) { for x in left..<(left + 10) { most = max(most, map.pixels[y * map.width + x]) } }
                    all += 1
                    if most < 225 { dull += 1 }
                }
            }
            return Double(dull) / Double(all)
        }
        let plain = try grey(try XCTUnwrap(DemoContent.photo)), shadow = try grey(try XCTUnwrap(DemoContent.hardPhoto("shadow")))
        XCTAssertLessThanOrEqual(shadow, plain + 0.002)
    }

    /// Gut lesbar, aber schief: Keine Zeile gilt als sicher, und das ganze Blatt steht in voller Breite da.
    func testTiltedSheetShowsTheWholePhoto() throws {
        let photo = try XCTUnwrap(DemoContent.hardPhoto("tilted"))
        let ready = SheetStraightener.prepare([photo], piece: DemoContent.etude(now: Date(), practiced: true))
        XCTAssertFalse(SheetPicture(ready.photos[0]).staves.isSure)
        for section in ready.piece.sections {
            let crop = try XCTUnwrap(SectionCrop.crop(ready.photos[0], try XCTUnwrap(section.area)))
            XCTAssertFalse(SheetPicture(crop).staves.isSure, section.title)
        }
        let frames = PhotoRollView.frames([CGSize(width: 1000, height: 1400), CGSize(width: 800, height: 800)], width: 345)
        XCTAssertEqual(frames.map(\.width), [345, 345])
        XCTAssertEqual(frames[0].height, 483, accuracy: 0.01)
        XCTAssertEqual(frames[1].minY, 495, accuracy: 0.01)
        let view = PhotoRollView(zoom: 5)
        view.frame = CGRect(x: 0, y: 0, width: 345, height: 300)
        view.show([photo], start: 0.3, place: RollPlace())
        view.layoutIfNeeded()
        XCTAssertEqual(view.contentOffset.y, 0.3 * view.contentSize.height - 12, accuracy: 1, "beginnt beim Abschnitt")
    }
}
