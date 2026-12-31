import CoreImage
import XCTest
import SwiftData
import SwiftUI
import PhotoCore
@testable import MedizinWissen

final class MedizinWissenTests: XCTestCase {
    /// Eigener Speicher im Arbeitsspeicher, damit SwiftData-Objekte in den Tests sicher angelegt werden können.
    private var container: ModelContainer?

    override func setUpWithError() throws {
        container = try ModelContainer(for: Deck.self, StudyCard.self, Review.self, ExamRecord.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func demo() throws -> StudyAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoStudy", withExtension: "json"))
        return try JSONDecoder().decode(StudyAnalysis.self, from: Data(contentsOf: url))
    }

    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return c
    }

    private func day(_ s: String) -> Date {
        let f = DateFormatter()
        f.calendar = calendar
        f.timeZone = calendar.timeZone
        f.dateFormat = "yyyy-MM-dd HH:mm"
        return f.date(from: s)!
    }

    func testDemoDecodesAndMakesDeck() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertNil(analysis.refusalKey)
        let deck = analysis.makeDeck(photos: [])
        XCTAssertEqual(deck.cards.count, 8)
        XCTAssertEqual(deck.cards.filter(\.isQuestion).count, 2)
        XCTAssertEqual(deck.title, "Skript Innere: Diabetes")
        XCTAssertEqual(deck.termNames.count, analysis.keyTerms.count)
        XCTAssertEqual(deck.termShorts.count, deck.termNames.count)
    }

    func testRefusalIsNotUsable() throws {
        var analysis = try demo()
        analysis.refusal = "patient_data"
        XCTAssertFalse(analysis.isUsable)
        XCTAssertEqual(analysis.refusalKey, "refusal.patient_data")
    }

    func testBoxes() {
        XCTAssertEqual(Repetition.nextBox(from: 0, answer: .sure), 1)
        XCTAssertEqual(Repetition.nextBox(from: 4, answer: .again), 0)
        XCTAssertEqual(Repetition.nextBox(from: 0, answer: .unsure), 1)
        XCTAssertEqual(Repetition.nextBox(from: 3, answer: .unsure), 3)
        XCTAssertEqual(Repetition.nextBox(from: Repetition.lastBox, answer: .sure), Repetition.lastBox)
    }

    func testDueWithoutAndWithExam() {
        let now = day("2026-12-14 18:00")
        XCTAssertEqual(Repetition.nextDue(box: 3, now: now, calendar: calendar), day("2026-12-21 00:00"))
        // Prüfung in 6 Tagen: Abstand höchstens 3 Tage.
        XCTAssertEqual(Repetition.nextDue(box: 4, now: now, exam: day("2026-12-20 09:00"), calendar: calendar), day("2026-12-17 00:00"))
        // Kästchen 0: in 10 Minuten nochmal.
        XCTAssertEqual(Repetition.nextDue(box: 0, now: now, calendar: calendar), day("2026-12-14 18:10"))
    }

    func testApplyAndQuestionAnswer() throws {
        let deck = try demo().makeDeck(photos: [], now: day("2026-12-14 08:00"))
        let question = try XCTUnwrap(deck.cards.first(where: \.isQuestion))
        XCTAssertEqual(Repetition.answer(forChoice: 0, of: question), .sure)
        XCTAssertEqual(Repetition.answer(forChoice: 2, of: question), .again)
        XCTAssertEqual(Repetition.answer(first: 0, second: nil, of: question), .sure)
        XCTAssertEqual(Repetition.answer(first: 2, second: 0, of: question), .unsure)
        XCTAssertEqual(Repetition.answer(first: 2, second: 3, of: question), .again)
        Repetition.apply(.sure, to: question, now: day("2026-12-14 09:00"), calendar: calendar)
        XCTAssertEqual(question.box, 1)
        XCTAssertEqual(question.timesRight, 1)
        XCTAssertEqual(question.due, day("2026-12-15 00:00"))
    }

    func testPlanNumbers() throws {
        let deck = try demo().makeDeck(photos: [], now: day("2026-12-14 08:00"))
        let due = Repetition.dueCards(deck.cards, now: day("2026-12-14 09:00"))
        XCTAssertEqual(due.count, 8)
        XCTAssertEqual(Repetition.minutes(for: due), 4) // 6 × 20 s + 2 × 60 s = 240 s
        XCTAssertEqual(Repetition.securePercent(deck.cards), 0)
        XCTAssertEqual(Repetition.daysLeft(until: day("2026-12-20 09:00"), now: day("2026-12-14 23:00"), calendar: calendar), 6)
    }

    func testAnkiExport() throws {
        let deck = try demo().makeDeck(photos: [])
        let lines = AnkiExport.text(for: deck).split(separator: "\n")
        XCTAssertEqual(lines.first, "#separator:tab")
        XCTAssertEqual(lines.count, 2 + deck.cards.count)
        XCTAssertTrue(lines.dropFirst(2).allSatisfy { $0.split(separator: "\t", omittingEmptySubsequences: false).count == 2 })
    }

    /// Fehlerspur und „Gezielt üben“ (Astra-Runde 1).
    func testErrorTrailAndFocus() throws {
        let deck = try demo().makeDeck(photos: [], now: day("2026-12-14 08:00"))
        XCTAssertNil(Repetition.focusSubject(deck.cards))
        let answers: [Repetition.Answer] = [.sure, .again, .unsure, .again, .sure, .sure, .again]
        var reviews: [Review] = []
        for (i, answer) in answers.enumerated() {
            let time = day("2026-12-14 09:0\(i)")
            Repetition.apply(answer, to: deck.cards[i], now: time, calendar: calendar)
            reviews.append(Review(date: time, subject: deck.subject, answer: answer))
        }
        reviews.append(Review(date: day("2026-12-14 10:00"), subject: "anatomy", answer: .sure))
        let trail = Repetition.errorTrail(reviews, subject: deck.subject)
        XCTAssertEqual(trail, [.again, .unsure, .again, .sure, .sure, .again]) // älteste links, höchstens 6
        let focus = try XCTUnwrap(Repetition.focusSubject(deck.cards))
        XCTAssertEqual(focus.subject, deck.subject)
        XCTAssertEqual(focus.cards.count, 3)
    }

    // MARK: Wiederholung

    func testEarlyPracticeDoesNotInflateProgress() {
        let card = StudyCard(front: "F", back: "A")
        card.box = 2
        card.due = day("2026-12-18 00:00")
        Repetition.apply(.sure, to: card, now: day("2026-12-14 09:00"), calendar: calendar)
        XCTAssertEqual(card.box, 2)
        XCTAssertEqual(card.due, day("2026-12-18 00:00"))
        XCTAssertEqual(card.lastAnswer, 2)
        Repetition.apply(.again, to: card, now: day("2026-12-14 09:01"), calendar: calendar)
        XCTAssertEqual(card.box, 0)
        XCTAssertEqual(card.due, day("2026-12-14 09:11"))
    }

    func testReplanFollowsExamDate() {
        let card = StudyCard(front: "F", back: "A")
        card.box = 3
        card.lastSeen = day("2026-12-14 09:00")
        card.due = day("2026-12-21 00:00")
        Repetition.replan([card], exam: day("2026-12-18 09:00"), calendar: calendar)
        XCTAssertEqual(card.due, day("2026-12-16 00:00"))
        Repetition.replan([card], exam: nil, calendar: calendar)
        XCTAssertEqual(card.due, day("2026-12-21 00:00"))
    }

    func testAnswersPerDay() {
        let dates = ["2026-12-14 08:00", "2026-12-14 09:00", "2026-12-13 23:59", "2026-12-08 00:00", "2026-12-07 23:59"]
        let reviews = dates.map { Review(date: day($0), subject: "anatomy", answer: .sure) }
        XCTAssertEqual(Repetition.answersPerDay(reviews, now: day("2026-12-14 12:00"), calendar: calendar), [1, 0, 0, 0, 0, 1, 2])
    }

    func testForecastNextUpAndSession() throws {
        let cards = ["2026-12-10 00:00", "2026-12-14 09:00", "2026-12-15 00:00", "2026-12-15 08:00", "2026-12-30 00:00"].map { due -> StudyCard in
            let card = StudyCard(front: due, back: "A")
            card.due = day(due)
            return card
        }
        let now = day("2026-12-14 12:00")
        XCTAssertEqual(Repetition.forecast(cards, now: now, calendar: calendar), [2, 2, 0, 0, 0, 0, 0])
        let next = try XCTUnwrap(Repetition.nextUp(cards, now: now, calendar: calendar))
        XCTAssertEqual(next.date, day("2026-12-15 00:00"))
        XCTAssertEqual(next.count, 2)
        XCTAssertEqual(Repetition.session(cards, minutes: 1).count, 3) // 3 × 20 s
        XCTAssertEqual(Repetition.session(cards, minutes: 0).count, 1)
    }

    // MARK: Stapel

    func testAppendKeepsPhotoNumbersAndTerms() throws {
        let analysis = try demo()
        let deck = analysis.makeDeck(photos: [Data([1]), Data([2])])
        let terms = deck.termNames.count
        analysis.append(to: deck, photos: [Data([3])])
        XCTAssertEqual(deck.photos.count, 3)
        XCTAssertEqual(deck.cards.count, 16)
        XCTAssertEqual(deck.termNames.count, terms)
        XCTAssertEqual(deck.cards.map(\.sourcePhoto).max(), (analysis.cards.map(\.sourcePhoto).max() ?? 1) + 2)
    }

    func testShufflingKeepsTheRightAnswer() throws {
        let analysis = try demo()
        for _ in 0..<20 {
            let mixed = analysis.shufflingOptions()
            for (old, new) in zip(analysis.questions, mixed.questions) {
                XCTAssertEqual(new.options[new.correctIndex], old.options[old.correctIndex])
                XCTAssertEqual(Set(new.options), Set(old.options))
                let i = try XCTUnwrap(new.options.firstIndex(of: old.options[1]))
                XCTAssertEqual(new.wrongExplanations[i], old.wrongExplanations[1])
            }
        }
    }

    func testSamplesQuoteTheirPage() throws {
        struct Page: Decodable { let page: [String] }
        for language in ["de", "en"] {
            let analysis = try XCTUnwrap(SampleDeck.analysis(language: language), language)
            XCTAssertTrue(analysis.isUsable)
            let data = try XCTUnwrap(SampleDeck.data(language: language))
            let page = try JSONDecoder().decode(Page.self, from: data).page.joined(separator: " ")
            let quotes = analysis.cards.filter(\.fromMaterial).map(\.sourceQuote) + analysis.questions.filter(\.fromMaterial).compactMap(\.sourceQuote)
            for quote in quotes { XCTAssertTrue(page.contains(quote), "\(language): \(quote)") }
        }
        XCTAssertNotNil(SampleDeck.pageJPEG())
    }

    // MARK: Stellen auf der Seite

    /// Jede Karte der Beispielskripte findet ihre Wörter auf der gesetzten Seite, und zwar nie gleich die ganze Zeile.
    func testSampleCardsHaveTheirPlace() throws {
        for name in SampleDeck.names {
            for language in ["de", "en"] {
                let analysis = try XCTUnwrap(SampleDeck.analysis(name, language: language), "\(name) \(language)")
                let places = analysis.cards.map { ($0.front, $0.place) } + analysis.questions.map { ($0.question, $0.place) }
                for (title, place) in places {
                    let found = try XCTUnwrap(place, "\(name) \(language): \(title)")
                    XCTAssertEqual(found.answer.count, 1, title)
                    XCTAssertLessThan(found.answer[0].width, found.line.width, "\(name) \(language): \(title)")
                    XCTAssertTrue(found.line.maxX <= 1 && found.line.maxY <= 1, title)
                }
                let page = try XCTUnwrap(SampleDeck.page(name, language: language))
                XCTAssertNotNil(SampleDeck.pageJPEG(name, language: language).flatMap { UIImage(data: $0) }, "\(name) \(language)")
                XCTAssertEqual(page.corners.count, 4)
                // Zu jeder Zeile und jedem Wort gehört eine gemessene Lage auf dem Blatt.
                XCTAssertEqual(page.lines.map(\.words.count), page.page.map { ($0.hasPrefix("# ") ? String($0.dropFirst(2)) : $0).split(separator: " ").count })
                let paper = CGRect(x: page.corners[3][0], y: page.corners[0][1], width: page.corners[2][0] - page.corners[3][0], height: page.corners[2][1] - page.corners[0][1])
                for word in page.lines.flatMap(\.words) { XCTAssertTrue(paper.contains(word.box), "\(name) \(language): \(word.text)") }
            }
        }
    }

    private func words(_ text: String, y: CGFloat = 0.2) -> SourceFinder.Line {
        let parts = text.split(separator: " ").map(String.init)
        let step = 0.8 / CGFloat(parts.count)
        let words = parts.enumerated().map { SourceFinder.Word(text: $1, box: CGRect(x: 0.1 + CGFloat($0) * step, y: y, width: step * 0.9, height: 0.03)) }
        return SourceFinder.Line(text: text, box: CGRect(x: 0.1, y: y, width: 0.8, height: 0.03), words: words)
    }

    func testPlaceCoversOnlyTheAnswer() throws {
        let line = words("Nüchtern ab 126 mg/dl (7,0 mmol/l)")
        let place = try XCTUnwrap(SourceFinder.place(quote: line.text, asked: "Ab welcher Nüchtern-Plasmaglukose spricht man von Diabetes?",
                                                     answers: ["Ab 126 mg/dl (7,0 mmol/l). Ohne Beschwerden braucht es zwei Ergebnisse."], in: [line]))
        XCTAssertEqual(place.answer.count, 1)
        XCTAssertEqual(place.answer[0].minX, line.words[2].box.minX, accuracy: 0.001)
        XCTAssertEqual(place.answer[0].maxX, line.words[5].box.maxX, accuracy: 0.001)
        XCTAssertEqual(place.line, line.box)
    }

    /// Die Fallfrage nennt nur „126 mg/dl“; der Wert in der Klammer verriete die Antwort und liegt mit unter dem Streifen.
    func testPlaceCoversTheSecondUnit() throws {
        let line = words("Nüchtern ab 126 mg/dl (7,0 mmol/l)")
        let place = try XCTUnwrap(SourceFinder.place(quote: line.text, asked: "Welche Aussage trifft zu?", answers: ["Zwei Werte ab 126 mg/dl erfüllen es."], in: [line]))
        XCTAssertEqual(place.answer[0].maxX, line.words[5].box.maxX, accuracy: 0.001)
        // Eine Klammer ohne Zahl bleibt lesbar.
        let plain = words("Stadium 3 (mittelgradig) ist häufig")
        let stage = try XCTUnwrap(SourceFinder.place(quote: plain.text, asked: "Welches?", answers: ["Stadium 3"], in: [plain]))
        XCTAssertEqual(stage.answer[0].maxX, plain.words[1].box.maxX, accuracy: 0.001)
    }

    /// „HbA1c ab 6,5 %: Mittel“: Der Doppelpunkt bleibt stehen, das Prozentzeichen ist verdeckt.
    func testStripLeavesTheColon() throws {
        let line = words("HbA1c ab 6,5 %: Mittel aus 8 bis 12 Wochen")
        let place = try XCTUnwrap(SourceFinder.place(quote: line.text, asked: "Ab welchem HbA1c-Wert?", answers: ["Ab 6,5 % (48 mmol/mol)."], in: [line]))
        let sign = line.words[3].box
        XCTAssertLessThan(place.answer[0].maxX, sign.maxX - sign.width * 0.2)
        XCTAssertGreaterThan(place.answer[0].maxX, sign.minX + sign.width * 0.6)
    }

    /// Auch auf dem kleinsten Vorschaubild endet der Streifen vor dem Doppelpunkt.
    func testStripLeavesTheColonOnSmallPages() throws {
        for language in ["de", "en"] {
            let page = try XCTUnwrap(SampleDeck.page(language: language))
            let line = try XCTUnwrap(page.lines.first { $0.text.contains("%:") })
            let sign = try XCTUnwrap(line.words.first { $0.text == "%:" }).box
            let places = try XCTUnwrap(SampleDeck.analysis(language: language)).cards.compactMap(\.place)
            let place = try XCTUnwrap(places.first { $0.line == line.box })
            for width in [140, 168, 393, 499] as [CGFloat] {
                let size = CGSize(width: width, height: width * SampleDeck.photoSize.height / SampleDeck.photoSize.width)
                let strip = ScriptPage.box(for: place.answer[0], page: size)
                XCTAssertLessThan(strip.maxX, (sign.maxX - sign.width * 0.2) * width, "\(language) \(width)")
                XCTAssertLessThan(strip.minX, place.answer[0].minX * width)
            }
        }
    }

    /// Kein Streifen kommt dem Bildschirmrand nah, auch nicht im längeren englischen Skript.
    func testStripsKeepTheirMargin() throws {
        for name in SampleDeck.names {
            for language in ["de", "en"] {
                let places = try XCTUnwrap(SampleDeck.analysis(name, language: language)).cards.compactMap(\.place)
                let reach = places.flatMap(\.answer).map(\.maxX).max() ?? 0
                for place in places {
                    let crop = PageWindow.crop(place, page: SampleDeck.photoSize, view: 393, target: 353, zoom: 1.27, reach: reach)
                    XCTAssertLessThanOrEqual(crop.page.minX + reach * crop.page.width, 393 - 16, "\(name) \(language)")
                    XCTAssertGreaterThanOrEqual(crop.page.maxX, 392.9)
                }
            }
        }
    }

    /// Unter der Skriptseite wird keine kurze Zeile angeschnitten; hohe Teile bleiben, wo sie sind.
    func testFoldStackNeverCutsShortRows() {
        XCTAssertEqual(FoldStack.tops([300, 100, 50, 50, 50], fold: 480), [0, 300, 400, 480, 530])
        XCTAssertEqual(FoldStack.tops([300, 100, 80], fold: 480), [0, 300, 400])
        XCTAssertEqual(FoldStack.tops([300, 300, 50], fold: 480), [0, 300, 600])
    }

    /// Unter dem Skriptfoto steht kein angeschnittener Kartenrand; ist Platz für ganze Zeilen, bleibt die Liste, wo sie ist.
    @MainActor
    func testDeckListStartsBelowTheButtonWhenCut() {
        XCTAssertEqual(DeckDetailView.gap(photo: 517, room: 640), 41)
        XCTAssertEqual(DeckDetailView.gap(photo: 517, room: 800), 0)
        XCTAssertEqual(DeckDetailView.gap(photo: 900, room: 640), 0)
        XCTAssertEqual(DeckDetailView.gap(photo: 0, room: 60), 0)
    }

    /// Alle Antworten einer Runde stehen gleich groß da, auch neben einer langen.
    func testFoundPiecesShareTheirSize() throws {
        for language in ["de", "en"] {
            let places = try XCTUnwrap(SampleDeck.analysis(language: language)).cards.compactMap(\.place)
            let page = SampleDeck.photoSize
            let line = FoundPiece.shared(27, widest: FoundPiece.widest(places), page: page, room: 250)
            XCTAssertGreaterThanOrEqual(line, 18)
            for place in places {
                let width = FoundPiece.crop(place, page: page, line: line, room: 250).width
                let word = try XCTUnwrap(place.answer.first).height * width * page.height / page.width
                XCTAssertEqual(word, line, accuracy: 0.01)
            }
        }
        XCTAssertEqual(FoundPiece.shared(27, widest: 0, page: SampleDeck.photoSize, room: 250), 27)
    }

    /// Kein gemeinsames Wort: die ganze Zeile. Zeile nicht gefunden: keine Stelle, nie eine geratene.
    func testPlaceNeverGuesses() {
        let line = words("Glukagon hebt den Blutzucker")
        let whole = SourceFinder.place(quote: line.text, asked: "Wirkung?", answers: ["Er steigt."], in: [line])
        XCTAssertEqual(whole?.answer, [line.box])
        XCTAssertNil(SourceFinder.place(quote: "Niereninsuffizienz im Stadium 3", asked: "", answers: ["Stadium 3"], in: [line]))
        XCTAssertNil(SourceFinder.place(quote: "", asked: "", answers: ["Blutzucker"], in: [line]))
    }

    func testPlaceNumbersAndGroups() throws {
        let a = Place(line: CGRect(x: 0.1, y: 0.1, width: 0.5, height: 0.03), answer: [CGRect(x: 0.2, y: 0.1, width: 0.3, height: 0.03)])
        XCTAssertEqual(Place(numbers: a.numbers), a)
        XCTAssertNil(Place(numbers: []))
        XCTAssertNil(Place(numbers: [1, 2, 3]))
        var b = a
        b.answer = [CGRect(x: 0.35, y: 0.1, width: 0.2, height: 0.03)]
        var c = a
        c.answer = [CGRect(x: 0.2, y: 0.5, width: 0.3, height: 0.03)]
        let groups = Place.groups([a, nil, c, b])
        XCTAssertEqual(groups.map { $0.members }, [[0, 3], [2]])
        XCTAssertEqual(groups[0].place.answer.count, 1)
    }

    /// Acht Karten, sechs Stellen: Die beiden Fallfragen liegen unter denselben Streifen wie zwei Karten.
    func testSpotsAreCountedOnce() throws {
        let analysis = try XCTUnwrap(SampleDeck.analysis(language: "de"))
        let now = day("2026-12-14 08:00")
        let deck = analysis.makeDeck(photos: [Data([1])], now: now)
        XCTAssertEqual(deck.cards.count, 8)
        XCTAssertEqual(Spot.count(deck.cards), 6)
        XCTAssertEqual(deck.marks(page: 1, now: day("2026-12-14 09:00")).filter { $0.look == .covered(lifted: false) }.count, 6)
        for card in deck.cards { card.due = day("2026-12-16 00:00") }
        XCTAssertTrue(deck.marks(page: 1, now: day("2026-12-14 09:00")).allSatisfy { $0.look == .known })
        XCTAssertEqual(Spot.forecast(deck.cards, now: now, calendar: calendar), [0, 0, 6, 0, 0, 0, 0])
        // Eigene Karten ohne Foto zählen einzeln.
        let own = StudyCard(front: "F", back: "A")
        own.isOwn = true
        deck.add(own)
        XCTAssertEqual(Spot.count(deck.cards), 7)
        XCTAssertEqual(deck.pageNumbers, [1])
    }

    /// Der Termin auf dem Knopf ist derselbe, den die Antwort wirklich setzt.
    func testRatingButtonsTellTheRealDate() {
        let now = day("2026-12-14 18:00")
        for (box, due) in [(0, "2026-12-14 08:00"), (2, "2026-12-14 00:00"), (3, "2026-12-20 00:00")] {
            for answer in Repetition.Answer.allCases {
                let card = StudyCard(front: "F", back: "A")
                card.box = box
                card.due = day(due)
                let promised = Repetition.dueAfter(answer, card: card, now: now, exam: day("2026-12-24 09:00"), calendar: calendar)
                Repetition.apply(answer, to: card, now: now, exam: day("2026-12-24 09:00"), calendar: calendar)
                XCTAssertEqual(card.due, promised, "\(box) \(answer)")
            }
        }
    }

    func testFirstSentence() {
        XCTAssertEqual(SourceFinder.firstSentence("Ab 126 mg/dl (7,0 mmol/l). Ohne Beschwerden zwei."), "Ab 126 mg/dl (7,0 mmol/l)")
        XCTAssertEqual(SourceFinder.firstSentence("Z. B. Pankreatitis"), "Z. B. Pankreatitis")
        XCTAssertEqual(SourceFinder.firstSentence("Durchfall."), "Durchfall.")
    }

    /// Die gesuchte Zeile bleibt im Bild und füllt die Breite, ohne die Seite grob zu vergrößern.
    func testPageWindowKeepsTheLineVisible() {
        let page = CGSize(width: 1000, height: 1414)
        for line in [CGRect(x: 0.09, y: 0.4, width: 0.5, height: 0.03), CGRect(x: 0.09, y: 0.9, width: 0.83, height: 0.03), CGRect(x: 0.6, y: 0.1, width: 0.2, height: 0.03)] {
            let place = PageWindow.place(line, page: page, view: 393, lineY: 180)
            XCTAssertLessThanOrEqual(place.width, 393 * 1.5 + 0.1)
            XCTAssertLessThanOrEqual(place.minX, 0)
            XCTAssertGreaterThanOrEqual(place.maxX, 392.9)
            XCTAssertGreaterThanOrEqual(place.minX + line.minX * place.width, 0)
            XCTAssertLessThanOrEqual(place.minX + line.maxX * place.width, 393)
            XCTAssertEqual(place.minY + line.midY * place.height, 180, accuracy: 0.01)
        }
    }

    /// Der Ausschnitt endet immer zwischen zwei Zeilen, zeigt die gesuchte Zeile ganz und bleibt auf der Seite.
    func testPageWindowShowsWholeLines() throws {
        for name in SampleDeck.names {
            let page = try XCTUnwrap(SampleDeck.page(name, language: "de"))
            let lines = page.lines
            for place in try XCTUnwrap(SampleDeck.analysis(name, language: "de")).cards.compactMap(\.place) {
                for (view, target, zoom) in [(393, 280, 1.2), (393, 330, 1.27), (393, 360, 1.27), (353, 84, 1.2), (393, 140, 1.27), (393, 215, 1.27), (393, 180, 1.3)] as [(CGFloat, CGFloat, CGFloat)] {
                    let crop = PageWindow.crop(place, page: SampleDeck.photoSize, view: view, target: target, zoom: zoom)
                    let top = -crop.page.minY / crop.page.height, bottom = top + crop.height / crop.page.height
                    XCTAssertGreaterThanOrEqual(top, -0.001)
                    XCTAssertLessThanOrEqual(bottom, 1.001)
                    XCTAssertLessThan(top, place.line.minY)
                    XCTAssertGreaterThan(bottom, place.line.maxY)
                    for line in lines {
                        for edge in [top, bottom] { XCTAssertFalse(edge > line.box.minY && edge < line.box.maxY, "\(name): \(line.text)") }
                    }
                }
            }
        }
    }

    /// In der äußersten Zeile liegt kein Streifen: Jeder sichtbare hat Abstand zur Kante, und sie trifft weiter keine Zeile.
    func testPageWindowKeepsStripsOffTheEdge() throws {
        for name in SampleDeck.names {
            for language in ["de", "en"] {
                let lines = try XCTUnwrap(SampleDeck.page(name, language: language)).lines
                let places = try XCTUnwrap(SampleDeck.analysis(name, language: language)).cards.compactMap(\.place)
                let strips = places.flatMap(\.answer)
                let reach = strips.map(\.maxX).max() ?? 0
                for place in places {
                    for target in [140, 215, 300, 353] as [CGFloat] {
                        let crop = PageWindow.crop(place, page: SampleDeck.photoSize, view: 393, target: target, zoom: 1.27, reach: reach, strips: strips)
                        let top = -crop.page.minY / crop.page.height
                        let bottom = top + crop.height / crop.page.height
                        XCTAssertLessThan(top, place.line.minY)
                        XCTAssertGreaterThan(bottom, place.line.maxY)
                        XCTAssertTrue(PageWindow.isClear(top, isTop: true, strips: strips), "\(name) \(language) \(target) oben")
                        XCTAssertTrue(PageWindow.isClear(bottom, isTop: false, strips: strips), "\(name) \(language) \(target) unten")
                        for line in lines {
                            for edge in [top, bottom] { XCTAssertFalse(edge > line.box.minY && edge < line.box.maxY, "\(name): \(line.text)") }
                        }
                    }
                }
            }
        }
    }

    /// Unter den kleinen Seiten stehen alle Namen gleich groß und kurz genug.
    func testTileTitles() {
        XCTAssertEqual(TileTitle.short("Internal medicine notes: diabetes"), "Diabetes")
        XCTAssertEqual(TileTitle.short("Niere"), "Niere")
        XCTAssertEqual(TileTitle.short("Pankreas: Lage"), "Pankreas: Lage")
        XCTAssertLessThan(TileTitle.size(["Elektrophysiologie"], width: 79), TileTitle.size(["Niere"], width: 79))
    }

    /// Lernkarte: Der große Ausschnitt zeigt keinen Tisch und schneidet auch rechts keine Zeile ab.
    func testLearnWindowIsLargeAndClean() throws {
        for name in SampleDeck.names {
            for language in ["de", "en"] {
                let page = try XCTUnwrap(SampleDeck.page(name, language: language))
                for place in try XCTUnwrap(SampleDeck.analysis(name, language: language)).cards.compactMap(\.place) {
                    let crop = PageWindow.crop(place, page: SampleDeck.photoSize, view: 393, target: 353, zoom: 1.27)
                    let top = -crop.page.minY / crop.page.height, bottom = top + crop.height / crop.page.height
                    XCTAssertGreaterThan(crop.height, 230, name)
                    XCTAssertGreaterThan(top, max(page.corners[0][1], page.corners[1][1]), name)
                    XCTAssertLessThan(bottom, min(page.corners[2][1], page.corners[3][1]), name)
                    for line in page.lines where line.box.maxY > top && line.box.minY < bottom {
                        XCTAssertLessThanOrEqual(crop.page.minX + line.box.maxX * crop.page.width, 393, "\(name) \(language): \(line.text)")
                    }
                }
            }
        }
    }

    /// Die Zeichnung der Bezahlseite ist dabei und passt in ihren Rahmen.
    func testDrawingIsBundled() throws {
        let image = try XCTUnwrap(SampleDeck.drawing.load().flatMap { UIImage(data: $0) })
        XCTAssertEqual(image.size.height / image.size.width, SampleDeck.drawingRatio, accuracy: 0.01)
    }

    /// Prüfungsergebnis als Reihe: bis zehn Fragen je Frage ein Feld, darüber Zehntel.
    func testResultStrips() {
        XCTAssertEqual(ResultStrips.shares(correct: 4, total: 5), [1, 1, 1, 1, 0])
        XCTAssertEqual(ResultStrips.shares(correct: 15, total: 20), [1, 1, 1, 1, 1, 1, 1, 0.5, 0, 0])
        XCTAssertEqual(ResultStrips.shares(correct: 0, total: 0), [])
    }

    /// „Lernen“ zeigt alle Stellen von heute und endet auch dann zwischen zwei Zeilen, ohne Tisch am Rand.
    func testTodaySectionShowsAllDuePlaces() throws {
        XCTAssertNil(Place.section([]))
        for name in SampleDeck.names {
            for language in ["de", "en"] {
                let page = try XCTUnwrap(SampleDeck.page(name, language: language))
                let places = try XCTUnwrap(SampleDeck.analysis(name, language: language)).cards.compactMap(\.place)
                let section = try XCTUnwrap(Place.section(places))
                let crop = PageWindow.crop(section, page: SampleDeck.photoSize, view: 393, target: 180, zoom: 1.2)
                let top = -crop.page.minY / crop.page.height, bottom = top + crop.height / crop.page.height
                for place in places { XCTAssertTrue(top < place.line.minY && bottom > place.line.maxY, name) }
                for line in page.lines {
                    for edge in [top, bottom] { XCTAssertFalse(edge > line.box.minY && edge < line.box.maxY, "\(name) \(language): \(line.text)") }
                }
                XCTAssertGreaterThan(-crop.page.minX / crop.page.width, page.corners[3][0])
                XCTAssertLessThan((393 - crop.page.minX) / crop.page.width, page.corners[2][0])
            }
        }
    }

    /// Das ausgeschnittene Stück passt in die Zeile und zeigt die ganze Antwort.
    func testFoundPieceFits() throws {
        for place in try XCTUnwrap(SampleDeck.analysis(language: "de")).cards.compactMap(\.place) {
            let crop = FoundPiece.crop(place, page: SampleDeck.photoSize, line: 27, room: 250)
            XCTAssertLessThanOrEqual(crop.piece.width, 254)
            XCTAssertLessThanOrEqual(crop.piece.height, 32)
            XCTAssertLessThanOrEqual(crop.piece.minX, place.answer[0].minX * crop.width)
            XCTAssertGreaterThanOrEqual(crop.piece.maxX, place.answer[0].maxX * crop.width)
        }
    }

    /// Aufgehelltes Papier ist heller als im Foto; die Schrift bleibt dunkel, im Dunkelmodus bleibt die Seite dunkel.
    func testEvenedPaperIsBright() throws {
        let data = try XCTUnwrap(SampleDeck.pageJPEG())
        let photo = try XCTUnwrap(PagePhoto.prepare(data, dark: false).flatMap { CIImage(image: $0) })
        let evened = try XCTUnwrap(PagePhoto.prepare(data, dark: false, evened: true).flatMap { CIImage(image: $0) })
        XCTAssertEqual(evened.extent.size, photo.extent.size)
        // Leeres Papier rechts unten (Core Image zählt von unten).
        let corner = CGRect(x: photo.extent.width * 0.75, y: photo.extent.height * 0.08, width: 100, height: 100)
        XCTAssertGreaterThan(PagePhoto.brightness(evened.cropped(to: corner)), 0.8)
        XCTAssertGreaterThan(PagePhoto.brightness(evened.cropped(to: corner)), PagePhoto.brightness(photo.cropped(to: corner)))
        let line = try XCTUnwrap(SampleDeck.page()?.lines.first).words[1].box
        let word = CGRect(x: line.minX * photo.extent.width, y: (1 - line.maxY) * photo.extent.height, width: line.width * photo.extent.width, height: line.height * photo.extent.height)
        XCTAssertLessThan(PagePhoto.brightness(evened.cropped(to: word)), PagePhoto.brightness(evened.cropped(to: corner)) - 0.05)
        let dark = try XCTUnwrap(PagePhoto.prepare(data, dark: true, evened: true).flatMap { CIImage(image: $0) })
        XCTAssertLessThan(PagePhoto.brightness(dark.cropped(to: corner)), 0.35)
    }

    /// Streifen in Nachbarzeilen bleiben getrennt, auch wenn sich ihre Rechtecke im Foto leicht überschneiden.
    func testMergedPlacesStayOneLineHigh() {
        let first = CGRect(x: 0.2, y: 0.100, width: 0.4, height: 0.030)
        let second = CGRect(x: 0.2, y: 0.126, width: 0.4, height: 0.030)
        let merged = Place(line: first, answer: [first]).merged(with: Place(line: second, answer: [second]))
        XCTAssertEqual(merged.answer, [first, second])
    }

    /// Helle Seiten werden im Dunkelmodus dunkel, damit sie nicht blenden.
    func testDarkPageIsDark() throws {
        let data = try XCTUnwrap(SampleDeck.pageJPEG())
        let light = try XCTUnwrap(PagePhoto.prepare(data, dark: false).flatMap { CIImage(image: $0) })
        let dark = try XCTUnwrap(PagePhoto.prepare(data, dark: true).flatMap { CIImage(image: $0) })
        XCTAssertGreaterThan(PagePhoto.brightness(light), 0.7)
        XCTAssertLessThan(PagePhoto.brightness(dark), 0.35)
        // Auch der Tisch ringsum bleibt dunkel und wird nicht umgekehrt.
        let edge = dark.cropped(to: CGRect(x: 0, y: dark.extent.midY, width: dark.extent.width * 0.02, height: 100))
        XCTAssertLessThan(PagePhoto.brightness(edge), 0.4)
        XCTAssertNil(SampleDeck.corners(of: Data([1])))
    }

    func testSheetArea() {
        let half = [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 0), CGPoint(x: 1, y: 0.5), CGPoint(x: 0, y: 0.5)]
        XCTAssertEqual(PagePhoto.area(half), 0.5, accuracy: 0.001)
    }

    /// Ausschnitte der Beispielfotos enden zwischen zwei Zeilen.
    func testCutsBetweenLines() throws {
        let lines = try XCTUnwrap(SampleDeck.page("kidney", language: "de")).lines
        for share in [0.3, 0.45, 0.6] as [CGFloat] {
            for cut in [SampleDeck.cut(lines, upTo: share), SampleDeck.cut(lines, from: share)] {
                for line in lines { XCTAssertFalse(cut > line.box.minY && cut < line.box.maxY, "\(share): \(line.text)") }
            }
            XCTAssertLessThanOrEqual(SampleDeck.cut(lines, upTo: share), share)
        }
        XCTAssertEqual(SampleDeck.cut(lines, upTo: 1.2), 1)
        XCTAssertEqual(SampleDeck.cut(lines, from: 0), 0)
    }

    /// Eine Runde zeigt jede Seite einmal; in der Auswertung bleibt nur verdeckt, was nicht gewusst war.
    func testRoundPages() throws {
        let deck = try XCTUnwrap(SampleDeck.analysis(language: "de")).makeDeck(photos: [])
        let kidney = try XCTUnwrap(SampleDeck.analysis("kidney", language: "de")).makeDeck(photos: [])
        let pages = RoundPage.of(deck.cards + kidney.cards)
        XCTAssertEqual(pages.count, 2)
        XCTAssertEqual(pages[0].marks.count, 6)
        XCTAssertTrue(pages[0].marks.allSatisfy { $0.look == .covered(lifted: false) })
        let questions = deck.cards.filter(\.isQuestion)
        let missed = questions[0].id
        let result = RoundPage.of(questions) { spot in spot.contains { $0.id == missed } ? .covered(lifted: false) : .known }
        XCTAssertEqual(result[0].marks.filter { $0.look == .known }.count, 1)
        XCTAssertEqual(result[0].marks.count, 2)
        XCTAssertTrue(RoundPage.of([StudyCard(front: "F", back: "A")]).isEmpty)
    }

    @MainActor
    func testWipeRemovesEverything() throws {
        let context = try XCTUnwrap(container).mainContext
        context.insert(try demo().makeDeck(photos: []))
        context.insert(Review(date: .now, subject: "anatomy", answer: .sure))
        context.insert(ExamRecord(date: .now, subject: "", correct: 1, total: 5, seconds: 60))
        try context.save()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<StudyCard>()), 8)
        try StudyStore.wipe(context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Deck>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<StudyCard>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Review>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ExamRecord>()), 0)
    }

    @MainActor
    func testRecordKeepsHistoryAndOwnCardIsAddedOnce() throws {
        let context = try XCTUnwrap(container).mainContext
        let deck = Deck(title: "Eigene", subject: "surgery")
        context.insert(deck)
        try context.save()
        let card = StudyCard(front: "F", back: "A")
        deck.add(card)
        try context.save()
        XCTAssertEqual(deck.cards.count, 1)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<StudyCard>()), 1)
        StudyStore.record(.again, for: card, in: context)
        StudyStore.record(.sure, for: card, in: context)
        let reviews = try context.fetch(FetchDescriptor<Review>())
        XCTAssertEqual(reviews.count, 2)
        XCTAssertEqual(Set(reviews.map(\.subject)), ["surgery"])
        XCTAssertEqual(card.timesWrong, 1)
        XCTAssertEqual(card.timesRight, 1)
    }

    func testSearchIgnoresCaseAndAccents() {
        let card = StudyCard(front: "Wo sitzen die Betazellen?", back: "Im Pankréas")
        XCTAssertTrue(card.matches("betaZELLEN"))
        XCTAssertTrue(card.matches("pankreas"))
        XCTAssertFalse(card.matches("Niere"))
        XCTAssertFalse(card.matches(""))
    }

    func testAnkiCleansFields() {
        XCTAssertEqual(AnkiExport.clean("a\tb\nc"), "a b c")
        XCTAssertEqual(AnkiExport.clean("sagt \"ja\""), "\"sagt \"\"ja\"\"\"")
        XCTAssertEqual(AnkiExport.clean("#1"), "\"#1\"")
    }

    // MARK: Üben und Prüfung

    func testPracticeFilter() throws {
        let deck = try demo().makeDeck(photos: [], now: day("2026-12-14 08:00"))
        let other = Deck(title: "Zweiter", subject: "anatomy")
        let own = StudyCard(front: "F", back: "A")
        own.lastAnswer = 0
        own.due = day("2026-12-20 00:00")
        other.add(own)
        let cards = deck.cards + other.cards
        let now = day("2026-12-14 09:00")
        var filter = PracticeFilter()
        XCTAssertEqual(filter.pick(from: cards, now: now).count, 9)
        filter.kind = .questions
        XCTAssertEqual(filter.pick(from: cards, now: now).count, 2)
        filter = PracticeFilter(subject: "anatomy")
        XCTAssertEqual(filter.pick(from: cards, now: now).map(\.id), [own.id])
        filter = PracticeFilter(state: .wrong)
        XCTAssertEqual(filter.pick(from: cards, now: now).map(\.id), [own.id])
        filter = PracticeFilter(deckID: other.id, state: .due)
        XCTAssertTrue(filter.pick(from: cards, now: now).isEmpty)
        filter = PracticeFilter(state: .fresh)
        XCTAssertEqual(filter.pick(from: cards, now: now).count, 8)
    }

    func testExamMode() throws {
        XCTAssertEqual(ExamMode.availableSizes(4), [])
        XCTAssertEqual(ExamMode.availableSizes(12), [5, 10])
        XCTAssertEqual(ExamMode.seconds(for: 20), 1800)
        XCTAssertEqual(ExamMode.clock(125), "2:05")
        XCTAssertEqual(ExamMode.clock(-3), "0:00")
        let deck = try demo().makeDeck(photos: [])
        let questions = ExamMode.questions(deck.cards, subject: deck.subject)
        XCTAssertEqual(questions.count, 2)
        XCTAssertTrue(ExamMode.questions(deck.cards, subject: "surgery").isEmpty)
        // Eine richtig, eine offen.
        let answers = [0: questions[0].correctIndex]
        XCTAssertEqual(ExamMode.correct(questions, answers: answers), 1)
        let rows = ExamMode.bySubject(questions, answers: answers)
        XCTAssertEqual(rows.count, 1)
        XCTAssertEqual(rows.first?.correct, 1)
        XCTAssertEqual(rows.first?.total, 2)
    }

    func testCardFields() throws {
        XCTAssertFalse(CardFields().isComplete)
        let deck = try demo().makeDeck(photos: [])
        let question = try XCTUnwrap(deck.cards.first(where: \.isQuestion))
        var fields = CardFields(question)
        XCTAssertTrue(fields.isQuestion && fields.isComplete)
        let kept = question.wrongExplanations[2]
        fields.options[1] = "Neuer Text"
        fields.correct = 3
        fields.write(to: question)
        XCTAssertEqual(question.correctIndex, 3)
        XCTAssertEqual(question.wrongExplanations[1], "") // alte Begründung passt nicht mehr
        XCTAssertEqual(question.wrongExplanations[2], kept)
        fields.options[4] = "  "
        XCTAssertFalse(fields.isComplete)
    }

    // MARK: Erinnerung, Lernplan, Quelle

    func testReminderOnlyOnDaysWithCards() {
        let now = day("2026-12-14 19:00")
        let slots = LearnReminder.plan([day("2026-12-17 00:00"), day("2026-12-18 00:00")], minute: 18 * 60, now: now, calendar: calendar)
        XCTAssertEqual(slots.first, LearnReminder.Slot(date: day("2026-12-17 18:00"), count: 1))
        XCTAssertEqual(slots.dropFirst().first?.count, 2)
        XCTAssertTrue(LearnReminder.plan([], minute: 0, now: now, calendar: calendar).isEmpty)
    }

    func testPlanPhases() {
        let now = day("2026-12-14 19:00")
        func kinds(_ exam: String) -> [PlanPhase.Kind] {
            PlanPhase.phases(until: day(exam), now: now, calendar: calendar).map(\.kind)
        }
        XCTAssertEqual(kinds("2027-01-23 09:00"), [.collect, .repeating, .final])
        XCTAssertEqual(kinds("2026-12-24 09:00"), [.repeating, .final])
        XCTAssertEqual(kinds("2026-12-18 09:00"), [.final])
        XCTAssertEqual(kinds("2026-12-14 09:00"), [])
        let phases = PlanPhase.phases(until: day("2027-01-23 09:00"), now: now, calendar: calendar)
        XCTAssertEqual(phases.last?.end, day("2027-01-23 00:00"))
        for (a, b) in zip(phases, phases.dropFirst()) { XCTAssertEqual(a.end, b.start) }
        XCTAssertEqual(phases.last?.weeks, 1)
        XCTAssertTrue(phases.allSatisfy { $0.weeks >= 1 && $0.weeks <= 5 })
    }

    func testSourceFinderMarksTheQuotedLine() {
        func line(_ text: String, _ y: CGFloat) -> SourceFinder.Line {
            SourceFinder.Line(text: text, box: CGRect(x: 0.1, y: y, width: 0.8, height: 0.05))
        }
        let lines = [line("Diabetes mellitus Typ 1", 0.1), line("Autoimmune Zerstörung der", 0.2), line("Betazellen im Pankreas", 0.3)]
        XCTAssertEqual(SourceFinder.match("Diabetes mellitus Typ 1", in: lines), [lines[0].box])
        XCTAssertEqual(SourceFinder.match("autoimmune Zerstorung der Betazellen", in: lines), [lines[1].box, lines[2].box])
        XCTAssertEqual(SourceFinder.match("Niereninsuffizienz im Stadium 3", in: lines), [])
        XCTAssertEqual(SourceFinder.match("", in: lines), [])
    }

    // MARK: Texte, Farben, Bezahlseite

    func testSingularTextsInAllLanguages() throws {
        for language in AppSprache.supported {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in ["decks.count", "decks.due", "practice.start", "result.save.cards", "result.save.questions", "result.questions.n", "result.check",
                        "reminder.body", "start.today", "start.exam.in", "start.pulse.sum", "today.title", "today.minutes", "profile.left", "learn.done.left"] {
                let one = bundle.localizedString(forKey: key + ".one", value: nil, table: nil)
                XCTAssertTrue(one.contains("%d"), "\(language) \(key)")
            }
        }
        XCTAssertTrue(TN("decks.count", 1).contains("1"))
        XCTAssertTrue(TN("decks.count", 12).contains("12"))
    }

    func testUnitsStayTogether() {
        XCTAssertEqual("Blutzucker: 412 mg/dl (22,9 mmol/l).".glued, "Blutzucker: 412\u{00A0}mg\u{2060}/\u{2060}dl (22,9\u{00A0}mmol\u{2060}/\u{2060}l).")
        XCTAssertEqual("Ab 6,5 % (48 mmol/mol)".glued, "Ab 6,5\u{00A0}% (48\u{00A0}mmol\u{2060}/\u{2060}mol)")
        XCTAssertEqual("Tag und/oder Nacht, 3 Wochen, 5 Liter".glued, "Tag und/oder Nacht, 3 Wochen, 5 Liter")
    }

    func testPlanQuestionsContinueAtTheFirstOpenOne() {
        let questions = AppRecipe.questions
        XCTAssertTrue(questions.allSatisfy { !PlanQuestions.options($0).isEmpty })
        XCTAssertEqual(PlanQuestions.firstOpen(questions, OnboardingAnswers()), 0)
        XCTAssertEqual(PlanQuestions.firstOpen(questions, OnboardingAnswers(values: ["level": "nursing"])), 1)
        XCTAssertNil(PlanQuestions.firstOpen(questions, OnboardingAnswers(values: ["level": "nursing", "exam": "none", "minutes": "10"])))
    }

    @MainActor
    func testTextColorsAreReadable() {
        func luminance(_ color: Color, _ style: UIUserInterfaceStyle) -> Double {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: style)).getRed(&r, green: &g, blue: &b, alpha: &a)
            func linear(_ value: CGFloat) -> Double {
                let v = Double(value)
                return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
        }
        let pairs: [(String, Color, Color)] = [
            ("muted/paper", Palette.muted, Palette.paper), ("muted/card", Palette.muted, Palette.card),
            ("muted/line", Palette.muted, Palette.line), ("red/card", Palette.redText, Palette.card),
            ("red/paper", Palette.redText, Palette.paper), ("onInk/ink", Palette.onInk, Palette.ink),
            ("ink/marker", Palette.ink, Palette.marker), ("onInk/red", Palette.onInk, Palette.redText)
        ]
        for style in [UIUserInterfaceStyle.light, .dark] {
            for (name, text, ground) in pairs {
                let a = luminance(text, style), b = luminance(ground, style)
                let ratio = (max(a, b) + 0.05) / (min(a, b) + 0.05)
                XCTAssertGreaterThanOrEqual(ratio, 4.5, "\(name) \(style.rawValue)")
            }
        }
    }

    @MainActor
    func testPaywallTellsWhatIsFree() {
        let benefits = AppRecipe.paywall().benefits
        XCTAssertEqual(benefits[0].freeValue, "\(AppRecipe.config.freeScans)×")
        XCTAssertEqual(benefits[1].freeValue, "1×")
        // Der Lernplan ist gratis und darf nicht als Premium verkauft werden.
        XCTAssertEqual(benefits.last?.freeValue, "✓")
    }
}
