import CoreGraphics
import PhotoCore
import SwiftUI
import XCTest
@testable import Zeilenweise

/// Neue Gestaltung der Lesung: Wort unter Wort.
@MainActor
final class WordPageTests: XCTestCase {
    private func page(_ id: String = "wilhelm") throws -> PageText { PageText(try XCTUnwrap(Samples.reading(id)), baseLanguage: "en") }

    private func column(_ text: String, line: ReadLine, starts: Bool = false) -> WordFlow.Column {
        let piece = InkPiece(image: UIImage(), width: 10, height: 10, top: 0, full: 100)
        return WordFlow.Column(id: text, line: line, text: text, marks: [], isOpen: false, piece: piece, base: 10, startsLine: starts)
    }

    // MARK: „13 von 14 Zeilen sicher gelesen“

    func testSureLinesComeFromTheReading() throws {
        var page = try page()
        XCTAssertEqual(page.reading.lines.filter(page.isSure).count, 13)
        XCTAssertEqual(page.sureNote, T("reading.sure", 13, 14))
        let line = try XCTUnwrap(page.reading.lines.first { $0.line == 8 })
        XCTAssertFalse(page.isSure(line))
        page.choose("Meister", line: line, word: line.uncertainWords[0])
        XCTAssertTrue(page.isSure(line), "vom Nutzer geklärt")
    }

    func testGapsAndDoubtfulLinesAreNotSure() throws {
        func line(_ number: Int, _ text: String, _ legibility: Legibility) -> ReadLine {
            ReadLine(page: 1, line: number, top: 0.1, bottom: 0.2, original: text, modern: text, translation: "", legibility: legibility)
        }
        var reading = try XCTUnwrap(Samples.reading("wilhelm"))
        reading.lines = [line(1, "Lieber [...]", .unsure), line(2, "Mutter will", .unsure), line(3, "", .sure), line(4, "Dein Karl", .sure)]
        let page = PageText(reading, baseLanguage: "en")
        XCTAssertEqual(page.reading.lines.map(page.isSure), [false, false, false, true])
        XCTAssertEqual(PageCheck.all(in: page).map(\.line.line), [1, 2])
        XCTAssertNil(WordPairs.whole(reading.lines[1], in: page), "Der Hinweis der Zeile bleibt sichtbar")
        reading.lines = [line(1, "Dein Karl", .sure)]
        XCTAssertEqual(PageText(reading, baseLanguage: "en").sureNote, T("reading.sure.one"))
        reading.lines = [line(1, "Dein Karl", .unsure)]
        XCTAssertEqual(PageText(reading, baseLanguage: "en").sureNote, T("line.unsure"))
    }

    func testTheUnsureWordIsNamed() throws {
        let checks = PageCheck.all(in: try page())
        XCTAssertEqual(checks.map(\.title), [T("check.word", "Heister")])
        XCTAssertEqual(checks.first?.line.line, 8)
    }

    // MARK: Reihen

    func testRowsNeverLeaveTheScreenAndKeepTheOrder() {
        let ink: [CGFloat] = [110, 140, 134, 70, 115, 335, 20], text: [CGFloat] = [66, 90, 69, 34, 74, 200, 90]
        for limit in [335, 380] as [CGFloat] {
            let rows = WordFlow.flow(ink: ink, text: text, limit: limit)
            XCTAssertEqual(rows.flatMap { $0.map(\.index) }, Array(ink.indices))
            for row in rows {
                XCTAssertEqual(row.first?.x, 0)
                for slot in row { XCTAssertLessThanOrEqual(slot.x + max(ink[slot.index], text[slot.index]), limit + 0.5) }
                for (before, slot) in zip(row, row.dropFirst()) {
                    XCTAssertGreaterThanOrEqual(slot.x - before.x, max(ink[before.index] + WordFlow.inkGap, text[before.index] + WordFlow.textGap) - 0.01)
                }
            }
        }
        XCTAssertTrue(WordFlow.flow(ink: [], text: [], limit: 335).isEmpty)
        XCTAssertEqual(WordFlow.zoom(ink: 0, text: 10, limit: 335), 2)
        XCTAssertEqual(WordFlow.zoom(ink: 100, text: 1000, limit: 335), 2.4)
    }

    func testANewSentenceBeginsANewRow() throws {
        let line = try page().reading.lines[0]
        let columns = [column("will", line: line, starts: true), column("fahren.", line: line), column("Für", line: line)]
        XCTAssertEqual(WordFlow.sentences(columns).map { $0.map(\.text) }, [["will", "fahren."], ["Für"]])
        XCTAssertTrue(WordFlow.endsSentence("Heister. [?]"))
        for text in ["Dr.", "F.", "1864.", "Haus;", "so viel,"] { XCTAssertFalse(WordFlow.endsSentence(text), text) }
    }

    /// Ohne gefundene Wörter steht jede Zeile ganz da, keine fehlt.
    func testLinesWithoutPairsStayWhole() throws {
        let page = try page()
        let items = WordFlow.items(page, pairs: [:], zoom: 2, limit: 380) { CGFloat($0.count * 12) }
        XCTAssertEqual(items.map(\.id), page.reading.lines.map { "zeile-\($0.id)" })
    }

    /// Die ersten Zeilen des Beispiels stehen Wort unter Wort da, kein Wort fehlt.
    func testTheSampleBeginsWordUnderWord() async throws {
        let source = try XCTUnwrap(Samples.sources(target: "en").first)
        var pairs: [String: InkWordStore.Entry] = [:]
        for line in source.page.reading.lines.prefix(2) {
            let row = try XCTUnwrap(WordPairs.whole(line, in: source.page))
            let entry = await InkWordStore.whole(row, of: source)
            pairs[line.id] = try XCTUnwrap(entry, "Zeile \(line.line)")
        }
        let font = WordUnder.font()
        let items = WordFlow.items(source.page, pairs: pairs, zoom: 2.3, limit: 380) { WordUnder.width($0, font) }
        var rows: [WordFlow.Row] = []
        for item in items { if case .row(let row) = item { rows.append(row) } }
        let words = rows.flatMap(\.columns).map(\.text)
        XCTAssertEqual(words.prefix(6), ["Lieber", "Wilhelm,", "Mutter", "will", "fahren.", "Für"])
        XCTAssertTrue(words.contains("so viel,"))
        XCTAssertEqual(rows.first?.spoken, "Lieber Wilhelm, Mutter will fahren.")
        XCTAssertEqual(rows.flatMap(\.columns).filter(\.startsLine).map(\.line.line), [1, 2])
    }

    /// Die Angabe unten nennt die Briefzeilen, deren Reihen dastehen, und läuft beim Rollen mit.
    func testTheSightNamesTheLinesOnScreen() throws {
        let lines = try page().reading.lines
        func frames(_ offset: CGFloat) -> [LineFrame] {
            lines.enumerated().map { LineFrame(id: $1.id, top: CGFloat($0) * 100 + 90 - offset, bottom: CGFloat($0) * 100 + 190 - offset) }
        }
        let place = try XCTUnwrap(WordSight.place(frames(0), fold: 300, lines: lines))
        XCTAssertEqual([place.first.line, place.last.line], [1, 2])
        let later = try XCTUnwrap(WordSight.place(frames(330), fold: 300, lines: lines))
        XCTAssertEqual([later.first.line, later.last.line], [3, 5])
        XCTAssertNil(WordSight.place([], fold: 300, lines: lines))

        let sight = WordSight()
        sight.update(SightFrames(lines: frames(0)), fold: 300, lines: lines)
        XCTAssertEqual(sight.text, T("sight.lines", 1, 2, 14))
        XCTAssertTrue(sight.goesOn)
        XCTAssertFalse(sight.isRolled)
        sight.update(SightFrames(offset: 1200, lines: frames(1200)), fold: 300, lines: lines)
        XCTAssertFalse(sight.goesOn, "Die letzte Zeile ist zu sehen")
        XCTAssertTrue(sight.isRolled)
    }

    /// Eine Briefzeile, die über zwei Reihen läuft, gilt auch in der zweiten als sichtbar.
    func testALineOnTwoRowsCountsOnBoth() throws {
        let lines = try page().reading.lines
        let frames = [LineFrame(id: lines[1].id, top: -100, bottom: -5), LineFrame(id: lines[1].id, top: 5, bottom: 100), LineFrame(id: lines[2].id, top: 110, bottom: 205)]
        let place = try XCTUnwrap(WordSight.place(frames, fold: 210, lines: lines))
        XCTAssertEqual([place.first.line, place.last.line], [2, 3])
    }

    /// Über der Leiste endet der Text an einer ganzen Zeile.
    func testThePageEndsAtAWholeLine() {
        let text = SightFrames.Span(top: 200, bottom: 320, line: 24)
        XCTAssertEqual(WordSight.cover([text], fold: 260), 12, accuracy: 0.01)
        XCTAssertEqual(WordSight.cover([text], fold: 330), 0)
        XCTAssertEqual(WordSight.cover([text], fold: 190), 0)
        XCTAssertEqual(WordSight.cover([text], fold: 210), 10, accuracy: 0.01)
        XCTAssertEqual(WordSight.cover([SightFrames.Span(top: 240, bottom: 270)], fold: 260), 20, accuracy: 0.01)
        XCTAssertEqual(WordSight.cover([], fold: 260), 0)
    }

    /// In der Übersetzung steht die Handschrift des ersten Satzes in denselben Reihen da, ohne das Wort des nächsten Satzes.
    func testTheTranslationShowsTheSameHandwriting() async throws {
        let source = try XCTUnwrap(Samples.sources(target: "en").first)
        let text = source.page
        let blocks = Passage.blocks(of: text.reading.lines, translation: { text.line($0, language: "en").translation }, source: { text.modern($0) })
        let block = try XCTUnwrap(blocks.first)
        XCTAssertNil(WordFlow.inkRows(block.lines, of: block, in: text, pairs: [:], zoom: 2, limit: 335))
        var pairs: [String: InkWordStore.Entry] = [:]
        for line in block.lines {
            let row = try XCTUnwrap(WordPairs.whole(line, in: text))
            let entry = await InkWordStore.whole(row, of: source)
            pairs[line.id] = try XCTUnwrap(entry)
        }
        let rows = try XCTUnwrap(WordFlow.inkRows(block.lines, of: block, in: text, pairs: pairs, zoom: 2, limit: 335))
        let words = rows.flatMap(\.columns).map(\.text)
        XCTAssertEqual(words.first, "Lieber")
        XCTAssertEqual(words.last, "fahren.")
        XCTAssertGreaterThan(rows.count, 1, "umbrochen statt winzig")
    }
}
