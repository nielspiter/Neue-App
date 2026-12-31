import CoreGraphics
import PhotoCore
import XCTest
@testable import Zeilenweise

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und „Lesen“ Wort für Wort unter der Handschrift.
@MainActor
final class WordPairsTests: XCTestCase {
    private func page(_ id: String = "wilhelm") throws -> PageText { PageText(try XCTUnwrap(Samples.reading(id)), baseLanguage: "en") }

    private func passage(_ line: Int, in page: PageText) throws -> Passage {
        let lines = page.reading.lines
        let found = try XCTUnwrap(lines.first { $0.line == line })
        return Passage.find(at: found, in: lines) { page.modern($0) }
    }

    private func shown(_ row: WordRow) -> [String] { row.words[row.shown].map(\.text) }

    // MARK: Schalter

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    // MARK: Text

    func testOnlyTheWordsOfTheSentenceAreShown() throws {
        let page = try page()
        let rows = try XCTUnwrap(WordPairs.rows(of: try passage(10, in: page), in: page))
        XCTAssertEqual(rows.map(\.line.line), [9, 10, 11])
        XCTAssertEqual(shown(rows[0]), ["Aber", "wie", "gesagt,"])
        XCTAssertEqual(shown(rows[1]).count, 9)
        XCTAssertEqual(shown(rows[2]), ["sagen,", "so", "bleib", "ich", "zu", "Haus\u{00A0}…"])
    }

    /// Dieselben Wörter wie im bisherigen Aufbau, in jeder Zeile der Beispiele, die sich gegenüberstellen lässt.
    func testRowsSayTheSameAsThePassage() throws {
        var count = 0
        for id in Samples.ids {
            let page = try page(id)
            for line in page.reading.lines {
                let passage = Passage.find(at: line, in: page.reading.lines) { page.modern($0) }
                guard let rows = WordPairs.rows(of: passage, in: page) else { continue }
                count += 1
                let text = rows.flatMap { shown($0) }.joined(separator: " ").replacingOccurrences(of: " [?]", with: "")
                // Ein getrenntes Wort bleibt hier wie im Brief geteilt.
                guard !rows.dropLast().contains(where: { shown($0).last?.hasSuffix("-") == true }) else { continue }
                XCTAssertEqual(text, passage.text, "\(id) \(line.line)")
            }
        }
        XCTAssertGreaterThan(count, 5)
    }

    /// „soviel“ heißt heute „so viel“: dieselben Buchstaben, also ein Wort. Jede andere Abweichung behält den bisherigen Aufbau.
    func testDifferentWordCountKeepsTheOldLayout() throws {
        XCTAssertEqual(WordPairs.aligned("nur so viel, dass", with: "nur soviel, daß")?.map(\.text), ["nur", "so viel,", "dass"])
        XCTAssertNil(WordPairs.aligned("nur so sehr viel", with: "nur soviel"))
        XCTAssertNil(WordPairs.aligned("in baldmöglichst", with: "in bald möglichst"))
        XCTAssertNil(WordPairs.aligned("", with: "Haus"))
        let page = try page("aarau")
        let line = try XCTUnwrap(page.reading.lines.first { $0.line == 7 })
        XCTAssertNil(WordPairs.whole(line, in: page))
    }

    func testUnsureWordKeepsItsSign() throws {
        let page = try page()
        let rows = try XCTUnwrap(WordPairs.rows(of: try passage(8, in: page), in: page))
        let row = try XCTUnwrap(rows.first { $0.line.line == 8 })
        XCTAssertEqual(row.words[1].text, "Heister [?]")
        XCTAssertTrue(row.words[1].isOpen)
        XCTAssertEqual(row.words[1].marks.map(\.range), [0..<7])
        XCTAssertFalse(row.words[0].isOpen)
    }

    func testJoinedWordsMoveTheirMarks() {
        let word = UncertainWord(text: "zu", readings: [], term: "")
        let mark = WordMark(word: word, range: 0..<2, isOpen: true)
        let joined = WordPairs.joined([WordRow.Word(text: "ich"), WordRow.Word(text: "zu", marks: [mark], isOpen: true), WordRow.Word(text: "Haus")])
        XCTAssertEqual(joined.text, "ich zu Haus")
        XCTAssertEqual(joined.marks.map(\.range), [4..<6])
        XCTAssertTrue(joined.isOpen)
    }

    // MARK: Handschrift

    /// Gemessen an Zeile 9 des Beispiels: „Aber wie gesagt,“ hängt zusammen und bleibt eine Spalte.
    func testNarrowGapsStayTogether() {
        let ends: [(CGFloat, CGFloat)] = [(40, 239), (266, 491), (535, 758), (777, 890), (915, 1000), (1008, 1081), (1088, 1321)]
        let words = ends.map { InkWord(start: $0.0, end: $0.1) }
        XCTAssertEqual(WordPairs.groups(words, height: 104, shown: 4..<7), [0..<1, 1..<2, 2..<3, 3..<4, 4..<7])
        XCTAssertEqual(WordPairs.groups(words, height: 104, shown: 5..<7).suffix(2), [4..<5, 5..<7], "am Satzanfang immer getrennt")
    }

    func testDoubtfulWordPlacesAreRefused() {
        let good = [InkWord(start: 0, end: 100), InkWord(start: 130, end: 330), InkWord(start: 360, end: 410)]
        let groups = [0..<1, 1..<2, 2..<3]
        XCTAssertTrue(WordPairs.isSure(good, groups: groups, weights: [4, 8, 2]))
        XCTAssertFalse(WordPairs.isSure(good, groups: groups, weights: [2, 3, 9]), "Breite und Wortlänge passen nicht")
        XCTAssertFalse(WordPairs.isSure(good, groups: groups, weights: [4, 8]))
    }

    /// Zwei Wörter: Ein Strich, der weit hinüberragt, bleibt bei seinem Wort; Reste der Nachbarzeile bleiben weg.
    func testStrokesStayWithTheirWord() throws {
        let width = 300, height = 60
        var mask = [UInt8](repeating: 0, count: width * height)
        func fill(_ xs: Range<Int>, _ ys: Range<Int>) { for y in ys { for x in xs { mask[y * width + x] = 255 } } }
        fill(20..<100, 25..<45)
        fill(94..<100, 6..<25)
        fill(94..<125, 6..<9)
        fill(130..<220, 25..<45)
        fill(60..<66, 0..<3)
        let found = InkWordCut.split(mask, width: width, height: height, places: [20.0...100.0, 130.0...220.0])
        XCTAssertEqual(found.count, 2)
        let first = try XCTUnwrap(found[0]), second = try XCTUnwrap(found[1])
        XCTAssertEqual(first.width, 109, "mit der überstehenden Oberlänge und zwei Bildpunkten Luft")
        XCTAssertEqual(first.top, 4)
        XCTAssertEqual(second.width, 94)
        XCTAssertEqual(second.top, 23)
        let empty = InkWordCut.split(mask, width: width, height: height, places: [20...100, 130...220, 260...290])
        XCTAssertNil(empty[2], "kein Strich an dieser Stelle")
    }

    /// Der gezeigte Satz des Beispiels lässt sich ganz gegenüberstellen.
    func testSampleSentenceIsPaired() async throws {
        let source = try XCTUnwrap(Samples.sources(target: "en").first)
        let page = source.page
        let rows = try XCTUnwrap(WordPairs.rows(of: try passage(10, in: page), in: page))
        let loaded = await InkWordStore.load(rows, of: source)
        let found = try XCTUnwrap(loaded)
        XCTAssertEqual(found.map(\.line.line), [9, 10, 11])
        XCTAssertEqual(found.flatMap(\.columns).map(\.text).joined(separator: " "), rows.flatMap { shown($0) }.joined(separator: " "))
        XCTAssertTrue(found.flatMap(\.columns).allSatisfy { $0.piece.width > 4 && $0.piece.height > 4 })
    }

    // MARK: Maße

    func testColumnsNeverLeaveTheScreen() {
        for limit in [335, 353, 380, 400] as [CGFloat] {
            let ink: [CGFloat] = [28, 40, 60, 160, 300, 12], text: [CGFloat] = [50, 60, 40, 140, 210, 30]
            let zoom = WordPairs.zoom(ink: ink, text: text, limit: limit)
            XCTAssertLessThanOrEqual(zoom * 300, limit + 0.01)
            let drawn: [CGFloat] = zip(ink, text).map { $0 * zoom * WordPairs.squeeze(ink: $0 * zoom, text: $1) }
            let rows = WordPairs.lines(ink: drawn, text: text, limit: limit)
            XCTAssertEqual(rows.flatMap { $0.map(\.index) }, Array(ink.indices), "kein Wort fehlt, die Reihenfolge bleibt")
            for row in rows {
                for (before, slot) in zip(row, row.dropFirst()) {
                    XCTAssertGreaterThanOrEqual(slot.ink - before.ink - drawn[before.index], WordPairs.inkGap - 0.01)
                    XCTAssertGreaterThanOrEqual(slot.text - before.text - text[before.index], WordPairs.textGap - 0.01)
                }
                for slot in row {
                    XCTAssertGreaterThanOrEqual(min(slot.ink, slot.text), -0.01)
                    XCTAssertLessThanOrEqual(max(slot.ink + drawn[slot.index], slot.text + text[slot.index]), limit + 0.51)
                }
            }
        }
        XCTAssertEqual(WordPairs.zoom(ink: [], text: [], limit: 335), 1)
        XCTAssertEqual(WordPairs.squeeze(ink: 100, text: 90), 1)
        XCTAssertEqual(WordPairs.squeeze(ink: 200, text: 40), 0.72)
        XCTAssertTrue(WordPairs.lines(ink: [], text: [], limit: 335).isEmpty)
        XCTAssertEqual(WordPairs.fit(ink: [], texts: [], limit: 335).zoom, 1)
    }

    /// „mir     nichts“: Unter einem breit geschriebenen Wort entsteht keine große Lücke mehr.
    func testWideHandwritingLeavesNoHoleBetweenTheWords() throws {
        let text: [CGFloat] = [28, 42, 70], ink: [CGFloat] = [30, 60, 72]
        let row = try XCTUnwrap(WordPairs.lines(ink: ink, text: text, limit: 380).first)
        XCTAssertEqual(row.count, 3)
        for (before, slot) in zip(row, row.dropFirst()) {
            XCTAssertLessThanOrEqual(slot.text - before.text - text[before.index], 2 * WordPairs.textGap)
        }
    }

    /// Lieber etwas kleinere Handschrift als eine zweite Reihe; reicht das nicht, wird am Satzende umbrochen.
    func testLinesStayInOneRowWhenPossible() {
        let ink: [CGFloat] = [70, 60, 80, 90], text: [CGFloat] = [70, 50, 80, 88]
        let start: CGFloat = WordPairs.zoom(ink: [70, 60, 80, 90, 40], text: [70, 50, 80, 88, 150], limit: 335)
        let fit = WordPairs.fit(ink: [ink, [40]], texts: [[text, [150]]], limit: 335)
        XCTAssertEqual(fit.size, 0)
        XCTAssertLessThan(fit.zoom, start)
        let drawn: [CGFloat] = zip(ink, text).map { $0 * fit.zoom * WordPairs.squeeze(ink: $0 * fit.zoom, text: $1) }
        XCTAssertEqual(WordPairs.lines(ink: drawn, text: text, limit: 335).count, 1)
        let smaller = WordPairs.fit(ink: [[80, 80, 80]], texts: [[[120, 120, 110]], [[102, 102, 94]]], limit: 335)
        XCTAssertEqual(smaller.size, 1, "erst wenn kleinere Handschrift nicht reicht, wird auch der Text kleiner")
        let split = WordPairs.lines(ink: [100, 100, 100, 100], text: [100, 100, 100, 100], limit: 335, stops: [2])
        XCTAssertEqual(split.map { $0.map(\.index) }, [[0, 1], [2, 3]])
    }

    // MARK: Platz über dem festen Knopf

    private let foldGaps: [FoldGap] = [FoldGap(usual: 0), FoldGap(usual: 10, least: 2, most: 26), FoldGap(usual: 14, least: 8, most: 48),
                                       FoldGap(usual: 30, least: 16, most: 64)]

    /// Fehlt für die letzte Zeile nur wenig, rücken die Abstände zusammen und sie steht ganz im Bild.
    func testLastLineFitsWithSmallerGaps() {
        let heights: [CGFloat] = [280, 44, 100, 80]
        let fold: CGFloat = 280 + 44 + 100 + 80 + 54 - 20 + FoldBlocks.edge
        let made = FoldBlocks.arranged(heights, gaps: foldGaps, fold: fold)
        XCTAssertEqual(made.tops[3] + 80, fold - FoldBlocks.edge, accuracy: 0.01)
        XCTAssertGreaterThanOrEqual(made.tops[1] - 280, 2)
    }

    /// Passt sie nicht, verteilt sich der Platz auf die Abstände, und sie beginnt unter dem Knopf.
    func testSpareRoomGoesIntoTheGaps() {
        let heights: [CGFloat] = [280, 44, 100, 80]
        let fold: CGFloat = 280 + 44 + 100 + 24 + 40 + FoldBlocks.edge
        let made = FoldBlocks.arranged(heights, gaps: foldGaps, fold: fold)
        XCTAssertEqual(made.tops[2] + 100, fold - FoldBlocks.edge, accuracy: 0.01, "keine Leere über dem Knopf")
        XCTAssertGreaterThanOrEqual(made.tops[3], fold)
    }

    /// Kein Block nach dem Satz ist je angeschnitten, und keiner liegt auf dem anderen.
    func testNoFollowingLineIsCut() {
        let heights: [CGFloat] = [280, 44, 100, 80]
        for step in 0..<60 {
            let fold: CGFloat = 300 + CGFloat(step) * 8
            let made = FoldBlocks.arranged(heights, gaps: foldGaps, fold: fold)
            for index in 2..<4 {
                let bottom: CGFloat = made.tops[index] + heights[index]
                XCTAssertTrue(bottom <= fold - FoldBlocks.edge + 0.01 || made.tops[index] >= fold, "\(fold)")
            }
            for index in 1..<4 { XCTAssertGreaterThanOrEqual(made.tops[index], made.tops[index - 1] + heights[index - 1]) }
        }
    }

    /// Kleines iPhone, nur der Satz passt: „Weiterlesen“ bleibt am Satz und rückt nicht an den Knopf.
    func testForwardStaysWithTheSentence() {
        let made = FoldBlocks.arranged([280, 44, 100, 80], gaps: foldGaps, fold: 280 + 44 + 90)
        XCTAssertEqual(made.tops[1], 290, accuracy: 0.01)
    }
}
