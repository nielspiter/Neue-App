import XCTest
import SwiftUI
import UIKit
@testable import Notenpult

/// Runde 11: Beim Start springt nichts, die Antwort nach dem Urteil bricht nicht um, große Taktzahlen und Klammern vor der Zeile.
@MainActor
final class RundeElfTests: XCTestCase {
    private let languages = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
    private let phones = [(CGFloat(375), CGFloat(647)), (375, 728), (390, 763), (393, 759), (402, 778), (414, 814), (440, 860)]

    private func text(_ key: String, _ language: String) throws -> String {
        let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language), bundle = try XCTUnwrap(Bundle(path: path))
        let text = bundle.localizedString(forKey: key, value: nil, table: nil)
        XCTAssertNotEqual(text, key, language)
        return text
    }

    /// Vor dem Start und beim Spielen: gleich große Reihen, gleicher Abstand, dieselben Reihen zuerst; alles hat Platz.
    func testRowsDoNotJumpOnStart() throws {
        let ready = SheetStraightener.prepare([try XCTUnwrap(DemoContent.photo)], piece: DemoContent.etude(now: Date(), practiced: true))
        var sheets: [(staves: SheetStaves, size: CGSize)] = try ready.piece.sections.map {
            let picture = SheetPicture(try XCTUnwrap(SectionCrop.crop(ready.photos[0], try XCTUnwrap($0.area))))
            return (staves: picture.staves, size: picture.size)
        }
        // Hohe Zeilen mit einem langen Takt: Damit er ganz auf eine Seite passt, werden die Noten kleiner, und dafür zählt die Höhe
        // vor dem Start. Zählte die Höhe beim Spielen, wären sie dort größer.
        let long = StaffLine(pitch: 0.008, left: 0.05, right: 0.95, bars: [], free: [0.14, 0.27, 0.4, 0.53, 0.66, 0.79, 0.92],
                             ink: [ClosedRange<Double>?](repeating: 0.1...0.9, count: 120))
        sheets.append((staves: SheetStaves(systems: [0...0.5, 0.5...1], left: 0.05, right: 0.95, lines: [long, long]), size: CGSize(width: 1000, height: 320)))
        for sheet in sheets {
            let page = [sheet]
            for (width, height) in phones {
                let m = PracticeMeasures(height: height, isSmall: height < 700)
                for title in [CGFloat(34), 56] {
                    let rest = m.limit(title: title), play = m.playing(title: title, isWhole: false)
                    XCTAssertGreaterThan(play, rest, "Beim Spielen ist nie weniger Platz")
                    let still = NotePages(page, width: width, limit: rest, keepsBars: true), live = NotePages(page, width: width, limit: play, resting: rest, keepsBars: true)
                    XCTAssertEqual(still.rows, live.rows, "gleich groß, \(width) × \(height)")
                    let first = try XCTUnwrap(still.windows.first), now = try XCTUnwrap(live.windows.first)
                    XCTAssertEqual(first.lowerBound, now.lowerBound)
                    XCTAssertGreaterThanOrEqual(now.count, first.count, "unten kommen nur Reihen dazu")
                    let gap = min(still.gap(limit: rest), live.gap(limit: play))
                    XCTAssertGreaterThanOrEqual(gap, NoteRows.gap)
                    XCTAssertLessThanOrEqual(still.height(gap: gap), rest + 0.01)
                    XCTAssertLessThanOrEqual(live.height(gap: gap), play + 0.01)
                    let free: CGFloat = play - live.height(gap: gap), beats = m.beatsHeight(free: free)
                    XCTAssertLessThanOrEqual(beats, m.beats + free + 0.01, "Die Taktlinie nimmt nur, was frei ist")
                    XCTAssertLessThanOrEqual(beats, 220)
                }
            }
        }
    }

    /// In der hohen Taktlinie bleibt die größere Note auch im Sprung im Rahmen.
    func testTallBeatLineKeepsTheNoteInside() {
        for height in stride(from: CGFloat(137), through: 220, by: 1) {
            for count in [1, 2, 3, 4, 6, 9, 12, 16] {
                let g = BeatLineGeometry(count: count, size: CGSize(width: 190, height: height), thickness: 4, digits: 15, tallest: 150, air: 28)
                for share in stride(from: 0.0, through: 1, by: 0.05) {
                    XCTAssertGreaterThanOrEqual(g.foot(BeatMoment(beat: 0, share: share), leap: 0.2).y - g.noteHeight, -0.01, "\(height), \(count) Schläge")
                }
            }
        }
    }

    /// Nach dem Urteil: eine Zeile in jeder Sprache, neben „Fertig“, auch auf dem kleinen iPhone. Zwei Zeilen klebten am Titel.
    func testAnswerStaysOnOneLine() throws {
        for language in languages {
            let room: CGFloat = 375 - 2 * Stil.margin - 12 - TextFit.width(try text("practice.finish", language), 17)
            for key in ["practice.fb.up", "practice.fb.again", "practice.fb.down", "practice.fb.clean"] {
                let line = String(format: try text(key, language), 120)
                XCTAssertTrue(line.contains("120"), line)
                XCTAssertLessThanOrEqual(TextFit.width(line, 15), room, "\(language): \(line)")
            }
        }
    }

    /// K1: Eine große dreistellige Taktzahl ganz links vor der Zeile bleibt ganz, mit und ohne Strich am Anfang.
    func testWideNumbersKeepEveryDigit() throws {
        for opening in [false, true] {
            for high in [18, 22, 26] {
                var sheet = DotSheet(height: 420)
                let left = DotSheet.left - DotSheet.width("225", high: high) - 3
                sheet.line(200, systems: 1, opening: opening)
                sheet.number("225", x: left, top: 160, high: high)
                let line = try XCTUnwrap(SheetStaves(sheet.map).lines.first)
                XCTAssertEqual(line.barCount, 4)
                let from: Double = line.number?.left ?? line.left - line.overhang
                XCTAssertLessThanOrEqual(from * 1200, Double(left) + 1, "Strich \(opening), Höhe \(high)")
                XCTAssertEqual(line.number == nil, opening, "Mit Strich bleibt sie stehen")
            }
        }
    }

    /// Reicht der Druck links weiter als jede Taktzahl, ist es Text und wird nicht verschoben.
    func testNamesBesideTheLineStay() throws {
        var sheet = DotSheet(height: 420)
        sheet.line(200, systems: 1, opening: false)
        sheet.number("88888888", x: 2, top: 170, high: 20)
        let line = try XCTUnwrap(SheetStaves(sheet.map).lines.first)
        XCTAssertNil(line.number)
        XCTAssertLessThanOrEqual(line.overhang * 1200, 3 * Double(DotSheet.pitch) + 1)
    }

    /// K2: Klammer und Taktzahl darüber sehen zusammen aus wie Notenlinien. Die Zeile beginnt trotzdem am Strich und hat vier Takte.
    func testBraceIsNotTheStartOfTheLine() {
        for wide in [14, 20, 26] {
            for high in [16, 24] {
                var sheet = DotSheet(height: 900)
                let left = DotSheet.left - 6 - wide
                for (index, number) in ["17", "21"].enumerated() {
                    let top = 160 + index * 380
                    sheet.line(top, systems: 2, opening: true)
                    sheet.brace(top, systems: 2, x: left, wide: wide)
                    sheet.number(number, x: left - 2, top: top - high - 2, high: high)
                }
                let lines = SheetStaves(sheet.map).lines
                XCTAssertEqual(lines.map(\.barCount), [4, 4], "Klammer \(wide), Zahl \(high)")
                for line in lines { XCTAssertEqual(line.left * 1200, Double(DotSheet.left), accuracy: 3, "Klammer \(wide), Zahl \(high)") }
            }
        }
    }

    /// Datum und Zahlen folgen der Sprache der Texte, die Region bleibt.
    func testDatesFollowTheTexts() {
        let swedish = Locale(identifier: "sv_SE"), german = Locale(identifier: "de_AT")
        XCTAssertEqual(AppSprache.locale(code: "en", isSystem: true, device: swedish).language.languageCode?.identifier, "en")
        XCTAssertEqual(AppSprache.locale(code: "en", isSystem: true, device: swedish).region?.identifier, "SE")
        XCTAssertEqual(AppSprache.locale(code: "de", isSystem: true, device: german), german)
        XCTAssertEqual(AppSprache.locale(code: "fr", isSystem: false, device: german).language.languageCode?.identifier, "fr")
    }

    /// Mit dem Foto geht eine zufällige Geräte-Kennung an den Dienst: Das steht in der Datenschutz-Angabe.
    func testPrivacyManifestNamesTheDeviceID() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let list = try XCTUnwrap(try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let types = try XCTUnwrap(list["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        let entry = try XCTUnwrap(types.first { $0["NSPrivacyCollectedDataType"] as? String == "NSPrivacyCollectedDataTypeDeviceID" })
        XCTAssertEqual(entry["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
        XCTAssertEqual(entry["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
    }
}

/// Ein Blatt aus lauter Rechtecken, Punkt für Punkt: überall gleich, ohne Schrift und ohne Weichzeichnen.
struct DotSheet {
    static let left = 130
    static let pitch = 15
    let width = 1200
    let height: Int
    private(set) var pixels: [UInt8]

    init(height: Int) {
        self.height = height
        pixels = [UInt8](repeating: 245, count: 1200 * height)
    }

    var map: GrayMap { GrayMap(width: width, height: height, pixels: pixels) }

    mutating func box(_ x: Int, _ y: Int, _ w: Int, _ h: Int) {
        for row in max(0, y)..<min(height, y + h) { for column in max(0, x)..<min(width, x + w) { pixels[row * width + column] = 20 } }
    }

    /// Eine Zeile aus `systems` Systemen mit vier Takten.
    mutating func line(_ top: Int, systems: Int, opening: Bool) {
        let left = Self.left, p = Self.pitch, right = 1140, deep = (systems - 1) * 9 * p + 4 * p + 2
        for system in 0..<systems {
            let y = top + system * 9 * p
            for i in 0..<5 { box(left, y + i * p, right - left, 2) }
            box(left + 30, y - 20, 5, 100)
            // Noten: Kopf und Hals.
            for bar in 0..<4 { for note in 0..<3 {
                let x = left + 80 + bar * 240 + note * 55
                box(x, y + p * (note + 1) - 5, 16, 11)
                box(x + 14, y + p * (note + 1) - 45, 2, 45)
            } }
        }
        for bar in 1...4 { box(bar == 4 ? right - 2 : left + 60 + bar * 240, top, 2, deep) }
        if opening { box(left, top, 2, deep) }
    }

    /// Eine geschweifte Klammer vor der Zeile, `wide` breit.
    mutating func brace(_ top: Int, systems: Int, x: Int, wide: Int) {
        let deep = (systems - 1) * 9 * Self.pitch + 4 * Self.pitch
        for y in 0..<deep {
            let share = abs(Double(2 * y - deep) / Double(deep))
            box(x + Int(Double(wide - 5) * share), top + y, 5, 1)
        }
    }

    /// Ziffern wie auf einer Uhr aus waagrechten und senkrechten Strichen, `high` hoch.
    mutating func number(_ text: String, x: Int, top: Int, high: Int) {
        let wide = high * 6 / 10, thick = 3, half = high / 2
        for (i, digit) in text.enumerated() {
            let left = x + i * (wide + 4)
            func has(_ list: String) -> Bool { list.contains(digit) }
            if has("02356789") { box(left, top, wide, thick) }
            if has("2345689") { box(left, top + half - 1, wide, thick) }
            if has("0235689") { box(left, top + high - thick, wide, thick) }
            if has("045689") { box(left, top, thick, half) }
            if has("01234789") { box(left + wide - thick, top, thick, half) }
            if has("0268") { box(left, top + half, thick, high - half) }
            if has("013456789") { box(left + wide - thick, top + half, thick, high - half) }
        }
    }
    static func width(_ text: String, high: Int) -> Int { text.count * (high * 6 / 10 + 4) - 4 }
}
