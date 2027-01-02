import SwiftData
import XCTest
@testable import Zeilenweise

/// Beispiele, Satz zum Weiterlesen, Namen und Daten, Ersatzweg für den Zeilenschnitt.
@MainActor
final class SampleTests: XCTestCase {
    private func german(_ work: () throws -> Void) rethrows {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { AppLang.choose(before ?? AppLang.system) }
        AppLang.choose("de")
        try work()
    }

    private func source(_ id: String) throws -> PageSource { try XCTUnwrap(Samples.sources(target: "en").first { $0.sampleID == id }) }

    // MARK: Beispiele

    func testSamplesAreCompleteInEveryLanguage() throws {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { AppLang.choose(before ?? AppLang.system) }
        for code in AppLang.codes {
            AppLang.choose(code)
            let all = Samples.sources(target: code)
            XCTAssertEqual(all.map(\.sampleID), Samples.ids)
            for source in all {
                let reading = source.page.reading
                XCTAssertEqual(source.page.baseLanguage, code == "de" ? Samples.language : code, source.sampleID)
                XCTAssertEqual(source.images().count, 1, source.sampleID)
                XCTAssertTrue(source.isSample)
                let texts = [reading.title, reading.summary] + reading.people.map(\.role) + reading.terms.map(\.meaning)
                XCTAssertFalse(texts.contains { $0.isEmpty || $0.hasPrefix("demo.") }, "\(code) \(source.sampleID)")
                XCTAssertTrue(reading.lines.allSatisfy { !$0.translation.isEmpty })
            }
        }
    }

    /// Der Satz unter der alten Zeile wechselt mit der Zielsprache.
    func testTargetSampleFollowsTheLanguage() throws {
        let expected = ["de": "Lieber Wilhelm, Mutter will fahren.", "en": "Dear Wilhelm, Mother wants to go.", "fr": "Cher Wilhelm, Maman veut partir."]
        var all = Set<String>()
        for code in AppLang.codes {
            let text = Samples.firstSentence(of: try XCTUnwrap(Samples.source("wilhelm", target: code)), in: code)
            XCTAssertTrue(text.hasSuffix("."), "\(code): \(text)")
            if let known = expected[code] { XCTAssertEqual(text, known) }
            all.insert(text)
        }
        XCTAssertEqual(all.count, AppLang.codes.count)
    }

    func testEverySampleHasItsCredit() {
        XCTAssertEqual(CreditsView.credits.map(\.id), Samples.ids)
        XCTAssertTrue(CreditsView.credits.allSatisfy { URL(string: $0.link) != nil && $0.license.contains("CC BY 4.0") })
    }

    /// `-seedDemo YES` ersetzt vorhandene Beispiele, eigene Seiten bleiben.
    func testSeedingLeavesOwnPagesAlone() throws {
        let container = try ModelContainer(for: SavedDocument.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        ScreenshotSupport.seed(context: context)
        try context.save()
        let all = try context.fetch(FetchDescriptor<SavedDocument>())
        XCTAssertEqual(Set(all.map(\.sampleID)), Set(Samples.ids))
        XCTAssertTrue(all.allSatisfy { $0.person.isEmpty }, "Beispiele stehen nie als eigene Familie da")
        let last = try XCTUnwrap(all.max { $0.lastOpened < $1.lastOpened })
        XCTAssertEqual(last.sampleID, "wilhelm")
        XCTAssertEqual(last.lastLine, 10)
        let own = SavedDocument(reading: try XCTUnwrap(Samples.reading("aarau")), pages: [], targetLanguage: "en")
        XCTAssertTrue(own.sampleID.isEmpty)
        XCTAssertFalse(try XCTUnwrap(PageSource(own)).isSample)
    }

    // MARK: Satz zum Weiterlesen

    func testPassageIsAWholeSentence() throws {
        let page = try source("wilhelm").page
        let lines = page.reading.lines
        let tenth = Passage.find(at: lines[9], in: lines) { page.modern($0) }
        XCTAssertEqual(tenth.text.replacingOccurrences(of: "\u{00A0}", with: " "),
                       "Aber wie gesagt, du hast die Wahl. Lässt du mir nichts Bestimmtes sagen, so bleib ich zu Haus …")
        XCTAssertEqual(tenth.window.map(\.line), [9, 10, 11])
        let first = Passage.find(at: lines[0], in: lines) { page.modern($0) }
        XCTAssertEqual(first.text, "Lieber Wilhelm, Mutter will fahren.")
        XCTAssertTrue(first.window.contains(lines[0]))
        XCTAssertEqual(first.window.map(\.line), [1], "Nur Zeilen, die auch im Text stehen")
        // Die Überschrift „Conclusum“ gehört nicht zum Satz darunter.
        let minutes = try source("greifswald").page
        let second = Passage.find(at: minutes.reading.lines[1], in: minutes.reading.lines) { minutes.modern($0) }
        XCTAssertTrue(second.text.hasPrefix("Es sollen die Globen") && second.text.hasSuffix("werden."), second.text)
    }

    /// Hervorgehoben sind genau die Wörter, die darunter stehen, in jeder Sprache.
    func testHighlightMatchesTheTextInEveryLanguage() async throws {
        for code in AppLang.codes {
            let letter = try XCTUnwrap(Samples.source("wilhelm", target: code))
            let shown: ShownText = code == "de" ? .modern : .translation(code)
            let lines = letter.page.reading.lines
            let passage = Passage.find(at: lines[9], in: lines) { shown.text($0, in: letter.page) }
            XCTAssertEqual(passage.window.map(\.line), [9, 10, 11], code)
            let start = try XCTUnwrap(passage.start, code), end = try XCTUnwrap(passage.end, code)
            XCTAssertEqual([start.line.line, end.line.line], [9, 11], code)
            // „darauf rechnet Mutter auch.“ | „Aber …“ und „sagen, so bleib ich zu Haus;“ | „mache …“
            XCTAssertEqual(Passage.words(before: start, in: lines), 4, code)
            XCTAssertEqual(Passage.words(before: end, in: lines), 6, code)
            XCTAssertEqual(CutStore.measured(start, in: letter), 0.673, code)
            XCTAssertEqual(CutStore.measured(end, in: letter), 0.597, code)
            // Dasselbe ohne Messwerte, wie bei einer eigenen Seite.
            let own = PageSource(id: "own-\(code)", title: "", page: letter.page) { letter.images() }
            let found = await CutStore.place(of: start, in: own)
            XCTAssertEqual(try XCTUnwrap(found), 0.673, accuracy: 0.03, code)
        }
    }

    func testMeasuredSentenceEndsBelongToTheirLines() throws {
        for (id, rows) in Samples.sentenceEnds {
            let lines = try source(id).page.reading.lines
            for (row, ends) in rows {
                let line = try XCTUnwrap(lines.first { $0.line == row })
                let spot = Passage.Spot(line: line, number: ends.count, count: ends.count)
                XCTAssertNotNil(Passage.words(before: spot, in: lines), "\(id) \(row)")
            }
        }
    }

    func testEveryCoverIsCut() async throws {
        for id in Samples.ids {
            let page = try source(id)
            let made = await CutStore.cover(page)
            XCTAssertEqual(try XCTUnwrap(made, id).aspect, PaperCut.coverAspect, accuracy: 0.1, id)
        }
    }

    func testPlaceNamesAllLinesOfThePassage() throws {
        try german {
            let lines = try source("wilhelm").page.reading.lines
            XCTAssertEqual(HomeView.place(of: Passage(text: "", line: lines[9], window: Array(lines[8...10])), in: lines), "Original: Zeile 9–11 von 14")
            XCTAssertEqual(HomeView.place(of: Passage(text: "", line: lines[0], window: [lines[0]]), in: lines), "Zeile 1 von 14")
        }
    }

    func testLongSentenceStartsAtItsBeginning() throws {
        let page = try source("aarau").page
        let lines = page.reading.lines
        let third = Passage.find(at: lines[2], in: lines) { page.modern($0) }
        XCTAssertTrue(third.text.hasPrefix("Vor dritthalb Wochen besuchte mich Herr Dr. Schmidlin"), third.text)
        XCTAssertTrue(third.text.hasSuffix("…"), third.text)
    }

    func testPassageNeverLeavesTheOriginalLines() throws {
        for id in Samples.ids {
            let page = try source(id).page
            let lines = page.reading.lines
            for line in lines {
                let passage = Passage.find(at: line, in: lines) { page.modern($0) }
                XCTAssertFalse(passage.text.isEmpty, "\(id) \(line.line)")
                XCTAssertTrue(passage.window.contains(line), "\(id) \(line.line)")
                XCTAssertLessThanOrEqual(passage.window.count, Passage.maxLines)
            }
        }
    }

    /// „Zeile ändern“ zeigt zur achten Zeile den ganzen englischen Satz.
    func testWholeSentenceOfTheEighthLine() throws {
        let page = try source("wilhelm").page
        let lines = page.reading.lines
        let passage = Passage.find(at: lines[7], in: lines) { page.line($0, language: "en").translation }
        XCTAssertEqual(passage.text, "It would be kind of you to be here at four if Miss Heister does not come.")
        XCTAssertEqual(passage.window.map(\.line), [7, 8])
    }

    // MARK: Satzblöcke der Übersetzung

    private func blocks(_ page: PageText, _ language: String) -> [SentenceBlock] {
        Passage.blocks(of: page.reading.lines, translation: { page.line($0, language: language).translation }, source: { page.modern($0) })
    }

    private func rows(_ blocks: [SentenceBlock]) -> [[Int]] { blocks.map { $0.lines.map(\.line) } }

    private func blocks(_ texts: [String], source: [String]? = nil) -> [SentenceBlock] {
        let lines = texts.enumerated().map { index, text in
            ReadLine(page: 1, line: index + 1, top: 0.1 * Double(index), bottom: 0.1 * Double(index + 1), original: source?[index] ?? "alt",
                     modern: source?[index] ?? "alt", translation: text, legibility: .sure)
        }
        return Passage.blocks(of: lines, translation: { $0.translation }, source: { $0.modern })
    }

    func testTranslationStandsInWholeSentences() throws {
        let letter = blocks(try source("aarau").page, "en")
        XCTAssertEqual(rows(letter), [[1], [2], [3, 4, 5, 6], [6, 7, 8], [8, 9, 10, 11]])
        XCTAssertEqual(letter[0].text, "Aarau, 6 March 1864.")
        XCTAssertEqual(letter[1].text, "Most esteemed Sir,")
        XCTAssertTrue(letter[2].text.hasPrefix("Two and a half weeks ago Dr. Schmidlin") && letter[2].text.hasSuffix("on Gotthard matters."), letter[2].text)
        XCTAssertTrue(letter[3].text.contains("it was impossible to take part"), letter[3].text)
        XCTAssertEqual(letter.map { $0.anchor?.line }, [1, 2, 3, 7, 9])
        XCTAssertEqual(letter[2].end?.number, 1)
        XCTAssertEqual(letter[3].start?.line.line, 6)
        XCTAssertNil(letter[2].start)

        let fanny = blocks(try source("wilhelm").page, "en")
        XCTAssertEqual(rows(fanny), [[1], [1, 2, 3, 4], [4, 5, 6, 7], [7, 8], [9, 10, 11], [11, 12, 13], [13, 14]])
        XCTAssertEqual(fanny[3].text, "It would be kind of you to be here at four if Miss Heister does not come.")
        // Der sehr lange Satz ist nach einem Komma geteilt, nicht mitten im Gedanken.
        XCTAssertTrue(fanny[1].text.hasSuffix("at least following,\u{00A0}…"), fanny[1].text)
        XCTAssertTrue(fanny[2].text.hasPrefix("…\u{00A0}I shall on no account go too"), fanny[2].text)
        XCTAssertNil(fanny[2].start, "Keine Satzgrenze: nichts tritt zurück")
    }

    /// In jeder Sprache steht jede Zeile da, jeder Block hat eine eigene, und kein Wort geht verloren.
    func testBlocksKeepEveryLineAndWord() throws {
        for code in AppLang.codes where code != "de" {
            for id in Samples.ids {
                let page = try XCTUnwrap(Samples.source(id, target: code)).page
                let all = blocks(page, code)
                XCTAssertEqual(all.map(\.id), Array(all.indices))
                XCTAssertEqual(Set(all.flatMap { $0.lines.map(\.id) }), Set(page.reading.lines.map(\.id)), "\(code) \(id)")
                XCTAssertTrue(all.allSatisfy { (1...SentenceBlock.maxLines).contains($0.lines.count) && $0.anchor != nil }, "\(code) \(id)")
                let shown = all.map(\.text).joined(separator: " ").filter { $0.isLetter || $0.isNumber }
                let given = page.reading.lines.map(\.translation).joined().filter { $0.isLetter || $0.isNumber }
                XCTAssertEqual(shown, given, "\(code) \(id)")
            }
        }
    }

    func testAbbreviationsDoNotEndABlock() {
        XCTAssertEqual(rows(blocks(["We met Dr.", "Schmidlin on the 6.", "March."])), [[1, 2, 3]])
        XCTAssertEqual(rows(blocks(["We met him.", "He was well."])), [[1], [2]])
        // Der Brief beendet den Satz, die Übersetzung schreibt nur ein Komma.
        XCTAssertEqual(rows(blocks(["Dear Sir,", "Two weeks ago"], source: ["Herr!", "Vor zwei Wochen"])), [[1], [2]])
        XCTAssertEqual(rows(blocks(["Dear Sir,", "two weeks ago"], source: ["Herr!", "vor zwei Wochen"])), [[1, 2]])
    }

    func testVeryLongSentencesAreLimited() {
        let all = blocks([String](repeating: "word after word without an end", count: 10))
        XCTAssertEqual(rows(all), [[1, 2, 3, 4], [5, 6, 7, 8], [9, 10]])
        XCTAssertTrue(all[0].text.hasSuffix("…") && all[1].text.hasPrefix("…") && !all[2].text.hasSuffix("…"))
        XCTAssertEqual(rows(blocks(["one two", "three", "four", "impos-", "sible five"])), [[1, 2, 3], [4, 5]], "Nie mitten im Wort geteilt")
    }

    /// Heutiges Deutsch steht satzweise da, und ein unsicheres Wort ist auch dort an der richtigen Stelle markiert.
    func testModernGermanIsShownInSentencesWithItsMarks() throws {
        let page = try XCTUnwrap(Samples.source("wilhelm", target: "en")).page
        let all = Passage.blocks(of: page.reading.lines, translation: { page.modern($0) }, source: { page.modern($0) })
        XCTAssertEqual(all.first?.text, "Lieber Wilhelm, Mutter will fahren.")
        XCTAssertEqual(Set(all.flatMap { $0.lines.map(\.id) }), Set(page.reading.lines.map(\.id)))
        let line = page.reading.lines[7]
        let marked = all.flatMap { block -> [String] in
            let letters = Array(block.raw)
            return block.marks(page.marks(line, .modern), of: line, text: page.modern(line)).map { String(letters[$0.range]) }
        }
        XCTAssertEqual(marked, ["Heister"])
    }

    /// Teilen sich zwei Blöcke eine Briefzeile, zeigt jeder nur seine Wörter.
    func testSharedLineIsDividedBetweenItsBlocks() async throws {
        let letter = try source("wilhelm")
        let page = letter.page
        let all = Passage.blocks(of: page.reading.lines, translation: { page.modern($0) }, source: { page.modern($0) })
        for (one, next) in zip(all, all.dropFirst()) where next.repeatsLine {
            XCTAssertEqual(one.lines.last?.id, next.lines.first?.id)
            XCTAssertEqual(one.end, next.start)
            XCTAssertEqual(one.endCut, next.startCut)
            XCTAssertTrue(next.start != nil || next.startCut != nil, next.text)
        }
        // „… nachkommst,“ | „ich auf keinen Fall …“
        let cut = try XCTUnwrap(all.compactMap(\.startCut).first)
        XCTAssertEqual([cut.line.line, cut.words, cut.count], [4, 5, 8])
        let place = await CutStore.place(of: cut, in: letter)
        XCTAssertEqual(try XCTUnwrap(place), 0.65, accuracy: 0.04)
    }

    /// Die Zeilen eines Blocks beginnen am selben Rand und stehen immer ganz da.
    func testRowsOfABlockStartAtTheirInk() throws {
        var cut = LineCut(image: UIImage(), paper: .white)
        var columns = [ClosedRange<Double>?](repeating: nil, count: 1000)
        for i in Array(50..<440) + Array(480..<950) { columns[i] = 0.2...0.8 }
        cut.columns = columns
        let whole = try XCTUnwrap(cut.row)
        XCTAssertEqual(whole.lowerBound, 0.045, accuracy: 0.001)
        XCTAssertEqual(whole.upperBound, 0.955, accuracy: 0.001)
        // Der fremde Teil bleibt stehen und wird blass, getrennt in der Lücke zwischen den Wörtern.
        XCTAssertTrue(cut.beside(nil).isEmpty)
        let before = try XCTUnwrap(cut.beside(0.45...1).first), after = try XCTUnwrap(cut.beside(0...0.47).first)
        XCTAssertEqual(before.minX, 0)
        XCTAssertEqual(before.maxX, 0.46, accuracy: 0.001)
        XCTAssertEqual(after.minX, 0.46, accuracy: 0.001)
        XCTAssertEqual(after.maxX, 1, accuracy: 0.001)
        // In der neuen Übersetzung steht nur der eigene Teil da, geteilt in derselben Lücke.
        XCTAssertNil(cut.trimmed(nil))
        let start = try XCTUnwrap(cut.trimmed(0...0.47)), end = try XCTUnwrap(cut.trimmed(0.45...1))
        XCTAssertEqual(start.lowerBound, 0)
        XCTAssertEqual(start.upperBound, 0.46, accuracy: 0.001)
        XCTAssertEqual(end.lowerBound, 0.46, accuracy: 0.001)
        XCTAssertEqual(end.upperBound, 1)
    }

    /// Im Wort-Detail stehen beide Nachbarwörter ganz da, wenn sie passen.
    func testNeighbourWordsAreNotCutOff() {
        let near: WordBand.Near = (from: 0.04, to: 0.48, start: 0, end: 0.49)
        let shift = WordBand.shift(word: (from: 0.11, to: 0.31), near: near, full: 800, width: 402)
        XCTAssertGreaterThanOrEqual(near.from * 800 + shift, StyleMetrics.margin - 0.01)
        XCTAssertLessThanOrEqual(near.to * 800 + shift, 402 - StyleMetrics.margin + 0.01)
    }

    func testLinesWithoutTranslationStandAlone() {
        let all = blocks(["We came", "", "home.", ""], source: ["Wir kamen", "gestern", "heim.", ""])
        XCTAssertEqual(rows(all), [[1], [2], [3], [4]])
        XCTAssertEqual(all.map(\.text), ["We came", "gestern", "home.", ""])
    }

    // MARK: Ganze Zeilen in einer Größe

    /// Jede Zeile zeigt ihre ganze Schrift; eine kurze rechts (Ort und Datum) bleibt, wo sie auf der Seite steht.
    func testEveryLineIsShownWhole() throws {
        XCTAssertNil(LineCut(image: UIImage(), paper: .white).row)
        for id in Samples.ids {
            let photo = try XCTUnwrap(Samples.image(id))
            for line in try XCTUnwrap(Samples.reading(id)).lines {
                let made = try XCTUnwrap(PaperCut.make(from: photo, top: line.top, bottom: line.bottom))
                let row = made.row ?? 0...1
                XCTAssertLessThanOrEqual(row.lowerBound, made.inkStart, "\(id) \(line.line)")
                XCTAssertGreaterThanOrEqual(row.upperBound, made.inkEnd, "\(id) \(line.line)")
                if line.original.hasPrefix("Aarau den 6") {
                    XCTAssertNil(made.row)
                    let short = try XCTUnwrap(made.short)
                    XCTAssertLessThanOrEqual(short.part.lowerBound, made.inkStart)
                    XCTAssertGreaterThanOrEqual(short.part.upperBound, made.inkEnd)
                    XCTAssertGreaterThan(short.zoom, 1.3)
                    XCTAssertLessThanOrEqual((short.part.upperBound - short.part.lowerBound) * short.zoom, 1.001, "geht nicht über den Rand")
                } else if made.row != nil {
                    XCTAssertNil(made.short, "\(id) \(line.line)")
                }
            }
        }
    }

    // MARK: Saubere Tinte

    /// Größter Wert der eigenen Tinte in einem Feld. `across`: Anteil der Breite, `down`: in Zeilenhöhen ab der Oberkante der Zeile.
    private func ink(_ id: String, _ number: Int, across: ClosedRange<Double>, down: ClosedRange<Double>) throws -> UInt8 {
        let photo = try XCTUnwrap(Samples.image(id)?.cgImage)
        let line = try XCTUnwrap(Samples.reading(id)?.lines.first { $0.line == number })
        let found = try XCTUnwrap(LineInk.find(in: photo, top: line.top, bottom: line.bottom))
        let area = found.own
        let size = line.bottom - line.top
        func row(_ place: Double) -> Double { (line.top + place * size - found.top) / (found.bottom - found.top) * Double(area.height) }
        let first = max(0, Int(row(down.lowerBound))), last = min(area.height, Int(row(down.upperBound).rounded(.up)))
        let left = Int(across.lowerBound * Double(area.width)), right = min(area.width - 1, Int(across.upperBound * Double(area.width)))
        guard first < last else { return 0 }
        var most: UInt8 = 0
        for y in first..<last { for x in left...right { most = max(most, area.values[y * area.width + x]) } }
        return most
    }

    /// Bögen der Nachbarzeilen und Flecken vor dem ersten Wort sind weg.
    func testStrokesOfOtherLinesAreGone() throws {
        XCTAssertEqual(try ink("wilhelm", 10, across: 0.591...0.609, down: -0.12...0.1), 0, "Bogen über „mir“")
        XCTAssertEqual(try ink("wilhelm", 10, across: 0.241...0.265, down: -0.2...0.1), 0, "Bogen über „die“")
        XCTAssertEqual(try ink("wilhelm", 11, across: 0.341...0.375, down: 1.0...1.2), 0, "u-Bogen der nächsten Zeile")
        XCTAssertEqual(try ink("aarau", 11, across: 0.037...0.053, down: 0.45...0.65), 0, "Punkte am Seitenrand")
        XCTAssertEqual(try ink("aarau", 5, across: 0.035...0.038, down: 0.38...0.46), 0, "Punkt am Seitenrand")
    }

    /// Kleine echte Zeichen bleiben: Bögen, Striche, Punkte und Kommas dieser Zeile.
    func testDotsAndCommasStay() throws {
        XCTAssertGreaterThan(try ink("wilhelm", 11, across: 0.563...0.575, down: -0.1...0.1), 200, "u-Bogen in „Haus“")
        XCTAssertGreaterThan(try ink("wilhelm", 14, across: 0.623...0.628, down: 0.74...0.84), 200, "Punkt nach „F“")
        XCTAssertGreaterThan(try ink("wilhelm", 7, across: 0.813...0.819, down: 0.8...1.0), 200, "Komma nach „du“")
        XCTAssertGreaterThan(try ink("wilhelm", 4, across: 0.531...0.544, down: 0.18...0.38), 200, "ö in „nachkömst“")
        XCTAssertGreaterThan(try ink("wilhelm", 8, across: 0.912...0.919, down: 0.24...0.36), 200, "ä in „wärest“")
        XCTAssertGreaterThan(try ink("aarau", 1, across: 0.957...0.961, down: 0.4...0.47), 200, "Punkt nach „1864“")
        XCTAssertGreaterThan(try ink("aarau", 6, across: 0.084...0.088, down: 0.08...0.18), 200, "ü in „übernehmen“")
    }

    /// Weiche Ränder: Kaum ein Bildpunkt springt von Papier auf volle Tinte (vorher 0,28 und 0,34 Sprünge je Bildpunkt Tinte).
    func testInkHasSoftEdges() throws {
        let photo = try XCTUnwrap(Samples.image("aarau"))
        for line in try XCTUnwrap(Samples.reading("aarau")).lines where [1, 5].contains(line.line) {
            let cut = try XCTUnwrap(PaperCut.make(from: photo, top: line.top, bottom: line.bottom))
            let image = try XCTUnwrap(InkMask.clean(from: cut)?.image.cgImage)
            let width = image.width, height = image.height
            var pixels = [UInt8](repeating: 0, count: width * height * 4)
            pixels.withUnsafeMutableBytes { raw in
                let context = CGContext(data: raw.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
                context?.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            }
            var jumps = 0, inked = 0
            for y in 0..<height {
                for x in 1..<width {
                    let here = Int(pixels[4 * (y * width + x) + 3]), before = Int(pixels[4 * (y * width + x - 1) + 3])
                    if here > 127 { inked += 1 }
                    if abs(here - before) > 150 { jumps += 1 }
                }
            }
            XCTAssertGreaterThan(inked, 0)
            XCTAssertLessThan(Double(jumps) / Double(max(1, inked)), 0.22, "Zeile \(line.line)")
        }
    }

    /// Beim zweiten Öffnen liegt die Tinte schon bereit und wird nicht noch einmal gerechnet.
    func testInkIsKeptForTheNextTime() async throws {
        CutStore.clear()
        let letter = try source("wilhelm")
        let line = letter.page.reading.lines[7]
        let first = PageStrips(pages: letter.images(), name: letter.id)
        await first.prepareInk([line], in: letter.page)
        let made = try XCTUnwrap(first.ink(of: line))
        let second = PageStrips(pages: letter.images(), name: letter.id)
        await second.prepareInk([line], in: letter.page)
        XCTAssertTrue(second.ink(of: line)?.image === made.image)
        XCTAssertNotNil(second.place(of: 1..<2, in: line))
    }

    func testGapsAreNamed() {
        german {
            XCTAssertEqual(Words.shown("liebe [...] Mutter"), "liebe [unleserlich] Mutter")
            XCTAssertEqual(Words.gaps(in: "[...] und [...]"), 2)
        }
    }

    // MARK: Namen und Daten

    /// Jede Angabe steht wirklich in der Zeile, die daneben genannt ist.
    func testEveryFactStandsInItsLine() throws {
        try german {
            let page = try source("aarau").page
            let facts = FactList.facts(of: page)
            XCTAssertEqual(facts.map(\.title), ["Aarau, 6. März 1864", "Dr. Schmidlin", "H. Fiertz", "Turin"])
            XCTAssertEqual(facts.map(\.line.line), [1, 3, 5, 5])
            XCTAssertEqual(facts.map(\.label), ["Datum", "Besucher", "Reisebegleiter", "Ort"])
            for fact in facts {
                let slots = try XCTUnwrap(fact.slots, fact.title)
                let words = Words.tokens(page.original(fact.line))[slots].joined(separator: " ")
                XCTAssertTrue(words.contains(fact.title.contains("1864") ? "1864" : fact.title), "\(fact.title): \(words)")
                XCTAssertFalse(fact.isUncertain)
            }
            // Ein noch unsicheres Wort bleibt auch hier unsicher, bis es entschieden ist.
            var letter = try source("wilhelm").page
            XCTAssertEqual(FactList.facts(of: letter).first { $0.title == "Heister" }?.isUncertain, true)
            let line = letter.reading.lines[7]
            letter.choose("Meister", line: line, word: line.uncertainWords[0])
            XCTAssertEqual(FactList.facts(of: letter).first { $0.title == "Meister" }?.isUncertain, false)
        }
    }

    func testOldWordsAreFoundInTheSamples() throws {
        try german {
            let found = Finding.all(in: Samples.sources(target: "en"))
            XCTAssertEqual(found.prefix(2).map(\.term), ["dritthalb", "Conclusum"])
            XCTAssertEqual(found.first?.meaning, "zweieinhalb")
            XCTAssertEqual(found.first?.place.line.line, 3)
            XCTAssertEqual(found.dropFirst(2).first?.place.line.line, 4)
            XCTAssertEqual(Set(found.map(\.term)).count, found.count)
        }
    }

    // MARK: Zeilenschnitt

    private func lines(_ places: [(Double, Double)]) -> [ReadLine] {
        places.enumerated().map { index, place in
            let (top, bottom) = LineGeometry.clamp(top: place.0, bottom: place.1)
            return ReadLine(page: 1, line: index + 1, top: top, bottom: bottom, original: "a", modern: "a", translation: "", legibility: .sure)
        }
    }

    func testMissingPlacesAreSpreadOverThePage() {
        let all = LineGeometry.repaired(lines([(0, 0), (0, 0), (0, 0), (0, 0)]))
        XCTAssertEqual(all[0].top, 0.04, accuracy: 0.001)
        XCTAssertEqual(all[3].bottom, 0.97, accuracy: 0.001)
        for (one, next) in zip(all, all.dropFirst()) { XCTAssertEqual(one.bottom, next.top, accuracy: 0.001) }
    }

    func testOneMissingPlaceGoesBetweenItsNeighbours() {
        let given = lines([(0.1, 0.2), (0, 0), (0.3, 0.4), (0.4, 0.5)])
        let all = LineGeometry.repaired(given)
        XCTAssertEqual(all[1].top, 0.2, accuracy: 0.001)
        XCTAssertEqual(all[1].bottom, 0.3, accuracy: 0.001)
        XCTAssertEqual([all[0], all[2], all[3]], [given[0], given[2], given[3]])
    }

    func testGivenPlacesStayAsTheyAre() {
        let given = lines([(0.0, 0.05), (0.06, 0.1), (0.11, 0.15)])
        XCTAssertEqual(LineGeometry.repaired(given), given)
        XCTAssertEqual(LineGeometry.aspect(of: CGSize(width: 1000, height: 1000), top: 0.4, bottom: 0.5), 1000 / 140, accuracy: 0.01)
        XCTAssertEqual(LineGeometry.aspect(of: .zero, top: 0.4, bottom: 0.5), 14)
    }
}
