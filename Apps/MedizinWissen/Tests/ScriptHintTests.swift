import SwiftData
import XCTest
@testable import MedizinWissen

/// Ausschnitt mit Überschrift und die Skriptstelle nach einer falschen Antwort.
final class ScriptHintTests: XCTestCase {
    /// Eigener Speicher im Arbeitsspeicher, damit SwiftData-Objekte in den Tests sicher angelegt werden können.
    private var container: ModelContainer?

    override func setUpWithError() throws {
        container = try ModelContainer(for: Deck.self, StudyCard.self, Review.self, ExamRecord.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func line(_ text: String, y: CGFloat, x: CGFloat = 0.1) -> SourceFinder.Line {
        let parts = text.split(separator: " ").map(String.init)
        let step = 0.7 / CGFloat(max(parts.count, 1))
        let words = parts.enumerated().map { index, part in
            SourceFinder.Word(text: part, box: CGRect(x: x + CGFloat(index) * step, y: y, width: step * 0.9, height: 0.03))
        }
        return SourceFinder.Line(text: text, box: CGRect(x: x, y: y, width: 0.7, height: 0.03), words: words)
    }

    /// Jede Überschrift der Beispielseiten beginnt einen Abschnitt, und jede Zeile gehört zu genau einem.
    func testSectionsStartAtTheHeadings() throws {
        for name in SampleDeck.names {
            for language in ["de", "en"] {
                let page = try XCTUnwrap(SampleDeck.page(name, language: language))
                let lines = page.lines
                let sections = SourceFinder.sections(lines)
                let heads = zip(page.page, lines).filter { $0.0.hasPrefix("# ") }.map { $0.1 }
                XCTAssertEqual(sections.count, heads.count, "\(name) \(language)")
                for (section, head) in zip(sections, heads) { XCTAssertEqual(section.top, head.box.minY, accuracy: 0.001, head.text) }
                for line in lines { XCTAssertEqual(sections.filter { $0.contains(line.box) }.count, 1, line.text) }
            }
        }
    }

    func testHeadingAloneBelongsToTheTextBelow() {
        let rows: [CGFloat] = [0.10, 0.14, 0.18, 0.22, 0.30, 0.38, 0.42, 0.46]
        let lines = rows.map { line("Zeile \($0)", y: $0) }
        let sections = SourceFinder.sections(lines)
        XCTAssertEqual(sections.last?.top ?? 0, 0.30, accuracy: 0.001)
        XCTAssertEqual(sections.last?.bottom ?? 0, 0.49, accuracy: 0.001)
        // Eine Randnotiz neben einer Zeile ist keine eigene Zeile.
        let note = SourceFinder.Line(text: "wichtig!", box: CGRect(x: 0.8, y: 0.135, width: 0.1, height: 0.04))
        XCTAssertEqual(SourceFinder.sections(lines + [note]).count, sections.count)
        XCTAssertTrue(SourceFinder.sections([]).isEmpty)
        XCTAssertTrue(SourceFinder.sections(Array(lines.prefix(2))).isEmpty)
    }

    /// Startseite: Der Ausschnitt beginnt mit der Überschrift, zeigt die gefragte Zeile ganz und schneidet keine andere an.
    func testWindowStartsWithTheHeading() throws {
        for name in SampleDeck.names {
            for language in ["de", "en"] {
                let lines = try XCTUnwrap(SampleDeck.page(name, language: language)).lines
                let sections = SourceFinder.sections(lines)
                let places = try XCTUnwrap(SampleDeck.analysis(name, language: language)).cards.compactMap(\.place)
                let strips = places.flatMap(\.answer)
                for place in places {
                    let section = try XCTUnwrap(sections.first { $0.contains(place.line) })
                    for target in [140, 215] as [CGFloat] {
                        let crop = PageWindow.crop(place, page: SampleDeck.photoSize, view: 393, target: target, zoom: 1.27, strips: strips, section: section)
                        let top = -crop.page.minY / crop.page.height
                        let bottom = top + crop.height / crop.page.height
                        let first = try XCTUnwrap(lines.first { $0.box.midY > top })
                        XCTAssertEqual(first.box.minY, section.top, accuracy: 0.001, "\(name) \(language) \(target): \(first.text)")
                        XCTAssertGreaterThan(bottom, place.line.maxY)
                        for line in lines {
                            for edge in [top, bottom] { XCTAssertFalse(edge > line.box.minY && edge < line.box.maxY, "\(name): \(line.text)") }
                        }
                    }
                }
            }
        }
    }

    /// Steht die Überschrift zu weit oben, bleibt der Ausschnitt wie ohne Abschnitt.
    func testFarHeadingChangesNothing() {
        let row = CGRect(x: 0.1, y: 0.7, width: 0.7, height: 0.03)
        let place = Place(line: row, answer: [CGRect(x: 0.3, y: 0.7, width: 0.2, height: 0.03)])
        let far = PageSection(top: 0.1, bottom: 0.8, left: 0.1)
        let page = CGSize(width: 1000, height: 1414)
        let plain = PageWindow.crop(place, page: page, view: 393, target: 215, zoom: 1.27)
        let same = PageWindow.crop(place, page: page, view: 393, target: 215, zoom: 1.27, section: far)
        XCTAssertEqual(plain.page, same.page)
        XCTAssertEqual(plain.height, same.height)
    }

    func testSectionsAreRemembered() throws {
        let name = "ScriptHintTests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        defer { defaults.removePersistentDomain(forName: name) }
        XCTAssertNil(PageSections.saved("a-1", defaults: defaults))
        let sections = [PageSection(top: 0.1, bottom: 0.3, left: 0.05), PageSection(top: 0.4, bottom: 0.9, left: 0.05)]
        PageSections.save(sections, for: "a-1", defaults: defaults)
        XCTAssertEqual(PageSections.saved("a-1", defaults: defaults), sections)
        PageSections.save([], for: "b-1", defaults: defaults)
        XCTAssertEqual(PageSections.saved("b-1", defaults: defaults), [])
        for number in 0..<PageSections.most { PageSections.save(sections, for: "c-\(number)", defaults: defaults) }
        XCTAssertLessThanOrEqual(defaults.dictionary(forKey: PageSections.savedKey)?.count ?? 0, PageSections.most)
    }

    /// „Folge: absoluter Insulinmangel“ steht gleich unter der gesuchten Zeile und verriete die richtige Antwort.
    func testHintHidesTheRightAnswerNearby() throws {
        let deck = try XCTUnwrap(SampleDeck.analysis(language: "de")).makeDeck(photos: [])
        let lines = try XCTUnwrap(SampleDeck.page(language: "de")).lines
        let card = try XCTUnwrap(deck.cards.first { $0.isQuestion && $0.options.contains { $0.hasPrefix("Absoluter Insulinmangel") } })
        let hint = try XCTUnwrap(ScriptHint(card, lines: lines))
        let result = try XCTUnwrap(lines.first { $0.text.hasPrefix("Folge:") })
        let covered = hint.traces.filter { $0.midY > result.box.minY && $0.midY < result.box.maxY }
        XCTAssertEqual(covered.count, 1)
        XCTAssertEqual(covered.first?.minX ?? 0, result.words[1].box.minX, accuracy: 0.001)
        XCTAssertEqual(covered.first?.maxX ?? 0, result.words[2].box.maxX, accuracy: 0.001)
        // „Insulinresistenz“ steht in einer falschen Antwort und bleibt lesbar.
        let other = try XCTUnwrap(lines.first { $0.text.hasPrefix("Typ 2:") })
        XCTAssertFalse(hint.traces.contains { $0.midY > other.box.minY && $0.midY < other.box.maxY })
        XCTAssertNotNil(hint.section)
        // Nichts liegt doppelt über der Stelle selbst.
        let place = try XCTUnwrap(card.place)
        for trace in hint.traces { XCTAssertFalse(place.answer.contains { $0.insetBy(dx: 0.002, dy: 0.01).intersects(trace) }) }
    }

    /// Ohne Stelle oder ohne lesbare Zeilen gibt es keinen Ausschnitt, dann bleibt der Buchstabe unter dem Streifen.
    func testNoHintWithoutPlaceOrLines() throws {
        let deck = try XCTUnwrap(SampleDeck.analysis(language: "de")).makeDeck(photos: [])
        let lines = try XCTUnwrap(SampleDeck.page(language: "de")).lines
        let question = try XCTUnwrap(deck.cards.first(where: \.isQuestion))
        XCTAssertNil(ScriptHint(question, lines: []))
        let plain = try XCTUnwrap(deck.cards.first { !$0.isQuestion })
        XCTAssertNil(ScriptHint(plain, lines: lines))
        question.place = nil
        XCTAssertNil(ScriptHint(question, lines: lines))
    }

    func testSameWordKeepsDifferentWordsApart() {
        XCTAssertTrue(SourceFinder.isSameWord("zerstort", "zerstorung"))
        XCTAssertTrue(SourceFinder.isSameWord("absolut", "absoluter"))
        XCTAssertFalse(SourceFinder.isSameWord("insulinmangel", "insulinresistenz"))
        XCTAssertFalse(SourceFinder.isSameWord("typ", "typisch"))
    }

    /// Antippen auf der Startseite beginnt genau mit der gezeigten Frage; das übrige Fällige folgt einmal.
    func testRoundStartsWithTheShownQuestion() {
        let cards = (0..<4).map { StudyCard(front: "F\($0)", back: "A") }
        let round = Repetition.session(startingWith: cards[2], cards, minutes: 20)
        XCTAssertEqual(round.map(\.front), ["F2", "F0", "F1", "F3"])
    }
}
