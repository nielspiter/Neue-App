import XCTest
#if canImport(UIKit)
import PDFKit
@testable import Zeilenweise
#endif

/// Funde der Prüfung vom 28.12.2026 (Q1–Q4, K1–K3, K5): Unsicherheit steht überall gleich und geht in keiner Ausfuhr verloren.
final class DoubtTests: XCTestCase {
    private static let empty = try! JSONDecoder().decode(HandwritingReading.self, from: Data("{}".utf8))

    private func word(_ text: String, _ nth: Int = 1, modern: String? = nil, other: String = "") -> UncertainWord {
        UncertainWord(text: text, readings: other.isEmpty ? [] : [WordReading(text: other, confidence: "low")], term: "", textOriginal: text, nthOriginal: nth,
                      textModern: modern ?? text, nthModern: nth)
    }

    private func line(_ number: Int, _ original: String, _ modern: String? = nil, translation: String = "", is legibility: Legibility = .unsure,
                      words: [UncertainWord] = [], page: Int = 1) -> ReadLine {
        ReadLine(page: page, line: number, top: 0.1, bottom: 0.2, original: original, modern: modern ?? original, translation: translation,
                 legibility: legibility, uncertainWords: words)
    }

    private func page(_ lines: [ReadLine], people: [Person] = [], events: [LifeEvent] = []) -> PageText {
        var reading = Self.empty
        reading.lines = lines
        reading.people = people
        reading.events = events
        return PageText(reading, baseLanguage: "en")
    }

    /// Taufeintrag: Tag und Nachname unsicher, das Ereignis selbst meldet die Auswertung als sicher.
    private func baptism() -> PageText {
        page([line(1, "den 14. Martii 1843 Johann Hansen", "den 14. März 1843 Johann Hansen", translation: "on 14 March 1843 Johann Hansen",
                   words: [word("14", other: "19"), word("Hansen", other: "Jansen")])],
             people: [Person(name: "Johann Hansen", role: "Kind", uncertain: true)],
             events: [LifeEvent(kind: "baptism", person: "Johann Hansen", date: "1843-03-14", place: "", quote: "den 14. Martii 1843", uncertain: false, page: 1, line: 1)])
    }

    private let all = PageText.Layers(original: true, modern: true, translation: true)

    // MARK: Q1 – Kopie, Teilen, PDF

    func testOpenWordsCarryTheirSignInCopyAndTranslation() {
        var text = baptism()
        let line = text.reading.lines[0]
        XCTAssertEqual(text.written(line, .original), "den 14 [?]. Martii 1843 Johann Hansen [?]")
        XCTAssertEqual(text.written(line, .modern), "den 14 [?]. März 1843 Johann Hansen [?]")
        XCTAssertEqual(text.writtenTranslation(line, language: "en"), "on 14 [?] March 1843 Johann Hansen [?]")
        let copy = text.plainText(title: "Taufe Johann Hansen", layers: all, language: "en", footer: "F")
        XCTAssertTrue(copy.hasPrefix("Taufe Johann Hansen [?]\n"), copy)
        XCTAssertTrue(copy.contains(DoubtSign.legend), copy)
        text.choose("19", line: line, word: line.uncertainWords[0])
        XCTAssertEqual(text.written(line, .modern), "den 19. März 1843 Johann Hansen [?]")
        text.choose("Hansen", line: line, word: line.uncertainWords[1])
        let sure = text.plainText(title: "Taufe Johann Hansen", layers: all, language: "en", footer: "F")
        XCTAssertFalse(sure.contains(DoubtSign.sign) || sure.contains(DoubtSign.legend), sure)
    }

    /// Steht das Wort nicht wörtlich in der Übersetzung, nennt die Zeile es dahinter.
    func testUnsureWordIsNamedBehindATranslationWithoutIt() {
        let text = page([line(1, "der Schultheiß kam", translation: "the mayor came", words: [word("Schultheiß")])])
        let line = text.reading.lines[0]
        XCTAssertEqual(text.writtenTranslation(line, language: "en"), "the mayor came (\(T("text.unsure", "Schultheiß [?]")))")
        XCTAssertEqual(text.doubtNotes(for: [line], language: "en"), [T("text.unsure", "Schultheiß [?]")])
        XCTAssertEqual(text.doubtNotes(for: [line], language: nil), [], "In der heutigen Schreibweise ist das Wort selbst markiert")
    }

    func testGapsAreNamedInEveryText() {
        let text = page([line(1, "liebe [...] Mutter", translation: "dear mother")])
        let line = text.reading.lines[0], gap = "[\(T("word.illegible"))]"
        XCTAssertEqual(text.written(line, .original), "liebe \(gap) Mutter")
        XCTAssertEqual(text.writtenTranslation(line, language: "en"), "dear mother \(gap)")
        XCTAssertTrue(text.plainText(title: "T", layers: all, language: "en", footer: "F").contains(DoubtSign.legend))
    }

    func testSignNeverSplitsAWord() {
        XCTAssertEqual(DoubtSign.signed("Meyer-Schulze kam", after: [0..<5]), "Meyer-Schulze [?] kam")
        XCTAssertEqual(DoubtSign.signed("Hansen, Bauer", after: [0..<6, 0..<6]), "Hansen [?], Bauer")
        XCTAssertEqual(DoubtSign.signed("Hansen [?] kam", after: [0..<6]), "Hansen [?] kam", "Nie doppelt")
    }

    // MARK: Wächter

    /// Fester Startwert: Jeder Lauf prüft dieselben Texte.
    private struct Dice: RandomNumberGenerator {
        var state: UInt64
        mutating func next() -> UInt64 {
            state &+= 0x9E3779B97F4A7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
            z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
            return z ^ (z >> 31)
        }
    }

    private func randomPage(_ dice: inout Dice) -> PageText {
        let stock = ["den", "14.", "Martii", "1843", "Johann", "Hansen,", "Hansen", "N.", "und", "der", "Meyer-Schulze", "u.", "(Bauer)", "[...]", "Mutter", "kom̄t", "é", "Taufe:"]
        let lines = (1...Int.random(in: 1...4, using: &dice)).map { number -> ReadLine in
            let old = (0..<Int.random(in: 1...8, using: &dice)).map { _ in stock.randomElement(using: &dice)! }
            let new = Bool.random(using: &dice) ? old : old.map { $0 == "Martii" ? "März" : $0 }
            var words: [UncertainWord] = []
            for (index, token) in old.enumerated() where !token.contains("[") && Int.random(in: 0..<3, using: &dice) == 0 {
                let bare = Words.bare(token), nth = old[...index].filter { Words.bare($0) == bare }.count
                switch Int.random(in: 0..<4, using: &dice) {
                // Ältere Lesung ohne Stelle, Wort fehlt in der heutigen Zeile, falsche Nummer, alles genau.
                case 0: words.append(UncertainWord(text: bare, readings: [], term: ""))
                case 1: words.append(UncertainWord(text: bare, readings: [], term: "", textOriginal: bare, nthOriginal: nth, textModern: "", nthModern: 0))
                case 2: words.append(UncertainWord(text: bare, readings: [], term: "", textOriginal: bare, nthOriginal: 9, textModern: bare, nthModern: 9))
                default: words.append(UncertainWord(text: bare, readings: [], term: "", textOriginal: bare, nthOriginal: nth, textModern: Words.bare(new[index]), nthModern: nth))
                }
            }
            let translation = [new.joined(separator: " "), "something else", ""].randomElement(using: &dice)!
            return line(number, old.joined(separator: " "), new.joined(separator: " "), translation: translation, is: [Legibility.sure, .unsure, .illegible].randomElement(using: &dice)!, words: words)
        }
        return page(lines)
    }

    /// Steht das Wort hier mit seinem Zeichen? In einer Verbindung („Meyer-Schulze“) steht es hinter dem Ganzen.
    private func isSigned(_ word: String, in text: String) -> Bool {
        text.range(of: NSRegularExpression.escapedPattern(for: word) + "[\\p{L}\\p{N}\\-]* \\[\\?\\]", options: .regularExpression) != nil
    }

    private func check(_ text: PageText, _ round: Int) {
        for line in text.reading.lines {
            var written = TextLayer.allCases.map { text.written(line, $0) }
            let translation = text.writtenTranslation(line, language: "en")
            if !translation.isEmpty { written.append(translation) }
            for word in text.openWords(line) {
                let names = [word.text, text.name(of: word, in: line, .original), text.name(of: word, in: line, .modern)].compactMap { $0 }
                for out in written {
                    XCTAssertTrue(names.contains { isSigned($0, in: out) }, "\(round): „\(word.text)“ ohne Zeichen in „\(out)“")
                }
            }
            if text.isDoubtful(line) {
                for out in written { XCTAssertTrue(out.contains("(\(PageText.doubtNote(line)) [?])"), "\(round): \(out)") }
            }
            // Die Zeichen sind das Einzige, was dazukommt: Der Text selbst bleibt.
            let plain = written[0].replacingOccurrences(of: " [?]", with: "")
            XCTAssertTrue(plain.hasPrefix(Words.shown(text.original(line))), "\(round): \(plain)")
        }
        for layers in [PageText.Layers(original: true, modern: false), PageText.Layers(), all] {
            let copy = text.plainText(title: "T", layers: layers, language: "en", footer: "F")
            for line in text.reading.lines {
                if layers.original { XCTAssertTrue(copy.contains(text.written(line, .original)), copy) }
                if layers.modern { XCTAssertTrue(copy.contains(text.written(line, .modern)), copy) }
                let translation = text.writtenTranslation(line, language: "en")
                if layers.translation, !translation.isEmpty { XCTAssertTrue(copy.contains(translation), copy) }
            }
            XCTAssertEqual(copy.contains(DoubtSign.legend), text.reading.lines.contains { line in
                (layers.original && DoubtSign.isUsed(in: text.written(line, .original))) || (layers.modern && DoubtSign.isUsed(in: text.written(line, .modern)))
                    || (layers.translation && DoubtSign.isUsed(in: text.writtenTranslation(line, language: "en")))
            }, "Erklärung genau dann, wenn ein Zeichen da ist")
        }
    }

    func testNoUnsureWordEverLosesItsSign() {
        var dice = Dice(state: 28_12_2026)
        // Auf dem GitHub-Mac kürzer, der ganze Lauf unter Linux (höchstens zwei Minuten je Gruppe).
        #if canImport(UIKit)
        let rounds = 60
        #else
        let rounds = 400
        #endif
        for round in 0..<rounds {
            var text = randomPage(&dice)
            check(text, round)
            // Einige Wörter entscheiden: Ihr Zeichen verschwindet, alle anderen behalten ihres.
            for line in text.reading.lines {
                for word in line.uncertainWords where Bool.random(using: &dice) {
                    text.choose(Bool.random(using: &dice) ? word.text : "Xaver", line: line, word: word)
                }
            }
            check(text, round)
            for line in text.reading.lines where text.openWords(line).isEmpty && !text.isDoubtful(line) {
                XCTAssertFalse(text.written(line, .modern).contains(DoubtSign.sign), "\(round): Alles entschieden")
            }
        }
    }

    // MARK: Q2 – Zeile unsicher, ohne ein Wort zu nennen

    func testUnsureLineWithoutAWordIsMarkedAndCounted() {
        var text = page([line(1, "Vater Peter"), line(2, "Mutter Anna", is: .sure), line(3, "Rest", is: .illegible), line(4, "[...]", is: .illegible),
                         line(5, "Hansen", words: [word("Hansen")])])
        let lines = text.reading.lines
        XCTAssertEqual(text.doubtfulLines.map(\.line), [1, 3])
        XCTAssertEqual(text.written(lines[0], .modern), "Vater Peter (\(T("line.unsure")) [?])")
        XCTAssertEqual(text.doubtNotes(for: [lines[0], lines[2]], language: nil), [T("line.unsure"), T("line.illegible")])
        text.correct(lines[0], original: "Vater Petersen", modern: "Vater Petersen", translation: "", language: "en")
        XCTAssertEqual(text.doubtfulLines.map(\.line), [3], "Nach der Handänderung ist der Hinweis weg")
        text.choose("Hansen", line: lines[4], word: lines[4].uncertainWords[0])
        XCTAssertFalse(text.isDoubtful(lines[4]), "Das Wort ist entschieden")
    }

    // MARK: Q3, K5 – Namen und Daten

    func testUnsureDayMakesTheEventUnsureUntilItIsDecided() {
        var text = baptism()
        let line = text.reading.lines[0]
        func event() -> Fact? { FactList.facts(of: text).first { $0.title.contains("1843") } }
        func person() -> Fact? { FactList.facts(of: text).first { $0.title.hasPrefix("Johann") } }
        XCTAssertEqual(event()?.shownTitle.hasSuffix(" ?"), true)
        XCTAssertTrue(FactList.listText(title: "T", facts: FactList.facts(of: text)).contains("1843 [?]"))
        XCTAssertTrue(FactList.listText(title: "T", facts: FactList.facts(of: text)).hasSuffix(DoubtSign.legend))
        text.choose("Jansen", line: line, word: line.uncertainWords[1])
        XCTAssertEqual(event()?.isUncertain, true, "Der Tag ist noch offen")
        XCTAssertEqual(person()?.isUncertain, false, "Der Name ist entschieden, auch wenn die Auswertung ihn unsicher nannte")
        text.choose("14", line: line, word: line.uncertainWords[0])
        XCTAssertEqual(event()?.isUncertain, false)
        XCTAssertFalse(FactList.listText(title: "T", facts: FactList.facts(of: text)).contains("?"))
    }

    func testDatePartsAreRecognised() {
        for word in ["14", "14ten", "Martii", "März", "1843", "43", "14.3.1843"] { XCTAssertTrue(DateWords.isPart(word, of: "1843-03-14"), word) }
        for word in ["15", "April", "1844", "Maria", "3"] { XCTAssertFalse(DateWords.isPart(word, of: "1843-03-14"), word) }
    }

    // MARK: Q4 – unlesbare Seite

    func testAPageOfGapsIsNotUsable() {
        let gaps = page([line(1, "[...]", is: .illegible), line(2, "[?] [...] –", is: .illegible)]).reading
        XCTAssertFalse(gaps.isUsable)
        XCTAssertTrue(gaps.isUnreadable)
        XCTAssertFalse(Self.empty.isUnreadable, "Keine Schrift ist etwas anderes")
        XCTAssertTrue(page([line(1, "[...] Hansen", is: .illegible)]).reading.isUsable)
    }

    // MARK: K1 – Übersetzung passt

    func testTranslationCanBeConfirmed() {
        var text = page([line(1, "Heister kommt", translation: "she comes", words: [word("Heister", other: "Meister")])])
        let line = text.reading.lines[0]
        text.choose("Meister", line: line, word: line.uncertainWords[0])
        XCTAssertTrue(text.line(line, language: "en").translationIsStale)
        text.confirmTranslation(line, language: "en")
        XCTAssertFalse(text.line(line, language: "en").translationIsStale)
        XCTAssertEqual(text.line(line, language: "en").translation, "she comes")
        XCTAssertFalse(text.plainText(title: "T", layers: all, language: "en", footer: "F").contains(T("translation.stale")))
        text.choose("Heister", line: line, word: line.uncertainWords[0])
        XCTAssertTrue(text.line(line, language: "en").translationIsStale, "Eine neue Änderung fragt neu")
    }

    // MARK: K2, K3

    func testLinesOfSeveralPagesAreNumberedWithTheirPage() {
        let two = page([line(1, "eins", is: .sure), line(1, "zwei", is: .sure, page: 2)])
        XCTAssertEqual(two.reading.lines.map(two.number), ["1/1", "2/1"])
        XCTAssertEqual(page([line(1, "eins", is: .sure)]).number(of: line(1, "eins")), "1")
    }

    func testMonthAndOldLeapDayAreWrittenOut() {
        let month = Genealogy.displayDate("1843-03")
        XCTAssertTrue(month.contains("1843") && !month.contains("-"), month)
        let leap = Genealogy.displayDate("1700-02-29")
        XCTAssertTrue(leap.contains("29") && leap.contains("1700") && !leap.contains("-"), leap)
        // „28“ steht auch in der Jahreszahl und bleibt dort stehen.
        let twentyEight = Genealogy.displayDate("1828-02-29")
        XCTAssertTrue(twentyEight.contains("1828") && twentyEight.contains("29") && !twentyEight.contains("1829"), twentyEight)
        for raw in ["1843-02-30", "1843-02-29", "1843-13", "um 1870", "1868", "14-03-1843"] { XCTAssertEqual(Genealogy.displayDate(raw), raw) }
    }

    // MARK: Q5 – Wörter ohne sichere Stelle

    /// Zwei Spalten zu je drei Wörtern, gelesen ist nur die linke.
    private func twoColumns() -> (alpha: [UInt8], width: Int, height: Int) {
        let width = 1000, height = 60
        var alpha = [UInt8](repeating: 0, count: width * height)
        for start in [20, 130, 240, 560, 670, 780] {
            for y in 15..<45 { for x in start..<(start + 85) where (x - start) % 9 < 6 || y > 38 { alpha[y * width + x] = 255 } }
        }
        return (alpha, width, height)
    }

    func testWordOfTheLeftColumnIsNeverFoundInTheRightOne() {
        var picture = twoColumns()
        let words = ["Johann", "Hansen", "Bauer"]
        XCTAssertTrue(WordLayout.find(in: picture.alpha, width: picture.width, height: picture.height, words: words).isEmpty, "Ohne Lage wird nichts markiert")
        let place = ColumnPlace(own: 0.01...0.36, after: 0.55)
        XCTAssertTrue(WordLayout.limit(&picture.alpha, width: picture.width, to: place))
        let found = WordLayout.find(in: picture.alpha, width: picture.width, height: picture.height, words: words, place: place)
        XCTAssertEqual(found.count, 3)
        guard found.count == 3 else { return }
        XCTAssertEqual(Double(found[1].start), 130, accuracy: 6)
        XCTAssertEqual(Double(found[1].end), 215, accuracy: 6)
    }

    /// N1: Die Ränder der Auswertung dürfen danebenliegen (bis 10 %). Von der eigenen Zeile fehlt trotzdem nie ein Strich.
    func testInaccurateEdgesNeverCutOffTheLine() {
        let picture = twoColumns(), words = ["Johann", "Hansen", "Bauer"]
        func ink(_ alpha: [UInt8], _ part: Range<Int>) -> Int { alpha.indices.filter { alpha[$0] > 0 && part.contains($0 % picture.width) }.count }
        for own in stride(from: -0.1, through: 0.1, by: 0.02) {
            for next in stride(from: -0.1, through: 0.1, by: 0.02) {
                var alpha = picture.alpha
                let place = ColumnPlace(own: 0.02...(0.325 + own), after: 0.56 + next)
                XCTAssertTrue(WordLayout.limit(&alpha, width: picture.width, to: place), "\(own) \(next)")
                XCTAssertEqual(ink(alpha, 0..<330), ink(picture.alpha, 0..<330), "\(own) \(next)")
                XCTAssertEqual(ink(alpha, 330..<1000), 0, "\(own) \(next)")
                let found = WordLayout.find(in: alpha, width: picture.width, height: picture.height, words: words, place: place)
                XCTAssertEqual(found.count, 3)
                XCTAssertEqual(Double(found.last?.end ?? 0), 325, accuracy: 6)
            }
        }
    }

    /// Ein gewöhnlicher Brief: Neben der Zeile steht nichts, also bleibt sie ganz, wie knapp der Rand auch genannt ist.
    func testLineWithoutANeighbourKeepsItsWholeWidth() throws {
        var letter = [line(1, "Johann Hansen Bauer"), line(2, "und so weiter")]
        letter[0].left = 0.12; letter[0].right = 0.225
        letter[1].left = 0.02; letter[1].right = 0.9
        let place = try XCTUnwrap(ColumnPlace.of([letter[0]], in: letter))
        XCTAssertNil(place.before)
        XCTAssertNil(place.after, "Zeilen übereinander sind keine Spalten, auch wenn ihre Höhen gleich genannt sind")
        var picture = twoColumns()
        for i in picture.alpha.indices where i % picture.width >= 400 { picture.alpha[i] = 0 }
        let before = picture.alpha
        XCTAssertTrue(WordLayout.limit(&picture.alpha, width: picture.width, to: place))
        XCTAssertEqual(picture.alpha, before)
        let found = WordLayout.find(in: picture.alpha, width: picture.width, height: picture.height, words: ["Johann", "Hansen", "Bauer"], place: place)
        XCTAssertEqual(found.count, 3)
        // Kennt die Lesung die zweite Spalte nicht, reicht die Schrift viel weiter als genannt: keine Markierung.
        let whole = twoColumns()
        XCTAssertTrue(WordLayout.find(in: whole.alpha, width: whole.width, height: whole.height, words: ["Johann", "Hansen", "Bauer"], place: place).isEmpty)
    }

    func testNeighbourColumnsAreFoundOnTheSameHeight() throws {
        var table = [line(1, "links"), line(2, "mitte"), line(3, "rechts"), line(4, "tiefer"), line(5, "andere Seite", page: 2)]
        for (index, sides) in [(0.05, 0.3), (0.35, 0.6), (0.7, 0.9), (0.7, 0.9), (0.7, 0.9)].enumerated() { table[index].left = sides.0; table[index].right = sides.1 }
        table[3].top = 0.3; table[3].bottom = 0.4
        let middle = try XCTUnwrap(ColumnPlace.of([table[1]], in: table))
        XCTAssertEqual(try XCTUnwrap(middle.before), 0.31, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(middle.after), 0.69, accuracy: 0.001)
        XCTAssertNil(try XCTUnwrap(ColumnPlace.of([table[3]], in: table)).before)
        table[1].left = nil
        XCTAssertNil(ColumnPlace.of([table[1]], in: table))
    }

    /// Eine Linie der Tabelle in der Lücke stört nicht; ohne deutliche Lücke bleibt die Zeile ganz und gilt als unsicher.
    func testColumnsAreOnlySplitAtAClearGap() {
        func inked(_ parts: [Range<Int>]) -> [Bool] { (0..<1000).map { x in parts.contains { $0.contains(x) } } }
        let place = ColumnPlace(own: 0.02...0.3, after: 0.4)
        let ruled = place.part(of: inked([20..<100, 120..<290, 340..<343, 390..<600]))
        XCTAssertTrue(ruled.isSure)
        XCTAssertTrue((0.29...0.39).contains(ruled.range.upperBound), "\(ruled.range)")
        let tight = place.part(of: inked([20..<300, 320..<380, 400..<600]))
        XCTAssertFalse(tight.isSure)
        XCTAssertEqual(tight.range, 0...1)
    }

    // MARK: Prüfung nach Lauf 1 – R1, R2

    /// Den unsicheren Namen von Hand zu ändern zählt wie eine Wahl.
    func testNameChangedByHandIsNoLongerUnsure() {
        var text = baptism()
        let line = text.reading.lines[0]
        text.correct(line, original: "den 14. Martii 1843 Johann Jansen", modern: "den 14. März 1843 Johann Jansen", translation: "", language: "en")
        let person = FactList.facts(of: text).first { $0.title.hasPrefix("Johann") }
        XCTAssertEqual(person?.shownTitle, "Johann Jansen")
        XCTAssertEqual(FactList.facts(of: baptism()).first { $0.title.hasPrefix("Johann") }?.isUncertain, true)
    }

    /// Start und Mappe: dieselben Zeichen in der Vorschau, nach der Wahl weg.
    func testPreviewCarriesTheSigns() {
        var text = baptism()
        let line = text.reading.lines[0]
        let today = text.preview("den 14. März 1843 …", of: [line], language: nil)
        XCTAssertEqual(today.text, "den 14 [?]. März 1843 …")
        XCTAssertEqual(today.note, "", "Hansen steht nicht in der Vorschau")
        let translated = text.preview("the child was baptised on 14 March", of: [line], language: "en")
        XCTAssertEqual(translated.text, "the child was baptised on 14 [?] March")
        XCTAssertEqual(translated.note, T("text.unsure", "Hansen [?]"))
        for word in line.uncertainWords { text.choose(word.text, line: line, word: word) }
        XCTAssertEqual(text.preview("den 14. März 1843 …", of: [line], language: nil).text, "den 14. März 1843 …")
        let twice = page([self.line(1, "N. und N.", words: [word("N", 2)])])
        XCTAssertEqual(twice.preview("N. und N.", of: twice.reading.lines, language: nil).note, T("text.unsure", "N [?]"), "Welches gemeint ist, sagt nur die Seite")
    }

    func testLineKnowsItsColumn() throws {
        let json = #"{"lines":[{"page":1,"line":1,"top":0.1,"bottom":0.2,"left":0.05,"right":0.45,"original":"a"},{"page":1,"line":2,"top":0.1,"bottom":0.2,"original":"b"},{"page":1,"line":3,"top":0.1,"bottom":0.2,"left":0,"right":0,"original":"c"}]}"#
        let lines = try JSONDecoder().decode(HandwritingReading.self, from: Data(json.utf8)).lines
        let span = try XCTUnwrap(lines[0].span)
        XCTAssertEqual(span.lowerBound, 0.04, accuracy: 0.001)
        XCTAssertEqual(span.upperBound, 0.46, accuracy: 0.001)
        XCTAssertNil(lines[1].span)
        XCTAssertNil(lines[2].span, "Ein leerer Bereich ist keine Lage")
        let again = try JSONDecoder().decode(ReadLine.self, from: JSONEncoder().encode(lines[0]))
        XCTAssertEqual(again.span, lines[0].span)
    }
}

#if canImport(UIKit)
/// Dasselbe im fertigen PDF und im Foto einer Seite mit zwei Spalten.
@MainActor
final class DoubtExportTests: XCTestCase {
    private func reading(_ json: String) throws -> HandwritingReading { try JSONDecoder().decode(HandwritingReading.self, from: Data(json.utf8)) }

    /// Dateinamen sind auf 255 Bytes begrenzt: Ein sehr langer Titel darf die PDF nicht verhindern.
    func testVeryLongTitleStillGivesAPDF() throws {
        let page = PageText(try reading(#"{"lines":[{"page":1,"line":1,"original":"eins","modern":"eins","translation":"one"}]}"#), baseLanguage: "en")
        let title = String(repeating: "Brief der Großmutter ", count: 20)
        let layers = PageText.Layers(original: true, modern: true, translation: false)
        XCTAssertNotNil(PDFExport.make(page: page, title: title, strips: nil, layers: layers, language: "en"))
        ExportFolder.clear()
    }

    private func pdf(_ page: PageText) throws -> String {
        let layers = PageText.Layers(original: true, modern: true, translation: true)
        let url = try XCTUnwrap(PDFExport.make(page: page, title: "Taufe", strips: nil, layers: layers, language: "en"))
        defer { ExportFolder.clear() }
        return try XCTUnwrap(PDFDocument(url: url)?.string).replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
    }

    func testPDFCarriesTheSignsAndPageNumbers() throws {
        let one = #"{"page":1,"line":1,"top":0.1,"bottom":0.2,"original":"Johann Hansen","modern":"Johann Hansen","translation":"the child","legibility":"unsure","uncertain_words":[{"text":"Hansen","text_original":"Hansen","nth_original":1,"text_modern":"Hansen","nth_modern":1,"readings":[]}]}"#
        let two = #"{"page":2,"line":1,"top":0.1,"bottom":0.2,"original":"ist [...] getauft","modern":"ist [...] getauft","translation":"baptised","legibility":"unsure"}"#
        var page = PageText(try reading(#"{"lines":[\#(one),\#(two)]}"#), baseLanguage: "en")
        let text = try pdf(page)
        XCTAssertTrue(text.contains("1/1 Johann Hansen [?]"), text)
        XCTAssertTrue(text.contains("2/1 ist [\(T("word.illegible"))] getauft"), text)
        XCTAssertTrue(text.contains(T("text.unsure", "Hansen [?]")), text)
        XCTAssertTrue(text.contains(DoubtSign.legend.prefix(12)), text)
        let line = page.reading.lines[0]
        page.choose("Hansen", line: line, word: line.uncertainWords[0])
        XCTAssertFalse(try pdf(page).contains("Hansen [?]"))
    }

    /// Foto mit zwei Spalten: Streifen, Tinte und Wörter der linken Zeile bleiben links.
    func testStripOfAColumnShowsOnlyThatColumn() throws {
        let size = CGSize(width: 1000, height: 400)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let photo = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor(white: 0.92, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            UIColor.black.setFill()
            for start in [20, 130, 240, 560, 670, 780] {
                for stroke in 0..<9 { context.fill(CGRect(x: start + stroke * 10, y: 185, width: 4, height: 30)) }
                context.fill(CGRect(x: start, y: 212, width: 84, height: 3))
            }
        }
        let columns = ColumnPlace(own: 0.01...0.275, after: 0.55)
        let cut = try XCTUnwrap(PaperCut.make(from: photo, top: 0.44, bottom: 0.56, span: columns))
        XCTAssertFalse(cut.own.isEmpty)
        XCTAssertLessThan(cut.inkEnd, 0.4)
        XCTAssertGreaterThan(cut.inkEnd, 0.32, "Das letzte Wort bleibt ganz, obwohl der Rand 5 % zu knapp genannt ist")
        // Ohne Nachbarspalte schneidet auch ein zu knapper Rand nichts ab.
        let alone = try XCTUnwrap(PaperCut.make(from: photo, top: 0.44, bottom: 0.56, span: ColumnPlace(own: 0.05...0.75)))
        XCTAssertGreaterThan(alone.inkEnd, 0.85)
        XCTAssertLessThan(alone.inkStart, 0.03)
        let whole = try XCTUnwrap(PaperCut.make(from: photo, top: 0.44, bottom: 0.56))
        XCTAssertGreaterThan(whole.inkEnd, 0.8)
        let strip = try XCTUnwrap(LineGeometry.strip(of: photo, top: 0.44, bottom: 0.56))
        let left = try XCTUnwrap(InkMask.make(from: strip, text: "Johann Hansen Bauer", span: columns))
        XCTAssertEqual(left.words.count, 3)
        XCTAssertEqual(left.words[1].start / left.width, 0.13, accuracy: 0.02)
        XCTAssertEqual(left.words[1].end / left.width, 0.214, accuracy: 0.02)
        XCTAssertEqual(InkMask.make(from: strip, text: "Johann Hansen Bauer")?.words.isEmpty, true, "Ohne Lage keine Markierung")
    }
}
#endif
