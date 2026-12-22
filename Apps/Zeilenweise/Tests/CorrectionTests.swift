import XCTest
#if canImport(UIKit)
@testable import Zeilenweise
#endif

/// Funde der Vorprüfung vom 22.12.2026 (P8–P12, P15, N1, N6): Eine Korrektur trifft genau die gemeinte Stelle, lässt sich
/// zurücknehmen und verändert nie still etwas anderes. Reine Rechenlogik.
final class CorrectionTests: XCTestCase {
    private func word(_ text: String, _ nth: Int = 1, modern: String? = nil, nthModern: Int? = nil, readings: [WordReading] = []) -> UncertainWord {
        UncertainWord(text: text, readings: readings, term: "", textOriginal: text, nthOriginal: nth, textModern: modern ?? text, nthModern: nthModern ?? nth)
    }

    private func page(_ original: String, _ modern: String? = nil, words: [UncertainWord] = [], translation: String = "x") -> PageText {
        let line = ReadLine(page: 1, line: 1, top: 0.1, bottom: 0.2, original: original, modern: modern ?? original, translation: translation,
                            legibility: .unsure, uncertainWords: words)
        var reading = Self.empty
        reading.lines = [line]
        return PageText(reading, baseLanguage: "en")
    }

    private static let empty = try! JSONDecoder().decode(HandwritingReading.self, from: Data("{}".utf8))

    private func correct(_ text: inout PageText, _ new: String) {
        let line = text.reading.lines[0]
        text.correct(line, original: new, modern: new, translation: text.line(line, language: "en").translation, language: "en")
    }

    // MARK: P8 – gleiche Wörter

    func testSameWordsAreChosenOneByOne() {
        var text = page("N. N. und N. Meyer", words: [word("N.", 1), word("N.", 3)])
        let line = text.reading.lines[0]
        text.choose("H.", line: line, word: line.uncertainWords[0])
        XCTAssertEqual(text.modern(line), "H. N. und N. Meyer")
        text.choose("K.", line: line, word: line.uncertainWords[1])
        XCTAssertEqual(text.modern(line), "H. N. und K. Meyer")
        XCTAssertEqual(text.original(line), "H. N. und K. Meyer")
    }

    func testChoiceFollowsTheWordAfterAHandEdit() {
        var text = page("der Sohn der Tür, der alten", words: [word("der", 3)])
        let line = text.reading.lines[0]
        correct(&text, "Ein Sohn der Tür, der alten")
        XCTAssertEqual(text.openWords(line).count, 1)
        text.choose("den", line: line, word: line.uncertainWords[0])
        XCTAssertEqual(text.modern(line), "Ein Sohn der Tür, den alten")
        XCTAssertEqual(text.original(line), "Ein Sohn der Tür, den alten")
    }

    func testThereAndBackInAnEditedLine() {
        var text = page("den Brief dem Vater", words: [word("dem", readings: [WordReading(text: "dem", confidence: "high"), WordReading(text: "den", confidence: "low")])])
        let line = text.reading.lines[0], dem = line.uncertainWords[0]
        correct(&text, "Den Brief dem Vater")
        text.choose("den", line: line, word: dem)
        XCTAssertEqual(text.modern(line), "Den Brief den Vater")
        text.choose("dem", line: line, word: dem)
        XCTAssertEqual(text.modern(line), "Den Brief dem Vater")
        // Klein geschrieben gibt es „den“ jetzt zweimal in der Zeile: Auch dann bleibt das erste unberührt.
        correct(&text, "den lieben Brief dem Vater")
        text.choose("den", line: line, word: dem)
        text.unchoose(line: line, word: dem)
        XCTAssertEqual(text.modern(line), "den lieben Brief dem Vater")
    }

    func testUnclearPlaceChangesNothing() {
        // Nummer 5 gibt es nicht; zwei Wörter nennen dieselbe Stelle; ältere Lesung ohne Nummer.
        for words in [[word("der", 5)], [word("der", 1), word("der", 1)], [UncertainWord(text: "der", readings: [], term: "")]] {
            var text = page("der Sohn der Tür", words: words)
            let line = text.reading.lines[0]
            XCTAssertEqual(text.choose("den", line: line, word: words[0]), [])
            XCTAssertEqual(text.modern(line), "der Sohn der Tür")
            XCTAssertEqual(text.openWords(line).count, words.count, "bleibt als fraglich sichtbar")
            XCTAssertTrue(text.marks(line, .modern).allSatisfy(\.isOpen))
        }
        // Von „N. N.“ wurde eines gestrichen: Welches, weiß niemand. Dann gilt die Zeile, wie sie von Hand steht.
        var text = page("N. N. und Meyer", words: [word("N.", 1)])
        correct(&text, "N. und Meyer")
        let line = text.reading.lines[0]
        XCTAssertEqual(text.choose("H.", line: line, word: line.uncertainWords[0]), [])
        XCTAssertEqual(text.modern(line), "N. und Meyer")
        XCTAssertTrue(text.openWords(line).isEmpty)
    }

    func testWordWithoutCounterpartChangesOnlyTheTranscription() {
        let only = UncertainWord(text: "d.", readings: [], term: "", textOriginal: "d.", nthOriginal: 1, textModern: "", nthModern: 0)
        var text = page("d. 14. Martii", "am 14. März", words: [only])
        let line = text.reading.lines[0]
        XCTAssertEqual(text.layers(line, only), [.original])
        XCTAssertEqual(text.choose("D.", line: line, word: only), [.original])
        XCTAssertEqual(text.original(line), "D. 14. Martii")
        XCTAssertEqual(text.modern(line), "am 14. März")
    }

    func testOldChoicesWithoutNumberLookAsBefore() {
        // Vor der Nummer im Schlüssel: „der“ stand einmal bzw. zweimal in der Zeile.
        let old = UncertainWord(text: "der", readings: [], term: "")
        for (before, after, isEdit) in [("Sohn der Tür", "Sohn den Tür", false), ("der Sohn der Tür", "den Sohn der Tür", true)] {
            let fresh = page(before, words: [old])
            var edits = PageEdits()
            edits.chosen = ["1-1|der": "den"]
            let text = PageText(fresh.reading, edits: edits, baseLanguage: "en")
            let line = text.reading.lines[0]
            XCTAssertEqual(text.modern(line), after)
            XCTAssertEqual(text.line(line, language: "en").isEdited, isEdit)
            // Noch einmal gespeichert und gelesen: unverändert.
            XCTAssertEqual(PageText(fresh.reading, edits: text.edits, baseLanguage: "en").modern(line), after)
        }
    }

    // MARK: P9 – Wahl wieder öffnen und zurücknehmen

    func testDecidedWordStaysReachableAndCanBeUndone() {
        let own = word("Thuer", modern: "Tür", nthModern: 1, readings: [WordReading(text: "Thier", confidence: "low", modern: "Tier")])
        var text = page("die Thuer", "die Tür", words: [own])
        let line = text.reading.lines[0]
        XCTAssertEqual(own.options(in: line, chosen: nil).map(\.text), ["Thuer", "Thier"], "Das zuerst gelesene Wort steht immer zur Wahl")
        text.choose("Thier", line: line, word: own)
        XCTAssertEqual(text.modern(line), "die Tier")
        XCTAssertTrue(text.openWords(line).isEmpty)
        XCTAssertEqual(text.decidedWords(line), [own])
        XCTAssertEqual(text.marks(line, .modern), [WordMark(word: own, range: 4..<8, isOpen: false)])
        XCTAssertTrue(text.isChanged(line), "„Erste Lesung wiederherstellen“ auch nach einer Wortwahl")
        text.unchoose(line: line, word: own)
        XCTAssertEqual(text.original(line), "die Thuer")
        XCTAssertEqual(text.modern(line), "die Tür")
        XCTAssertEqual(text.openWords(line), [own])
        XCTAssertFalse(text.isChanged(line))
        text.choose("Thier", line: line, word: own)
        text.reset(line)
        XCTAssertEqual(text.modern(line), "die Tür")
        XCTAssertFalse(text.isChanged(line))
    }

    func testTypingTheFirstReadingAgainClearsTheEdit() {
        var text = page("Liebe Mutter")
        let line = text.reading.lines[0]
        correct(&text, "Liebe Muter")
        XCTAssertTrue(text.line(line, language: "en").isEdited)
        correct(&text, "Liebe Mutter")
        XCTAssertFalse(text.line(line, language: "en").isEdited)
    }

    // MARK: P10 – Name ändert kein Datum

    private func event(_ original: String, person: String, date: String = "1843-03-14") -> PageText {
        var reading = page(original).reading
        reading.people = [Person(name: person, role: "", uncertain: false)]
        reading.events = [LifeEvent(kind: "birth", person: person, date: date, place: "", quote: "", uncertain: false, page: 1, line: 1)]
        return PageText(reading, baseLanguage: "en")
    }

    func testChangedNameNeverMovesTheDate() {
        for (old, new) in [("Marie", "Julie"), ("Maria", "Juliane"), ("Maier", "Junker"), ("Auguste", "Maie")] {
            var text = event("den 14. März 1843 \(old) Hansen", person: "\(old) Hansen", date: old == "Maier" ? "1843-05-14" : old == "Auguste" ? "1843-08-14" : "1843-03-14")
            let before = text.events[0].date
            correct(&text, "den 14. März 1843 \(new) Hansen")
            XCTAssertEqual(text.events[0].person, "\(new) Hansen")
            XCTAssertEqual(text.events[0].date, before, "\(old) → \(new)")
            XCTAssertFalse(text.events[0].uncertain)
        }
        // Auch ein Name, der wie ein Monat heißt.
        var text = event("Julius Meyer, den 14. Juli 1843", person: "Julius Meyer", date: "1843-07-14")
        correct(&text, "Junius Meyer, den 14. Juli 1843")
        XCTAssertEqual(text.events[0].date, "1843-07-14")
    }

    func testAgeNeverMovesTheDayButTheRealDayDoes() {
        var text = event("alt 14 Jahre, den 14. März 1843 Anna Hansen", person: "Anna Hansen")
        correct(&text, "alt 19 Jahre, den 14. März 1843 Anna Hansen")
        XCTAssertEqual(text.events[0].date, "1843-03-14")
        XCTAssertFalse(text.events[0].uncertain)
        correct(&text, "alt 14 Jahre, den 19. März 1843 Anna Hansen")
        XCTAssertEqual(text.events[0].date, "1843-03-19")
        correct(&text, "alt 14 Jahre, den 14. Mai 1843 Anna Hansen")
        XCTAssertEqual(text.events[0].date, "1843-05-14")
        // Vielleicht der Tag, vielleicht eine Hausnummer: Datum bleibt, bekommt aber ein „?“.
        var unclear = event("Haus 14 Anna Hansen", person: "Anna Hansen")
        correct(&unclear, "Haus 19 Anna Hansen")
        XCTAssertEqual(unclear.events[0].date, "1843-03-14")
        XCTAssertTrue(unclear.events[0].uncertain)
    }

    func testOnlyWholeMonthNamesCount() {
        for (word, number) in [("März", 3), ("Mart.", 3), ("Martii", 3), ("Sept.", 9), ("7ber", 9), ("août", 8), ("października", 10), ("Mai", 5)] {
            XCTAssertEqual(DateWords.month(word), number, word)
        }
        for word in ["Marie", "Maier", "Julie", "Auguste", "Janssen", "Decker", "Septima", "Marx"] { XCTAssertNil(DateWords.month(word), word) }
    }

    // MARK: P11 – Leseposition

    func testContentGrowingAboveKeepsTheTopLine() {
        func frames(_ height: CGFloat, offset: CGFloat) -> ScrollSnapshot {
            ScrollSnapshot(offset: offset, frames: (0..<20).map { index in
                let top = CGFloat(index) * (index <= 10 ? height : 50) + (index > 10 ? 10 * height - 500 : 0) - offset
                return LineFrame(id: "1-\(index)", top: top, bottom: top + (index < 10 ? height : 50))
            })
        }
        let before = frames(50, offset: 500), after = frames(100, offset: 500)
        XCTAssertEqual(ScrollAnchor.growth(from: before, to: after), 500, "Zehn Zeilen darüber sind je 50 gewachsen")
        XCTAssertEqual(ScrollAnchor.growth(from: before, to: frames(50, offset: 560)), 0, "Rollen ist kein Wachsen")
        XCTAssertEqual(ScrollAnchor.growth(from: ScrollSnapshot(offset: 0, frames: [LineFrame(id: "1-0", top: 200, bottom: 250)]),
                                           to: ScrollSnapshot(offset: 0, frames: [LineFrame(id: "1-0", top: 260, bottom: 310)])), 0, "Kopf im Bild bleibt stehen")
        var tracker = ReadingTracker()
        tracker.settle(at: 500)
        tracker.shift(by: 500)
        XCTAssertNil(tracker.line(offset: 1000, frames: after.frames))
    }

    // MARK: P12 – eigene Übersetzung

    func testOwnTranslationIsNeverOverwritten() {
        var text = page("der Vater", words: [word("der")])
        let line = text.reading.lines[0]
        text.correct(line, original: "der Vater", modern: "der Vater", translation: "my father", language: "en")
        text.choose("den", line: line, word: line.uncertainWords[0])
        XCTAssertTrue(text.line(line, language: "en").translationIsStale, "bleibt als überholt erkennbar")
        XCTAssertTrue(text.untranslated(in: "en").isEmpty, "wird nicht neu angefragt")
        text.store([line.id: LineTranslation(text: "the father", source: "den Vater")], language: "en")
        XCTAssertEqual(text.line(line, language: "en").translation, "my father")
    }

    func testRetakeAsksBeforeAnythingIsLost() {
        XCTAssertEqual(RetakeStep.next(isSaved: false, isBlocked: false), .ask)
        XCTAssertEqual(RetakeStep.next(isSaved: true, isBlocked: false), .retake)
        // Ist die Monatsmenge verbraucht, bleibt das Ergebnis offen.
        XCTAssertEqual(RetakeStep.next(isSaved: false, isBlocked: true), .showLimit)
    }

    // MARK: P15 – Monatszähler

    private final class Box { var values: [String: String] = [:] }

    private func store(_ box: Box) -> CounterStore { CounterStore(load: { box.values[$0] }, save: { box.values[$0] = $1 }) }

    private func day(_ year: Int, _ month: Int, _ day: Int = 15) -> Date {
        Calendar(identifier: .gregorian).date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    func testMonthlyPagesCountOnceAndStopAtTheLimit() {
        let box = Box()
        var today = day(2026, 5, 30)
        let pages = MonthlyPages(store: store(box), now: { today })
        pages.note("a"); pages.note("a")
        XCTAssertEqual(pages.used, 1, "Dieselbe Seite aus dem Zwischenspeicher zählt einmal")
        for i in 1..<MonthlyPages.limit { pages.note("p\(i)") }
        XCTAssertTrue(pages.isUsedUp)
        XCTAssertEqual(Calendar(identifier: .gregorian).component(.month, from: pages.renewal), 6)
        // App gelöscht und neu geladen: Der Speicher ist derselbe (Schlüsselbund).
        XCTAssertTrue(MonthlyPages(store: store(box), now: { today }).isUsedUp)
        today = day(2026, 4)
        XCTAssertEqual(pages.used, MonthlyPages.limit, "Uhr zurückgestellt: nicht wieder bei null")
        today = day(2026, 6, 2)
        XCTAssertEqual(pages.used, 0)
        XCTAssertFalse(pages.isUsedUp)
    }

    func testWronglySetClockDoesNotLockForYears() {
        let box = Box()
        var today = day(2036, 1)
        let pages = MonthlyPages(store: store(box), now: { today })
        for i in 0..<MonthlyPages.limit { pages.note("p\(i)") }
        today = day(2026, 5)
        XCTAssertFalse(pages.isUsedUp)
    }

    func testBoughtPagesWorkAfterTheMonthIsUsedUp() {
        let box = Box()
        box.values[PackPages.coreKey] = "2"
        let today = day(2026, 5)
        let month = MonthlyPages(store: store(box), now: { today }), pack = PackPages(store: store(box))
        for i in 0..<MonthlyPages.limit { PageAllowance.record("p\(i)", month: month, pack: pack) }
        XCTAssertEqual(pack.left(of: 2), 2, "Die Monatsseiten kosten kein Paket")
        XCTAssertFalse(PageAllowance.isBlocked(hasPlan: true, month: month, packLeft: pack.left(of: 2)))
        PageAllowance.record("x", month: month, pack: pack)
        PageAllowance.record("x", month: month, pack: pack)
        XCTAssertEqual(pack.left(of: 2), 1)
        PageAllowance.record("y", month: month, pack: pack)
        XCTAssertTrue(PageAllowance.isBlocked(hasPlan: true, month: month, packLeft: pack.left(of: 2)))
        XCTAssertFalse(PageAllowance.isBlocked(hasPlan: false, month: month, packLeft: 0), "Ohne Abo entscheidet der Kern")
        // Nächster Start: mit dem Vorrat des Kerns verrechnet, nicht doppelt.
        pack.settle(); pack.settle()
        XCTAssertEqual(box.values[PackPages.coreKey], "0")
        XCTAssertEqual(pack.spent, 0)
    }

    // MARK: Kleinere Funde

    func testMovingLinesDownAndBackRestoresEveryPlace() {
        var reading = Self.empty
        reading.lines = (1...9).map { ReadLine(page: 1, line: $0, top: Double($0) * 0.1, bottom: Double($0) * 0.1 + 0.08, original: "a", modern: "a", translation: "", legibility: .sure) }
        var text = PageText(reading, baseLanguage: "en")
        text.move(reading.lines[2], to: 0.10, withLinesBelow: true)
        XCTAssertLessThanOrEqual(text.position(reading.lines[8]).bottom, 1.0001)
        text.move(reading.lines[2], to: 0, withLinesBelow: true)
        for line in reading.lines { XCTAssertEqual(text.position(line).top, line.top, accuracy: 0.0001) }
        XCTAssertTrue(text.edits.offsets.isEmpty)
    }

    func testTwoLinesWithTheSameNumberStaySeparate() throws {
        let reading = try JSONDecoder().decode(HandwritingReading.self, from: Data(#"""
        {"lines":[{"page":1,"line":5,"top":0.4,"bottom":0.5,"original":"Haus Meyer","modern":"Haus Meyer"},
        {"page":1,"line":5,"top":0.4,"bottom":0.5,"original":"Randnotiz","modern":"Randnotiz"}]}
        """#.utf8))
        XCTAssertEqual(Set(reading.lines.map(\.id)).count, 2)
        var text = PageText(reading, baseLanguage: "en")
        text.correct(reading.lines[1], original: "Notiz", modern: "Notiz", translation: "", language: "en")
        XCTAssertEqual(text.modern(reading.lines[0]), "Haus Meyer")
        XCTAssertEqual(text.modern(reading.lines[1]), "Notiz")
        // Gespeichert und wieder gelesen: dieselben Kennungen.
        let again = try JSONDecoder().decode(HandwritingReading.self, from: JSONEncoder().encode(reading))
        XCTAssertEqual(again.lines.map(\.id), reading.lines.map(\.id))
    }
}
