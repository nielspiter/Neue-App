import PhotoCore
import SwiftData
import XCTest
@testable import MedizinWissen

/// Neue Startseite: die erste Frage auf der eigenen Seite.
@MainActor
final class BoldStartTests: XCTestCase {
    private var container: ModelContainer?

    override func setUp() async throws {
        container = try ModelContainer(for: Deck.self, StudyCard.self, Review.self, ExamRecord.self,
                                       configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    /// Der große Ausschnitt schneidet keine Zeile an, zeigt die gefragte ganz, füllt den Platz und endet nicht mit einer Überschrift.
    func testTallWindowEndsBetweenLines() throws {
        for name in SampleDeck.names {
            for language in ["de", "en"] {
                let lines = try XCTUnwrap(SampleDeck.page(name, language: language)).lines
                let rows = try XCTUnwrap(PageRows(lines))
                let places = try XCTUnwrap(SampleDeck.analysis(name, language: language)).cards.compactMap(\.place)
                for place in places {
                    for target in [180, 290, 435, 560] as [CGFloat] {
                        let crop = PageWindow.crop(place, page: SampleDeck.photoSize, view: 420, target: target, zoom: 1.27, rows: rows)
                        let top = -crop.page.minY / crop.page.height
                        let bottom = top + crop.height / crop.page.height
                        XCTAssertLessThanOrEqual(crop.height, target + 1, "\(name) \(language)")
                        XCTAssertGreaterThan(crop.height, 60)
                        XCTAssertLessThan(top, place.line.minY)
                        XCTAssertGreaterThan(bottom, place.line.maxY)
                        for box in rows.boxes {
                            for edge in [top, bottom] { XCTAssertFalse(edge > box.minY && edge < box.maxY, "\(name) \(language) \(target)") }
                        }
                        let last = rows.boxes.indices.last { rows.boxes[$0].midY < bottom }
                        if let last { XCTAssertFalse(rows.heads.contains(last), "\(name) \(language) \(target)") }
                    }
                }
            }
        }
    }

    func testFirstQuestionStartsWithItsHeading() throws {
        let rows = try XCTUnwrap(PageRows(try XCTUnwrap(SampleDeck.page("diabetes", language: "de")).lines))
        let place = try XCTUnwrap(SampleDeck.analysis("diabetes", language: "de")?.cards.first?.place)
        let edges = rows.edges(around: place.line, limit: 0.57)
        XCTAssertEqual(rows.boxes.first { $0.midY > edges.top }?.minY, rows.boxes.first?.minY)
    }

    /// Der Ausschnitt hört mit einem ganzen Abschnitt auf, auf großen wie auf kleinen iPhones.
    func testWindowEndsWithAWholeSection() throws {
        let rows = try XCTUnwrap(PageRows(try XCTUnwrap(SampleDeck.page("diabetes", language: "de")).lines))
        let place = try XCTUnwrap(SampleDeck.analysis("diabetes", language: "de")?.cards.first?.place)
        let screens: [(view: CGFloat, target: CGFloat)] = [(420, 458), (393, 420), (375, 295)]
        for screen in screens {
            let crop = PageWindow.crop(place, page: SampleDeck.photoSize, view: screen.view, target: screen.target, zoom: 1.27, rows: rows)
            let bottom = (crop.height - crop.page.minY) / crop.page.height
            let last = try XCTUnwrap(rows.boxes.indices.last { rows.boxes[$0].midY < bottom })
            XCTAssertTrue(rows.heads.contains(last + 1), "\(screen.view)")
            XCTAssertGreaterThan(crop.height, screen.target * 0.5)
        }
    }

    /// Eine stille Lücke nimmt die Farbe des Papiers an, nicht die der Schrift.
    func testBlankTakesThePaperColor() throws {
        let size = CGSize(width: 200, height: 40)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor(red: 0.8, green: 0.8, blue: 0.8, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            UIColor.black.setFill()
            for x in stride(from: 10, to: 190, by: 10) { context.fill(CGRect(x: x, y: 12, width: 2, height: 16)) }
        }
        let tones = PaperTone.read(image, CGRect(x: 0, y: 0.2, width: 1, height: 0.6))
        XCTAssertEqual(tones.count, 2)
        for tone in tones.flatMap({ $0 }) { XCTAssertEqual(tone, 0.8, accuracy: 0.02) }
    }

    /// Nichts mehr offen: auf großen iPhones das ganze Blatt, auf dem SE ein Ausschnitt.
    func testWholeSheetOnlyWhereItStaysReadable() {
        XCTAssertNotNil(QuestionFit.wholeWidth(room: 480, screen: 420))
        XCTAssertNil(QuestionFit.wholeWidth(room: 290, screen: 375))
    }

    func testRowsSurviveStorage() throws {
        let rows = try XCTUnwrap(PageRows(try XCTUnwrap(SampleDeck.page("kidney", language: "de")).lines))
        XCTAssertEqual(PageRows(numbers: rows.numbers), rows)
        XCTAssertNil(PageRows(numbers: []))
        XCTAssertNil(PageRows(numbers: [9, 1]))
        XCTAssertNil(PageRows([]))
        XCTAssertTrue(ProfileScreen.ownKeys.contains(PageRows.savedKey))
    }

    private func card(_ front: String, y: CGFloat?, due: Date, isCase: Bool = false) -> StudyCard {
        let card = StudyCard(front: front, back: "Antwort")
        if let y {
            let row = CGRect(x: 0.1, y: y, width: 0.7, height: 0.03)
            card.place = Place(line: row, answer: [CGRect(x: 0.3, y: y, width: 0.2, height: 0.03)])
        }
        if isCase { card.options = ["a", "b", "c", "d", "e"] }
        card.due = due
        return card
    }

    /// Ältestes zuerst, sonst von oben nach unten; ohne Fundstelle danach, Fallfragen zuletzt.
    func testOrder() throws {
        let context = try XCTUnwrap(container).mainContext
        let deck = Deck(title: "Skript", subject: "other")
        context.insert(deck)
        let old = Date(timeIntervalSince1970: 1_000_000)
        let later = old.addingTimeInterval(86_400)
        let cards = [card("Fall", y: 0.1, due: later, isCase: true), card("ohne", y: nil, due: later), card("unten", y: 0.6, due: later),
                     card("oben", y: 0.2, due: later), card("alt", y: 0.9, due: old)]
        for card in cards { deck.add(card) }
        XCTAssertEqual(TodayQueue.order(cards).map(\.front), ["alt", "oben", "unten", "ohne", "Fall"])
    }

    /// Eine halb fertige Runde geht mit der nächsten Nummer weiter; „Nochmal“ zählt erst mit, wenn es wieder offen ist.
    func testAnsweredToday() throws {
        let context = try XCTUnwrap(container).mainContext
        let calendar = TextLanguage.calendar
        let now = try XCTUnwrap(calendar.date(bySettingHour: 15, minute: 0, second: 0, of: .now))
        let cards = (0..<5).map { card("\($0)", y: nil, due: now.addingTimeInterval(-86_400)) }
        for card in cards { context.insert(card) }
        XCTAssertEqual(TodayQueue.answered(cards, now: now), 0)
        Repetition.apply(.sure, to: cards[0], now: now)
        Repetition.apply(.again, to: cards[1], now: now)
        XCTAssertEqual(TodayQueue.answered(cards, now: now), 2)
        XCTAssertEqual(TodayQueue.answered(cards, now: now) + Repetition.dueCards(cards, now: now).count, 5)
        let soon = now.addingTimeInterval(11 * 60)
        XCTAssertEqual(TodayQueue.answered(cards, now: soon) + Repetition.dueCards(cards, now: soon).count, 5)
    }

    /// Nur die gefragte Stelle ist grün, Offenes eine stille Lücke, Gewusstes hell.
    func testMarksAroundTheQuestion() throws {
        let context = try XCTUnwrap(container).mainContext
        let deck = Deck(title: "Skript", subject: "other")
        context.insert(deck)
        let past = Date.now.addingTimeInterval(-86_400)
        let asked = card("gefragt", y: 0.2, due: past)
        let open = card("offen", y: 0.4, due: past)
        let known = card("gewusst", y: 0.6, due: .distantFuture)
        for card in [asked, open, known] { deck.add(card) }
        let marks = deck.asking(asked, look: .covered(lifted: true), coming: [asked, open])
        XCTAssertEqual(marks.map(\.look), [.known, .blank, .covered(lifted: true)])
        XCTAssertEqual(marks.last?.id, asked.id.uuidString)
        asked.place = nil
        XCTAssertTrue(deck.asking(asked, look: .covered(lifted: true), coming: []).isEmpty)
    }

    /// Kein Wort bricht im Wort, und der Ausschnitt bleibt in seinen Grenzen.
    func testTitleAndWindowFit() {
        XCTAssertEqual(QuestionFit.size("Welches Hormon?", screen: 420, scale: 1), 36)
        XCTAssertEqual(QuestionFit.size("Welches Hormon?", screen: 375, scale: 1), 29)
        let word = "Glukosurieuntersuchung"
        let size = QuestionFit.size(word, screen: 375, scale: 1.45)
        let font = UIFont.systemFont(ofSize: size * 1.45, weight: .semibold)
        XCTAssertLessThanOrEqual((word as NSString).size(withAttributes: [.font: font]).width, 335)
        let short = StudyCard(front: "Welches Hormon senkt den Blutzucker?", back: "Insulin.")
        let long = StudyCard(front: short.front, back: String(repeating: "Eine lange Antwort. ", count: 20))
        let high = QuestionFit.target(short, room: 650, after: 630, used: 35, screen: 420, scale: 1)
        let low = QuestionFit.target(long, room: 650, after: 630, used: 35, screen: 420, scale: 1)
        XCTAssertGreaterThan(high, low)
        XCTAssertGreaterThanOrEqual(low, QuestionFit.leastHeight)
        XCTAssertLessThanOrEqual(high, QuestionFit.mostHeight)
        // Der Ausschnitt füllt den Platz unter der Frage, statt eine leere Fläche zu lassen.
        XCTAssertGreaterThan(high, 440)
    }

    /// iPhone SE: Die Reihe der Skripte beginnt ganz unter dem Knopf statt angeschnitten darüber.
    func testDecksStartBelowTheFold() {
        XCTAssertEqual(FoldStack.tops([410, 290, 40], fold: 463, most: 0.75), [0, 463, 753])
        XCTAssertEqual(FoldStack.tops([130, 290, 40], fold: 463, most: 0.75), [0, 130, 420])
        XCTAssertEqual(FoldStack.tops([410, 500], fold: 463, most: 0.75), [0, 410])
    }

    /// Bis die dunkle Seite umgerechnet ist, steht das unbearbeitete Foto da.
    func testPageNeverStaysEmpty() async throws {
        let page = PageRef(key: "test-\(UUID().uuidString)", load: { SampleDeck.pageJPEG("diabetes", language: "de") })
        let plain = await PageStore.plain(page)
        XCTAssertEqual(plain?.isPale, true)
        let dark = await PageStore.image(page, dark: true, evened: true)
        XCTAssertNotNil(dark)
        XCTAssertNotNil(PageStore.cached(page.key, dark: true, evened: true))
    }

    /// Die Frage der Startseite steht vorn in der Runde, gezählt wird dort wie immer.
    func testSessionKeepsTheCount() {
        let cards = (0..<3).map { card("\($0)", y: nil, due: .distantPast) }
        let round = LearnSession(cards: cards, entry: .uncover(0.5), before: 2, after: 4)
        XCTAssertEqual(round.cards.first?.front, "0")
        XCTAssertEqual(round.before + round.cards.count + round.after, 9)
        XCTAssertEqual(LearnSession(cards: cards).entry, .plain)
    }
}
