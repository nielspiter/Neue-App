import SwiftUI
import UIKit
import XCTest
@testable import Notenpult

// MARK: - Künstliche Notenblätter

/// Gezeichnetes Notenblatt mit Schlüssel, Noten, Hälsen und Balken; dazu, was echte Fotos schwer macht: Schatten, Schräglage, Tisch.
struct SheetSketch {
    enum Shade: CaseIterable { case none, side, hand, corner, fold }

    var size = CGSize(width: 1200, height: 1600)
    var lines = 8
    /// Notensysteme je Zeile: 1 = Melodie, 2 = Klavier.
    var staves = 1
    var bars = 4
    var pitch: CGFloat = 12
    var shade = Shade.none
    /// Drehung in Grad.
    var turn: CGFloat = 0
    /// Dunkler Tisch rundum.
    var table = false
    var lastIsShort = false
    /// Wiederholungszeichen am Ende (oder, mit `begins`, am Anfang) eines Takts.
    struct Repeat {
        let line: Int
        let bar: Int
        var begins = false
    }
    var repeats: [Repeat] = []

    var image: UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let cg = context.cgContext
            UIColor(white: table ? 0.27 : 0.9, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            cg.saveGState()
            cg.translateBy(x: size.width / 2, y: size.height / 2)
            cg.rotate(by: turn * .pi / 180)
            if table { cg.scaleBy(x: 0.86, y: 0.86) }
            cg.translateBy(x: -size.width / 2, y: -size.height / 2)
            UIColor(white: 0.93, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size).insetBy(dx: table ? 0 : -200, dy: table ? 0 : -200))
            UIColor(white: 0.12, alpha: 1).setFill()
            for line in 0..<lines { draw(line, context) }
            for sign in repeats { draw(sign, context) }
            cg.restoreGState()
            shadow(cg)
        }
    }

    private func draw(_ line: Int, _ context: UIGraphicsImageRendererContext) {
        let left: CGFloat = 90, step = (size.height - 200) / CGFloat(lines)
        let right = lastIsShort && line == lines - 1 ? size.width * 0.38 : size.width - 80
        let bars = lastIsShort && line == lines - 1 ? 1 : self.bars
        let first: CGFloat = 130 + CGFloat(line) * step
        let height: CGFloat = CGFloat(staves - 1) * 10 * pitch + 4 * pitch
        for staff in 0..<staves {
            let top = first + CGFloat(staff) * 10 * pitch
            for i in 0..<5 { context.fill(CGRect(x: left, y: top + CGFloat(i) * pitch, width: right - left, height: 1.6)) }
            // Schlüssel: etwas, das über die Linien hinausragt.
            context.fill(CGRect(x: left + pitch, y: top - pitch, width: pitch * 0.4, height: 6 * pitch))
        }
        for bar in 0..<bars {
            let width: CGFloat = (right - left - 3 * pitch) / CGFloat(bars)
            let from: CGFloat = left + 3 * pitch + width * CGFloat(bar)
            context.fill(CGRect(x: from + width - 1, y: first, width: 2.4, height: height))
            for staff in 0..<staves { notes(from, width, first + CGFloat(staff) * 10 * pitch, seed: line * 7 + bar * 3 + staff, context) }
        }
    }

    /// Zwei Punkte um die Mittellinie, ein dünner und ein dicker Strich; am Zeilenende schließt der dicke mit den Linien ab.
    private func draw(_ sign: Repeat, _ context: UIGraphicsImageRendererContext) {
        let left: CGFloat = 90, right: CGFloat = size.width - 80, first: CGFloat = 130 + CGFloat(sign.line) * (size.height - 200) / CGFloat(lines)
        let width: CGFloat = (right - left - 3 * pitch) / CGFloat(bars), height: CGFloat = CGFloat(staves - 1) * 10 * pitch + 4 * pitch
        var x: CGFloat = left + 3 * pitch + width * CGFloat(sign.begins ? sign.bar : sign.bar + 1) - 1
        let side: CGFloat = sign.begins ? 1 : -1
        if sign.begins {
            context.fill(CGRect(x: x - 0.55 * pitch, y: first, width: 0.45 * pitch, height: height))
        } else if sign.bar == bars - 1 {
            context.fill(CGRect(x: x - 0.3 * pitch, y: first, width: 0.3 * pitch + 2.4, height: height))
            x -= 0.75 * pitch
            context.fill(CGRect(x: x, y: first, width: 1.8, height: height))
        } else {
            context.fill(CGRect(x: x + 0.65 * pitch, y: first, width: 0.45 * pitch, height: height))
        }
        for staff in 0..<staves {
            for space in [CGFloat(1.5), 2.5] {
                let middle = CGPoint(x: x + 1 + side * 0.65 * pitch, y: first + CGFloat(staff) * 10 * pitch + space * pitch + 0.8), r: CGFloat = 0.21 * pitch
                context.cgContext.fillEllipse(in: CGRect(x: middle.x - r, y: middle.y - r, width: 2 * r, height: 2 * r))
            }
        }
    }

    /// Vier Noten je Takt, einmal mit Balken; mal hoch, mal tief, damit Hälse nach oben und unten zeigen.
    private func notes(_ from: CGFloat, _ width: CGFloat, _ top: CGFloat, seed: Int, _ context: UIGraphicsImageRendererContext) {
        let isBeamed = seed % 3 == 0
        for i in 0..<4 {
            let place = (seed * 5 + i * 3) % 9, isUp = isBeamed || place > 4
            let x: CGFloat = from + width * (CGFloat(i) + 0.6) / 4.4
            let y: CGFloat = top + CGFloat(place) * pitch / 2
            context.cgContext.fillEllipse(in: CGRect(x: x - 0.62 * pitch, y: y - 0.48 * pitch, width: 1.24 * pitch, height: 0.96 * pitch))
            let free: CGFloat = isUp ? y - 3.5 * pitch : y + 3.5 * pitch
            let end: CGFloat = isBeamed ? top - 2 * pitch : free
            let stem: CGFloat = isUp ? x + 0.5 * pitch : x - 0.6 * pitch
            context.fill(CGRect(x: stem, y: min(y, end), width: 1.6, height: abs(end - y)))
        }
        if isBeamed {
            let a: CGFloat = from + width * 0.6 / 4.4 + 0.5 * pitch
            let b: CGFloat = from + width * 3.6 / 4.4 + 0.5 * pitch
            context.fill(CGRect(x: a, y: top - 2 * pitch, width: b - a + 1.6, height: 0.5 * pitch))
        }
    }

    private func shadow(_ cg: CGContext) {
        let w = size.width, h = size.height
        func gradient(_ from: CGPoint, _ to: CGPoint, _ alpha: CGFloat) {
            let colors = [UIColor(white: 0, alpha: 0).cgColor, UIColor(white: 0, alpha: alpha).cgColor] as CFArray
            guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) else { return }
            cg.drawLinearGradient(gradient, start: from, end: to, options: [])
        }
        switch shade {
        case .none: break
        case .side: gradient(CGPoint(x: 0, y: 0), CGPoint(x: w, y: 0), 0.5)
        case .corner: gradient(CGPoint(x: w * 0.4, y: h * 0.4), CGPoint(x: w, y: h), 0.55)
        case .fold: gradient(CGPoint(x: w * 0.14, y: 0), CGPoint(x: 0, y: 0), 0.7)
        case .hand:
            cg.setFillColor(UIColor(white: 0, alpha: 0.4).cgColor)
            cg.move(to: CGPoint(x: w * 0.75, y: 0))
            cg.addLine(to: CGPoint(x: w, y: 0))
            cg.addLine(to: CGPoint(x: w, y: h))
            cg.addLine(to: CGPoint(x: w * 0.4, y: h))
            cg.closePath()
            cg.fillPath()
        }
    }
}

// MARK: - L1: Zeilen auf schwierigen Fotos

@MainActor
final class SheetReadingTests: XCTestCase {
    private let quer = [LandscapeMeasures(size: CGSize(width: 734, height: 372), insets: EdgeInsets(top: 0, leading: 59, bottom: 21, trailing: 59), isSmall: false),
                        LandscapeMeasures(size: CGSize(width: 667, height: 375), insets: EdgeInsets(), isSmall: true)]

    /// Keine Stelle wird im Querformat winzig: Sie füllt mindestens vier Fünftel der Breite, oder sie rollt in voller Breite.
    private func checkSize(_ picture: SheetPicture, _ name: String) {
        for m in quer {
            for stretch in m.stretches([picture]) where !m.rolls(stretch, picture) {
                let layout = StripLayout(image: picture.size, staves: picture.staves, range: stretch.range, width: m.size.width, margin: m.margin, lead: m.lead, limit: m.limit)
                let span = CGFloat(picture.staves.right - picture.staves.left), room: CGFloat = m.size.width - m.lead - m.margin
                let share: CGFloat = layout.image.width * span / room
                XCTAssertGreaterThanOrEqual(share, 0.8, name)
            }
        }
    }

    func testShadowsHideNoLine() {
        for shade in SheetSketch.Shade.allCases {
            let picture = SheetPicture(SheetSketch(shade: shade).image)
            XCTAssertEqual(picture.staves.systems.count, 8, "\(shade)")
            XCTAssertTrue(SheetStaves.knowsBars([picture.staves], expected: 32), "\(shade)")
            checkSize(picture, "\(shade)")
        }
    }

    func testTurnedSheetIsRead() {
        for turn in [CGFloat(-3), -1, 0.4, 2, 3] {
            for shade in [SheetSketch.Shade.none, .hand] {
                let picture = SheetPicture(SheetSketch(shade: shade, turn: turn).image)
                XCTAssertEqual(picture.staves.systems.count, 8, "\(turn) Grad, \(shade)")
                XCTAssertTrue(picture.staves.isSure, "\(turn) Grad, \(shade)")
                checkSize(picture, "\(turn) Grad, \(shade)")
            }
        }
    }

    /// Der Tisch bleibt im Bild, weil das Richten nicht gelang.
    func testSheetOnADarkTableIsRead() {
        for turn in [CGFloat(0), 2] {
            let picture = SheetPicture(SheetSketch(shade: .hand, turn: turn, table: true).image)
            XCTAssertEqual(picture.staves.systems.count, 8, "\(turn) Grad")
            checkSize(picture, "\(turn) Grad")
        }
    }

    /// Klavier: Zwei Systeme mit durchgehendem Taktstrich sind eine Zeile.
    func testPianoLinesStayTogether() {
        let staves = SheetPicture(SheetSketch(lines: 5, staves: 2, pitch: 10, shade: .side).image).staves
        XCTAssertEqual(staves.systems.count, 5)
        XCTAssertTrue(SheetStaves.knowsBars([staves], expected: 20))
        XCTAssertFalse(SheetStaves.knowsBars([staves], expected: 19), "Eine andere Taktzahl: Die Anzeige läuft nicht mit")
    }

    /// Eine kurze letzte Zeile geht nicht verloren.
    func testShortLastLineCounts() {
        let staves = SheetPicture(SheetSketch(lastIsShort: true).image).staves
        XCTAssertEqual(staves.systems.count, 8)
        XCTAssertTrue(SheetStaves.knowsBars([staves], expected: 29))
    }

    /// Nicht zu erkennen: das ganze Blatt, in voller Breite und rollend, nie als Briefmarke.
    func testUnreadableSheetStaysWhole() throws {
        let photo = try XCTUnwrap(DemoContent.hardPhoto("blurred"))
        let picture = SheetPicture(photo)
        XCTAssertFalse(picture.staves.isSure)
        XCTAssertEqual(picture.staves.systems, [0...1])
        XCTAssertFalse(SheetStaves.knowsBars([picture.staves], expected: 1))
        for m in quer {
            let stretches = m.stretches([picture])
            XCTAssertEqual(stretches.map(\.range), [0...1])
            XCTAssertTrue(m.rolls(stretches[0], picture))
        }
        XCTAssertTrue(NoteRows.rows([(picture.staves, picture.size)], width: 393).isEmpty)
    }

    /// Das Beispielfoto, wie es ist, ungerichtet auf dem Tisch, und mit dem Schatten einer Hand: Jeder der 32 Takte ist gefunden.
    func testExamplePhotoIsReadInEveryLight() throws {
        for photo in [try XCTUnwrap(DemoContent.photo), try XCTUnwrap(DemoContent.hardPhoto("shadow"))] {
            XCTAssertTrue(SheetStaves.knowsBars([SheetPicture(photo).staves], expected: 32), "ungerichtet")
            let ready = SheetStraightener.prepare([photo], piece: DemoContent.etude(now: Date(), practiced: true))
            XCTAssertTrue(SheetStaves.knowsBars([SheetPicture(ready.photos[0]).staves], expected: 32), "gerichtet")
            for section in ready.piece.sections {
                let crop = SheetPicture(try XCTUnwrap(SectionCrop.crop(ready.photos[0], try XCTUnwrap(section.area))))
                XCTAssertEqual(crop.staves.systems.count, 2, section.title)
                XCTAssertTrue(SheetStaves.knowsBars([crop.staves], expected: 8), section.title)
            }
        }
    }
}

// MARK: - Noten groß genug für das Pult

@MainActor
final class NoteRowsTests: XCTestCase {
    private func sections() throws -> [SheetPicture] {
        let ready = SheetStraightener.prepare([try XCTUnwrap(DemoContent.photo)], piece: DemoContent.etude(now: Date(), practiced: true))
        return try ready.piece.sections.map { SheetPicture(try XCTUnwrap(SectionCrop.crop(ready.photos[0], try XCTUnwrap($0.area)))) }
    }

    /// Mindestens 9 Punkte zwischen zwei Notenlinien, auf dem schmalen iPhone 8,6: Dort brauchen die Taktzahlen ihren Abstand vom Rand.
    /// Jeder Takt genau einmal und der Reihe nach.
    func testLinesAreNinePointsApart() throws {
        var pictures = try sections().map { ($0, 8) }
        pictures.append((SheetPicture(SheetSketch(pitch: 9).image), 32))
        pictures.append((SheetPicture(SheetSketch(lines: 5, staves: 2, pitch: 9).image), 20))
        for (picture, bars) in pictures {
            for width in [CGFloat(375), 393, 440] {
                let rows = NoteRows.rows([(picture.staves, picture.size)], width: width)
                XCTAssertFalse(rows.isEmpty)
                for row in rows {
                    XCTAssertGreaterThanOrEqual(row.pitch, width < 380 ? 8.6 : 9, "\(width)")
                    XCTAssertLessThanOrEqual(CGFloat(row.to - row.from) * row.image.width, width - 2 * NoteRows.margin + 0.5)
                }
                let order = rows.flatMap { $0.pieces.map(\.bar) }
                XCTAssertEqual(order, order.sorted())
                XCTAssertEqual(Set(order), Set(0..<bars))
            }
        }
    }

    /// Bildschirmstelle, an der die Notenlinien einer Reihe beginnen.
    private func edge(_ row: NoteRow) -> CGFloat { NoteRows.margin + row.inset + CGFloat(row.from - row.start) * row.image.width }

    /// Alle Notenlinien beginnen am Rand und liegen gleich weit auseinander; die Taktzahl steht darüber, nie im Rand und nie auf den Linien.
    func testRowsShareTheirLeftEdge() throws {
        for (index, picture) in try sections().enumerated() {
            for width in [CGFloat(375), 393, 440] {
                let rows = NoteRows.rows([(picture.staves, picture.size)], width: width)
                for row in rows {
                    XCTAssertEqual(edge(row), NoteRows.margin, accuracy: 0.01)
                    XCTAssertEqual(row.pitch, rows[0].pitch, accuracy: 0.01)
                    XCTAssertLessThanOrEqual(edge(row) + CGFloat(row.to - row.from) * row.image.width, width - NoteRows.margin + 0.5)
                }
                let numbers = rows.compactMap(\.number)
                XCTAssertEqual(numbers.count, index == 0 ? 1 : 2, "Abschnitt \(index)")
                for row in rows {
                    guard let number = row.number else { continue }
                    XCTAssertGreaterThanOrEqual(number.top - number.lift, row.range.lowerBound - 0.0001, "nicht abgeschnitten")
                    XCTAssertLessThan(CGFloat(number.lift) * row.image.height, row.pitch, "Sie bleibt nah an ihrer Zeile")
                }
            }
        }
    }

    /// Dreistellige Taktzahlen stehen über dem Schlüssel: Seine Spitze gehört nicht dazu und bleibt an ihm.
    func testLongNumbersLeaveTheClefWhole() throws {
        for size in [1.2, 1.5] {
            var found = 0
            for (index, picture) in try sections().enumerated() {
                let old = picture.staves.lines, points = picture.size
                func box(_ line: StaffLine) -> CGRect? {
                    line.number.map { CGRect(x: $0.left * points.width, y: $0.top * points.height, width: ($0.right - $0.left) * points.width, height: ($0.bottom - $0.top) * points.height) }
                }
                let format = UIGraphicsImageRendererFormat()
                format.scale = 1
                let image = UIGraphicsImageRenderer(size: points, format: format).image { context in
                    picture.photo.draw(in: CGRect(origin: .zero, size: points))
                    for (i, line) in old.enumerated() {
                        guard let box = box(line) else { continue }
                        UIColor.white.setFill()
                        context.fill(box.insetBy(dx: -1, dy: -1))
                        // Mittig über dem Zeilenanfang, so hoch über der Zeile wie die alte Zahl.
                        let height: CGFloat = CGFloat(size * line.pitch) * points.width, font = UIFont.systemFont(ofSize: height / 0.705)
                        let text = NSAttributedString(string: "\(101 + 8 * index + 4 * i)", attributes: [.font: font, .foregroundColor: UIColor.black])
                        text.draw(at: CGPoint(x: CGFloat(line.left) * points.width - text.size().width / 2, y: box.maxY - 3 - font.ascender))
                    }
                }
                let new = SheetPicture(image).staves.lines
                XCTAssertEqual(new.count, old.count)
                for (was, line) in zip(old, new) {
                    guard let before = box(was) else { continue }
                    let number = try XCTUnwrap(box(line), "Abschnitt \(index), Größe \(size)"), pitch = CGFloat(line.pitch) * points.width
                    XCTAssertGreaterThan(number.width, 1.8 * pitch, "alle drei Ziffern")
                    XCTAssertLessThan(number.height, (CGFloat(size) + 0.6) * pitch, "nur so hoch wie eine Ziffer")
                    XCTAssertLessThan(number.maxY, before.maxY + 0.3 * pitch, "über der Spitze des Schlüssels")
                    found += 1
                }
            }
            XCTAssertEqual(found, 7)
        }
    }

    /// Eine dreistellige Zahl, deren letzte Ziffer unten neben der Spitze des Schlüssels steht, wird ganz gefunden, ohne die Spitze
    /// mitzunehmen; berührt sie den Schlüssel, bleibt sie stehen. Tiefe Noten der Zeile darüber gehören nicht dazu.
    func testNumbersBesideTheClefAreFoundWhole() throws {
        func line(clef: CGFloat, low: Bool = false, opening: Bool = false) throws -> StaffLine {
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            let image = UIGraphicsImageRenderer(size: CGSize(width: 1200, height: 400), format: format).image { context in
                UIColor.white.setFill()
                context.fill(CGRect(x: 0, y: 0, width: 1200, height: 400))
                UIColor.black.setFill()
                for i in 0..<5 { context.fill(CGRect(x: 60, y: 200 + 15 * CGFloat(i), width: 1080, height: 2)) }
                // Einstimmige Notenzeilen beginnen ohne Strich; mit Strich siehe unten.
                for x in (opening ? [CGFloat(60)] : []) + [420, 780, 1138] { context.fill(CGRect(x: x, y: 200, width: 2, height: 62)) }
                // Drei Ziffern als Balken, 22 hoch; die Spitze des Schlüssels ragt 4 hinein.
                for x in [CGFloat(38), 56, 74] { context.fill(CGRect(x: x, y: 155, width: 10, height: 22)) }
                context.fill(CGRect(x: clef, y: 173, width: 6, height: 80))
                // Hängt nur über den Kopf der Zeile, nicht an der Zahl.
                if low { context.fill(CGRect(x: 92, y: 134, width: 14, height: 12)) }
            }
            return try XCTUnwrap(SheetPicture(image).staves.lines.first)
        }
        for low in [false, true] {
            let number = try XCTUnwrap(line(clef: 90, low: low).number, "tiefe Note darüber: \(low)")
            XCTAssertLessThanOrEqual(number.left * 1200, 38)
            XCTAssertGreaterThan(number.left * 1200, 26, "höchstens ein halber Linienabstand mehr")
            XCTAssertGreaterThanOrEqual(number.right * 1200, 83.5, "alle drei Ziffern")
            XCTAssertLessThanOrEqual(number.right * 1200, 90.5, "ohne den Schlüssel")
            XCTAssertEqual(number.top * 400, 153, accuracy: 2)
            XCTAssertLessThanOrEqual(number.bottom * 400, 181)
        }
        XCTAssertNil(try line(clef: 82).number, "berührt: Alles bleibt, wo es ist")
        // Ein Strich vor der Zeile zählt wie eine Klammer: Die Zahl bleibt stehen, und die Reihe reicht so weit nach links, dass beides ganz bleibt.
        let opened = try line(clef: 90, opening: true)
        XCTAssertNil(opened.number)
        XCTAssertLessThanOrEqual((opened.left - opened.overhang) * 1200, 38, "Strich und Zahl ganz im Bild")
    }

    /// Eine Klammer lässt sich nicht verschieben: Dann rücken die anderen Reihen ein, und die Linien stehen trotzdem untereinander.
    func testBracketsKeepTheirPlace() {
        func line(_ overhang: Double) -> StaffLine {
            var line = StaffLine(pitch: 0.01, left: 0.1, right: 0.9, bars: [0.3, 0.5, 0.7], free: [], ink: [ClosedRange<Double>?](repeating: 0.4...0.6, count: 120))
            line.overhang = overhang
            return line
        }
        let staves = SheetStaves(systems: [0...0.5, 0.5...1], left: 0.1, right: 0.9, lines: [line(0.02), line(0)])
        let rows = NoteRows.rows([(staves, CGSize(width: 1000, height: 400))], width: 393)
        XCTAssertGreaterThan(rows.count, 2)
        for row in rows {
            XCTAssertEqual(edge(row), edge(rows[0]), accuracy: 0.01)
            XCTAssertGreaterThanOrEqual(NoteRows.margin + row.inset, NoteRows.margin - 0.01)
            XCTAssertGreaterThanOrEqual(row.pitch, 9)
        }
        XCTAssertGreaterThan(edge(rows[0]), NoteRows.margin)
    }

    /// Das Beispiel: zwei Takte je Reihe, und beim Spielen stehen alle acht Takte ohne Blättern da, auch auf dem kleinen iPhone.
    func testEightBarsFitWhilePlaying() throws {
        for picture in try sections() {
            for (width, limit) in [(CGFloat(393), CGFloat(500)), (375, 415)] {
                let rows = NoteRows.rows([(picture.staves, picture.size)], width: width)
                XCTAssertEqual(rows.map { $0.pieces.count }, [2, 2, 2, 2])
                XCTAssertEqual(NoteRows.windows(rows.map(\.height), limit: limit), [0..<4], "\(rows.map(\.height))")
            }
        }
    }

    /// Ein Takt, der allein zu breit ist, wird an einer leeren Stelle geteilt, nie in einer Note; gibt es keine, bleibt er ganz.
    func testLongBarIsCutWhereNothingStands() {
        func rows(_ free: [Double]) -> [NoteRow] {
            let line = StaffLine(pitch: 0.008, left: 0.05, right: 0.95, bars: [0.8], free: free, ink: [ClosedRange<Double>?](repeating: 0.4...0.6, count: 120))
            return NoteRows.rows([(SheetStaves(systems: [0...1], left: 0.05, right: 0.95, lines: [line]), CGSize(width: 1000, height: 200))], width: 393)
        }
        let cut = rows([0.28, 0.31, 0.56])
        XCTAssertEqual(cut.map(\.from), [0.05, 0.31, 0.56, 0.8])
        XCTAssertEqual(cut.map { $0.pieces.map(\.bar) }, [[0], [0], [0], [1]])
        XCTAssertTrue(cut.allSatisfy { $0.pitch >= 9 })
        XCTAssertEqual(rows([]).first?.to, 0.8)
    }

    /// Passen nicht alle Reihen, beginnt die nächste Seite mit der letzten der vorigen: So liest man beim Umblättern weiter.
    func testNextPageStartsWithTheLastRow() {
        let heights = [CGFloat](repeating: 80, count: 6)
        XCTAssertEqual(NoteRows.windows(heights, limit: 600), [0..<6])
        XCTAssertEqual(NoteRows.windows(heights, limit: 260), [0..<3, 2..<5, 4..<6])
        XCTAssertEqual(NoteRows.windows(heights, limit: 50), [0..<1, 1..<2, 2..<3, 3..<4, 4..<5, 5..<6])
        XCTAssertEqual(NoteRows.windows([], limit: 50), [])
    }

    func testRowsMoveWithTheBar() throws {
        let page = SheetPicture(SheetSketch().image)
        let rows = NoteRows.rows([(page.staves, page.size)], width: 393)
        let pages = NotePages([(page.staves, page.size)], width: 393, limit: 480, keepsBars: true), windows = pages.windows
        XCTAssertEqual(pages.rows, rows)
        XCTAssertGreaterThan(windows.count, 2)
        var last = 0
        for bar in 0..<32 {
            let now = pages.window(ofBar: bar)
            XCTAssertTrue(windows[now].contains { rows[$0].contains(bar) }, "Takt \(bar) ist zu sehen")
            XCTAssertTrue(now == last || now == last + 1, "Es wird nie eine Seite übersprungen")
            last = now
        }
        XCTAssertEqual(last, windows.count - 1)
        XCTAssertEqual([0, 3, 4, 31].map { SheetStaves.place(ofBar: $0, in: [page.staves])?.line }, [1, 1, 2, 8])
        XCTAssertEqual(SheetStaves.place(ofBar: 33, in: [page.staves, page.staves])?.line, 9, "Die Zeilen zählen über die Seiten durch")
        XCTAssertEqual(SheetStaves.place(ofBar: 33, in: [page.staves, page.staves])?.page, 1)
        XCTAssertNil(SheetStaves.place(ofBar: 32, in: [page.staves]))
    }

    /// Ein Takt vorweg, dann Takt für Takt; ein Abschnitt beginnt von vorn, das ganze Stück bleibt am Ende stehen.
    func testCountInComesFirst() {
        let section = (0...9).map { PlayPosition(clicked: $0, bars: 8, repeats: true) }
        XCTAssertEqual(section[0], .countIn)
        XCTAssertEqual(section[1], .bar(0))
        XCTAssertEqual(section[8], .bar(7))
        XCTAssertEqual(section[9], .countIn)
        XCTAssertEqual(PlayPosition(clicked: 40, bars: 32, repeats: false), .bar(31))
        XCTAssertEqual(PlayPosition.countIn.bar, 0, "Schon beim Takt vorweg steht da, wo es losgeht")
        XCTAssertEqual(BeatMoment(heard: 4.6, bpm: 120, beats: 4).bar, 2)
        XCTAssertEqual(BeatMoment(heard: -0.2, bpm: 120, beats: 4).bar, 0)
    }
}

// MARK: - L2, L4, Treppe

@MainActor
final class PracticeFlowTests: XCTestCase {
    /// L2: Die Note steht im ersten gezeichneten Bild auf dem Schlag, der klingt, ohne dass eine Uhr laufen muss.
    func testFirstPictureShowsTheRightBeat() throws {
        for (width, height) in [(CGFloat(345), CGFloat(180)), (150, 74)] {
            for beat in 1...4 {
                let metronome = Metronome(output: nil)
                metronome.freeze(onBeat: beat, bar: 2)
                let line = BeatLine(thickness: 6, digits: 15, tallest: 40, air: 28).environment(metronome).frame(width: width, height: height).background(Color.white)
                let renderer = ImageRenderer(content: line)
                renderer.scale = 2
                let image = try XCTUnwrap(renderer.uiImage?.cgImage)
                let map = try XCTUnwrap(GrayMap(image, width: Int(width * 2)))
                let g = BeatLineGeometry(count: 4, size: CGSize(width: width, height: height), thickness: 6, digits: 15, tallest: 40, air: 28)
                let light = (0..<4).map { index -> Int in
                    let p = g.line(index)
                    return Int(map.pixels[Int(p.y * 2) * map.width + Int(p.x * 2)])
                }
                XCTAssertEqual(light.firstIndex(of: light.min() ?? 0), beat - 1, "Schlag \(beat): \(light)")
                metronome.stop()
            }
        }
    }

    /// L4: Den letzten Abschnitt selbst gewählt und sauber gespielt: Das Pult schlägt „Ganz durchspielen“ vor.
    func testChosenSectionIsForgottenWhenItIsClean() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = PieceStore(folder: folder)
        var piece = Piece.manual(title: "Test", bars: 16, timeSignature: "4/4", target: 80)
        piece.sections[0].state = SectionState(status: .clean, currentBpm: 80, cleanPasses: 3)
        store.add(piece)
        let chosen = piece.sections[1].id
        func focus(_ id: UUID?) -> PultFocus { PultFocus(store.piece(piece.id)?.section(id)) }
        store.setCurrent(76, pieceID: piece.id, sectionID: chosen)
        var before = focus(chosen)
        store.record(clean: true, pieceID: piece.id, sectionID: chosen)
        XCTAssertFalse(focus(chosen).isDone(since: before), "Erst im Zieltempo sitzt er")
        before = focus(chosen)
        store.record(clean: true, pieceID: piece.id, sectionID: chosen)
        XCTAssertTrue(focus(chosen).isDone(since: before))
        XCTAssertTrue(try XCTUnwrap(store.piece(piece.id)).isDone)
        // Einen sauberen Abschnitt nur auszuwählen vergisst nichts.
        XCTAssertFalse(focus(piece.sections[0].id).isDone(since: focus(nil)))
        XCTAssertFalse(focus(piece.sections[0].id).isDone(since: before))
    }

    /// Nach „Sauber“ ist die Note auf halbem Weg in der Luft und landet genau auf der nächsten Stufe.
    func testNoteHopsFromStepToStep() {
        let g = LadderGeometry(count: 15, size: CGSize(width: 345, height: 160), noteHeight: 40)
        XCTAssertEqual(g.foot(at: 3), g.foot(3))
        XCTAssertEqual(g.foot(at: 4), g.foot(4))
        XCTAssertEqual(g.foot(at: 14), g.foot(14))
        let middle = g.foot(at: 3.5)
        XCTAssertEqual(middle.x, (g.foot(3).x + g.foot(4).x) / 2, accuracy: 0.01)
        XCTAssertEqual((g.foot(3).y + g.foot(4).y) / 2 - middle.y, 20, accuracy: 0.01, "ein Achtel der Höhe")
    }

    /// Jede Stufe klingt höher als die davor.
    func testEveryStepSoundsHigher() {
        for step in 0..<20 { XCTAssertGreaterThan(AscentTone.frequency(step + 1), AscentTone.frequency(step)) }
        XCTAssertEqual(AscentTone.frequency(7), 2 * AscentTone.frequency(0), accuracy: 0.01)
        XCTAssertLessThan(AscentTone.frequency(60), 4_000)
        let wave = AscentTone.wave(3)
        XCTAssertEqual(wave.count, 44 + 2 * 8_820)
        XCTAssertEqual(String(data: wave.prefix(4), encoding: .ascii), "RIFF")
    }
}
