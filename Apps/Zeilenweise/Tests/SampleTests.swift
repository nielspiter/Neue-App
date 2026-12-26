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
            XCTAssertEqual(HomeView.place(of: Passage(text: "", line: lines[9], window: Array(lines[8...10])), in: lines), "Zeile 9 bis 11 von 14")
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
        XCTAssertEqual(passage.text, "It would be kind if you, should Miss Heister not come, were here at four.")
        XCTAssertEqual(passage.window.map(\.line), [7, 8])
    }

    func testGapsAreNamed() {
        german {
            XCTAssertEqual(Words.shown("liebe [...] Mutter"), "liebe [unlesbar] Mutter")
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
