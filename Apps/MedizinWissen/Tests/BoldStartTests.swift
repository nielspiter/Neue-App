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

    private let size = SampleDeck.photoSize

    /// Großes Foto: Die gefragte Stelle steht nahe der Mitte, keine Zeile ist rechts, links oder an der Karte angeschnitten, und weder
    /// Papierfarbe noch Kopfzeile liegen auf der gefragten Zeile.
    func testStageShowsTheAskedLineInTheMiddle() throws {
        let views: [CGSize] = [CGSize(width: 375, height: 200), CGSize(width: 375, height: 275), CGSize(width: 393, height: 390), CGSize(width: 440, height: 500)]
        for name in SampleDeck.names {
            for language in ["de", "en"] {
                let rows = try XCTUnwrap(PageRows(try XCTUnwrap(SampleDeck.page(name, language: language)).lines))
                let places = try XCTUnwrap(SampleDeck.analysis(name, language: language)).cards.compactMap(\.place)
                XCTAssertFalse(places.isEmpty)
                for place in places {
                    for view in views {
                        for cover in [CGFloat(0), StageFit.header] { check(place, rows: rows, view: view, cover: cover, note: "\(name) \(language) \(view)") }
                    }
                }
            }
        }
    }

    private func check(_ place: Place, rows: PageRows, view: CGSize, cover: CGFloat, note: String) {
        let crop: StageCrop = StageFit.crop(place, rows: rows, page: size, view: view, cover: cover)
        let asked: CGRect = crop.box(place.line)
        // In der Mitte, außer die Seite beginnt oder endet dort: Dann steht ihre erste oder letzte Zeile nah an der Kante statt leeren Papiers.
        let first: CGFloat = rows.boxes.map { crop.box($0).minY }.min() ?? 0
        let last: CGFloat = rows.boxes.map { crop.box($0).maxY }.max() ?? 0
        XCTAssertGreaterThanOrEqual(asked.minY, cover + 9, note)
        XCTAssertLessThanOrEqual(asked.maxY, view.height, note)
        XCTAssertLessThan(first - cover, StageFit.air + 32, "Oben bleibt kein leeres Papier. " + note)
        if first < cover, last > view.height { XCTAssertEqual(asked.midY, view.height / 2, accuracy: 32, note) }
        XCTAssertLessThanOrEqual(crop.topSolid, asked.minY + 1, note)
        XCTAssertGreaterThanOrEqual(crop.bottomClear, asked.maxY, note)
        XCTAssertLessThan(crop.topSolid, crop.topClear, note)
        XCTAssertLessThan(crop.bottomClear, crop.bottomSolid, note)
        XCTAssertLessThanOrEqual(crop.page.minX, 0, note)
        XCTAssertGreaterThanOrEqual(crop.page.maxX, view.width - 0.01, note)
        for box in rows.boxes {
            let line: CGRect = crop.box(box)
            guard line.midY > crop.topSolid, line.midY < view.height else { continue }
            XCTAssertGreaterThan(line.minX, 4, note)
            XCTAssertLessThan(line.maxX, view.width - 4, note)
            XCTAssertLessThan(line.maxY, view.height + 1, note)
        }
    }

    /// Ohne erkannte Zeilen und bei einem Foto im Querformat bleibt die Stelle im Bild.
    func testStageWithoutRowsOrWithAWidePage() {
        let place = Place(line: CGRect(x: 0.1, y: 0.9, width: 0.8, height: 0.03), answer: [CGRect(x: 0.4, y: 0.9, width: 0.3, height: 0.03)])
        for page in [CGSize(width: 1400, height: 2000), CGSize(width: 2000, height: 1000)] {
            for view in [CGSize(width: 375, height: 250), CGSize(width: 393, height: 390)] {
                let crop: StageCrop = StageFit.crop(place, rows: nil, page: page, view: view)
                let answer: CGRect = crop.box(place.answer[0])
                XCTAssertTrue(answer.minX >= 0 && answer.maxX <= view.width, "\(page)")
                XCTAssertTrue(answer.minY >= 0 && answer.maxY <= view.height, "\(page)")
            }
        }
        // Leere Fläche beim ersten Zeichnen: keine Division durch 0.
        let empty: StageCrop = StageFit.crop(place, rows: nil, page: .zero, view: .zero)
        XCTAssertTrue(empty.page.minX.isFinite && empty.page.minY.isFinite)
    }

    /// Der grüne Streifen ragt links, rechts, oben und unten über die erkannten Wörter hinaus, samt dem hochstehenden Ende.
    func testStripCoversTheWholeAnswer() {
        let word = CGRect(x: 0.1, y: 0.2, width: 0.3, height: 0.03)
        let page = CGSize(width: 480, height: 690)
        let box: CGRect = ScriptPage.covering(ScriptPage.box(for: word, page: page))
        XCTAssertLessThan(box.minX + box.height * 0.07, word.minX * page.width)
        XCTAssertGreaterThan(box.maxX - box.height * 0.05, word.maxX * page.width)
        XCTAssertLessThan(box.minY, word.minY * page.height)
        XCTAssertGreaterThan(box.maxY, word.maxY * page.height)
    }

    /// Das große Foto zeigt auch andere Abschnitte: Stehen die verdeckten Wörter dort noch einmal, sind sie ebenfalls verdeckt.
    func testRepeatedAnswerIsHiddenToo() {
        func line(_ text: String, y: CGFloat) -> SourceFinder.Line {
            let words = text.split(separator: " ").enumerated().map { index, part in
                SourceFinder.Word(text: String(part), box: CGRect(x: 0.1 + CGFloat(index) * 0.15, y: y, width: 0.14, height: 0.03))
            }
            return SourceFinder.Line(text: text, box: CGRect(x: 0.1, y: y, width: 0.15 * CGFloat(words.count), height: 0.03), words: words)
        }
        let lines = [line("Glukagon hebt Blutzucker", y: 0.1), line("Insulin senkt Blutzucker", y: 0.2), line("Therapie braucht Insulin", y: 0.3)]
        let place = Place(line: lines[1].box, answer: [lines[1].words[0].box])
        let found = AnswerRepeats.of(place, question: "Was senkt den Blutzucker?", in: lines)
        XCTAssertEqual(found.count, 1)
        XCTAssertEqual(found.first?.midY ?? 0, 0.315, accuracy: 0.01)
        XCTAssertTrue(AnswerRepeats.of(place, question: "Was macht Insulin?", in: lines).isEmpty)
        XCTAssertTrue(AnswerRepeats.of(place, question: "", in: []).isEmpty)
    }

    /// Die Farbe hinter der Uhr passt immer zum Aussehen.
    func testShadeKeepsTheClockReadable() {
        XCTAssertNotNil(PaperShade.of([[0.9, 0.9, 0.92], [0.86, 0.87, 0.9]], isDark: false))
        XCTAssertNil(PaperShade.of([[0.2, 0.2, 0.2]], isDark: false))
        XCTAssertNil(PaperShade.of([[0.9, 0.9, 0.9]], isDark: true))
        XCTAssertNotNil(PaperShade.of([[0.16, 0.17, 0.2]], isDark: true))
        XCTAssertNil(PaperShade.of([], isDark: false))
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

    /// Das Foto bekommt, was die Karte übrig lässt. Auf dem iPhone SE stehen Frage, Knopf und Hinweis damit ohne Rollen im Bild.
    func testPhotoTakesTheRest() {
        XCTAssertEqual(StageFit.photo(room: 660, card: 320), 340)
        XCTAssertEqual(StageFit.photo(room: 592, card: 320), 272)
        XCTAssertEqual(StageFit.photo(room: 592, card: 560), StageFit.least)
        XCTAssertEqual(StageFit.photo(room: 800, card: 200), 496)
        let line = T("start.exam.in.one", 1) + " " + T("today.minutes", 2)
        for front in ["Welches Hormon senkt den Blutzucker?", "Ab welcher Nüchtern-Plasmaglukose spricht man von Diabetes?"] {
            let card: CGFloat = QuestionFit.startHeight(front, line: line, screen: 375, scale: 1)
            XCTAssertLessThanOrEqual(card, 592 - StageFit.least, front)
        }
        XCTAssertLessThanOrEqual(QuestionFit.emptyHeight(screen: 375, scale: 1), 592 - StageFit.least)
        let long: CGFloat = QuestionFit.startHeight(String(repeating: "Welches Hormon senkt den Blutzucker? ", count: 12), line: line, screen: 375, scale: 1)
        XCTAssertGreaterThan(long, 592 - StageFit.least, "Dann steht der Knopf fest am unteren Rand.")
    }

    /// Alles fertig: Gezeigt wird die zuletzt geübte Stelle von heute, sonst die, die als Nächstes kommt; die Zeile darüber nennt ihre Frage.
    func testDoneShowsWhatWasLearned() throws {
        let context = try XCTUnwrap(container).mainContext
        let calendar = TextLanguage.calendar
        let now = try XCTUnwrap(calendar.date(bySettingHour: 15, minute: 0, second: 0, of: .now))
        let deck = Deck(title: "Skript", subject: "other")
        deck.photos = [Data([1])]
        context.insert(deck)
        let soon = card("bald", y: 0.5, due: now.addingTimeInterval(86_400))
        let late = card("später", y: 0.2, due: now.addingTimeInterval(5 * 86_400))
        for card in [soon, late] { deck.add(card) }
        let next = try XCTUnwrap(TodayQueue.finished([late, soon], now: now))
        XCTAssertEqual(next.card.front, "bald")
        XCTAssertFalse(next.isToday)
        late.lastSeen = now.addingTimeInterval(-600)
        let seen = try XCTUnwrap(TodayQueue.finished([late, soon], now: now))
        XCTAssertEqual(seen.card.front, "später")
        XCTAssertTrue(seen.isToday)
        XCTAssertNil(TodayQueue.finished([], now: now))
        for key in ["today.done.seen", "today.done.soon"] { XCTAssertTrue(T(key, "Insulin?").contains("Insulin?")) }
        let plain: CGFloat = QuestionFit.doneHeight(caption: nil, line: "Fertig.", screen: 375, scale: 1)
        XCTAssertGreaterThan(QuestionFit.doneHeight(caption: "Heute geübt", line: "Fertig.", screen: 375, scale: 1), plain)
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
        known.lastSeen = .now
        let marks = deck.asking(asked, look: .covered(lifted: true), coming: [asked, open])
        XCTAssertEqual(marks.map(\.look), [.known, .blank, .covered(lifted: true)])
        XCTAssertEqual(marks.last?.id, asked.id.uuidString)
        asked.place = nil
        XCTAssertTrue(deck.asking(asked, look: .covered(lifted: true), coming: []).isEmpty)
    }

    /// Aufdecken zeigt nur die gefragte Antwort: Was an einem früheren Tag saß und heute nicht gefragt ist, bleibt eine Lücke.
    func testRevealOpensOnlyTheAskedGap() throws {
        let context = try XCTUnwrap(container).mainContext
        let deck = Deck(title: "Skript", subject: "other")
        context.insert(deck)
        let asked = card("Insulin", y: 0.2, due: Date.now.addingTimeInterval(-86_400))
        let earlier = card("Glukagon", y: 0.3, due: .distantFuture)
        earlier.lastSeen = Date.now.addingTimeInterval(-9 * 86_400)
        for card in [asked, earlier] { deck.add(card) }
        func look(_ answered: Set<UUID> = []) -> PageMark.Look? {
            deck.asking(asked, look: .peeled(1), coming: [], answered: answered).first { $0.id == earlier.id.uuidString }?.look
        }
        XCTAssertEqual(look(), .blank)
        XCTAssertEqual(deck.unasked(around: asked.place, of: asked, coming: []).map(\.id), [earlier.id.uuidString])
        XCTAssertEqual(look([earlier.id]), .known, "In dieser Runde beantwortet.")
        earlier.lastSeen = .now
        XCTAssertEqual(look(), .known, "Heute beantwortet.")
        XCTAssertTrue(deck.unasked(around: asked.place, of: asked, coming: []).isEmpty)
    }

    /// Dieselbe Prüfung am Beispielskript: Nach „Insulin“ bleibt „(A-Zellen)“ verdeckt.
    func testSampleKeepsGlucagonHidden() throws {
        let context = try XCTUnwrap(container).mainContext
        let deck = try XCTUnwrap(SampleDeck.makeDeck())
        context.insert(deck)
        let plain = deck.cards.filter { !$0.isQuestion && $0.place != nil }.sorted { ($0.place?.line.minY ?? 1) < ($1.place?.line.minY ?? 1) }
        XCTAssertGreaterThan(plain.count, 2)
        let insulin = plain[0]
        let glucagon = plain[1]
        glucagon.due = Date.now.addingTimeInterval(9 * 86_400)
        let hidden = try XCTUnwrap(glucagon.place?.answer.first)
        let marks = deck.asking(insulin, look: .peeled(1), coming: [])
        let over = marks.filter { mark in mark.rects.contains { $0.intersects(hidden) && abs($0.midY - hidden.midY) < 0.005 } }
        XCTAssertFalse(over.isEmpty)
        XCTAssertTrue(over.allSatisfy { $0.look == .blank })
    }

    /// Kein Wort bricht im Wort, und eine längere Antwort macht die Karte höher.
    func testTitleAndCardFit() {
        XCTAssertEqual(QuestionFit.size("Welches Hormon?", screen: 420, scale: 1), 33)
        XCTAssertEqual(QuestionFit.size("Welches Hormon?", screen: 375, scale: 1), 31)
        let word = "Glukosurieuntersuchung"
        let size = QuestionFit.size(word, screen: 375, scale: 1.45)
        let font = UIFont.systemFont(ofSize: size * 1.45, weight: .semibold)
        XCTAssertLessThanOrEqual((word as NSString).size(withAttributes: [.font: font]).width, 335)
        let short = StudyCard(front: "Welches Hormon senkt den Blutzucker?", back: "Insulin.")
        let long = StudyCard(front: short.front, back: String(repeating: "Eine lange Antwort. ", count: 20))
        let low: CGFloat = QuestionFit.openHeight(short, screen: 375, scale: 1)
        XCTAssertGreaterThan(QuestionFit.openHeight(long, screen: 375, scale: 1), low)
        // iPhone SE beim Lernen: Foto, Antwort und die drei Knöpfe passen zusammen ins Bild.
        XCTAssertLessThanOrEqual(low, 647 - StageFit.least)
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
