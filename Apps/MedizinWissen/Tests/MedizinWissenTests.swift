import XCTest
import SwiftData
import SwiftUI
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
            for key in ["decks.count", "practice.start", "result.save.n", "result.check", "reminder.body", "start.today", "start.exam.in"] {
                let one = bundle.localizedString(forKey: key + ".one", value: nil, table: nil)
                XCTAssertTrue(one.contains("%d"), "\(language) \(key)")
            }
        }
        XCTAssertTrue(TN("decks.count", 1).contains("1"))
        XCTAssertTrue(TN("decks.count", 12).contains("12"))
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
            ("accent/paper", Palette.accentText, Palette.paper), ("onInk/ink", Palette.onInk, Palette.ink),
            ("ink/blueSoft", Palette.ink, Palette.blueSoft), ("onInk/accent", Palette.onInk, Palette.accentText)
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
