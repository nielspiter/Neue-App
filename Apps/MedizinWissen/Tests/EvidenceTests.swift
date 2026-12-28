import XCTest
import SwiftData
@testable import MedizinWissen

/// Beleg auf dem Foto, Stellen nach Änderungen, verdeckte Antworten der Runde, Anki-Datei.
final class EvidenceTests: XCTestCase {
    private var container: ModelContainer?

    override func setUpWithError() throws {
        container = try ModelContainer(for: Deck.self, StudyCard.self, Review.self, ExamRecord.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func line(_ text: String, y: CGFloat = 0.2) -> SourceFinder.Line {
        let parts = text.split(separator: " ").map(String.init)
        let step = 0.8 / CGFloat(parts.count)
        let words = parts.enumerated().map { SourceFinder.Word(text: $1, box: CGRect(x: 0.1 + CGFloat($0) * step, y: y, width: step * 0.9, height: 0.03)) }
        return SourceFinder.Line(text: text, box: CGRect(x: 0.1, y: y, width: 0.8, height: 0.03), words: words)
    }

    private func card(_ front: String, _ back: String, quote: String, photo: Int = 1, certainty: String = "sure") -> StudyAnalysis.CardDraft {
        StudyAnalysis.CardDraft(front: front, back: back, sourcePhoto: photo, sourceHint: "Mitte", sourceQuote: quote, fromMaterial: true, certainty: certainty)
    }

    private func analysis(_ cards: [StudyAnalysis.CardDraft], _ questions: [StudyAnalysis.QuestionDraft] = [], note: String = "") -> StudyAnalysis {
        StudyAnalysis(isStudyMaterial: true, refusal: "none", subject: "internal", topic: "Thema", sourceTitle: "Skript", cards: cards, questions: questions, keyTerms: [], note: note)
    }

    private func thyroid(_ explanation: String = "Das fT4 ist erniedrigt, weil die Schilddrüse zu wenig bildet.") -> StudyAnalysis.QuestionDraft {
        StudyAnalysis.QuestionDraft(
            vignette: "Eine 45-jährige Frau ist müde und friert.", question: "Wie verhält sich das fT4 bei Hypothyreose?",
            options: ["Erniedrigt", "Erhöht", "Normal", "Nicht messbar", "Schwankend"], correctIndex: 0, explanation: explanation,
            wrongExplanations: ["", "Erhöht wäre es bei Hyperthyreose.", "Normal nur latent.", "Messbar ist es immer.", "Es schwankt kaum."],
            sourcePhoto: 1, sourceHint: "Mitte", sourceQuote: "Hypothyreose: TSH erhöht, fT4 erniedrigt", fromMaterial: true, certainty: "sure")
    }

    // MARK: Beleg

    /// Die KI erfindet eine Dosis, die nirgends auf dem Foto steht.
    func testInventedQuoteIsFlagged() throws {
        let page = [line("Paracetamol senkt Fieber"), line("Ibuprofen hemmt die Cyclooxygenase", y: 0.3)]
        let found = analysis([card("Einzeldosis?", "1000 mg", quote: "Einzeldosis bei Erwachsenen 1000 mg")]).located(in: [page])
        XCTAssertNil(found.cards[0].place)
        XCTAssertTrue(found.cards[0].needsCheck)
        let deck = found.makeDeck(photos: [Data([1])])
        XCTAssertTrue(deck.cards[0].needsCheck)
        XCTAssertTrue(deck.cards[0].isQuoteMissing)
        let row = try XCTUnwrap(AnkiExport.text(for: deck).split(separator: "\n").last)
        XCTAssertTrue(row.contains(T("learn.check")), String(row))
        XCTAssertTrue(row.contains(T("source.missing")), String(row))
    }

    func testWrongNumberIsFlagged() {
        let page = [line("HbA1c ab 6,5 %: Mittel aus 8 bis 12 Wochen")]
        // Falsche Zahl in der Antwort.
        let answer = analysis([card("Ab welchem HbA1c?", "Ab 7,5 %", quote: "HbA1c ab 6,5 %: Mittel aus 8 bis 12 Wochen")]).located(in: [page]).cards[0]
        XCTAssertTrue(answer.needsCheck)
        XCTAssertNotNil(answer.place)
        // Falsche Zahl auch im Zitat: Gezeigt wird der Wortlaut des Fotos.
        let quote = analysis([card("Ab welchem HbA1c?", "Ab 7,5 %", quote: "HbA1c ab 7,5 %: Mittel aus 8 bis 12 Wochen")]).located(in: [page]).cards[0]
        XCTAssertTrue(quote.needsCheck)
        XCTAssertEqual(quote.sourceQuote, page[0].text)
    }

    /// Vier von fünf Wörtern stimmen, das entscheidende nicht.
    func testWrongWordInTheQuoteIsFlagged() {
        let page = [line("Kalium ist bei Addison erhöht")]
        let wrong = analysis([card("Wie ist das Kalium bei Addison?", "Erniedrigt", quote: "Kalium ist bei Addison erniedrigt")]).located(in: [page]).cards[0]
        XCTAssertTrue(wrong.needsCheck)
        XCTAssertEqual(wrong.sourceQuote, page[0].text)
        let right = analysis([card("Wie ist das Kalium bei Addison?", "Erhöht", quote: page[0].text)]).located(in: [page]).cards[0]
        XCTAssertFalse(right.needsCheck)
        XCTAssertEqual(Evidence.missingWords("Metformin ist nicht kontraindiziert", in: "Metformin ist kontraindiziert"), ["nicht"])
        XCTAssertEqual(Evidence.missingWords("Schilddrüsenhormone hemmen TSH", in: "Schilddrüsen- hormone hemmen TSH"), [])
    }

    func testSpelledNumbersAndFormulasAreEqual() {
        XCTAssertTrue(Evidence.isBacked("3 Lappen", by: "Die rechte Lunge hat drei Lappen"))
        XCTAssertTrue(Evidence.isBacked("drei Lappen", by: "rechts 3 Lappen"))
        XCTAssertFalse(Evidence.isBacked("2 Lappen", by: "Die rechte Lunge hat drei Lappen"))
        XCTAssertTrue(Evidence.isBacked("CO₂ steigt", by: "CO, steigt"))
        XCTAssertTrue(Evidence.isBacked("SpO2 über 94 %", by: "SpO₂ über 94 %"))
        XCTAssertFalse(Evidence.isBacked("Vitamin B6", by: "Vitamin B12"))
    }

    func testCorrectCardHasNoWarning() {
        let page = [line("HbA1c ab 6,5 %: Mittel aus 8 bis 12 Wochen"), line("Höchstens 8 000 Schritte und 1.500 ml", y: 0.3)]
        let good = analysis([
            card("Ab welchem HbA1c?", "Ab 6.5 %", quote: "HbA1c ab 6,5 %: Mittel aus 8 bis 12 Wochen"),
            card("Wie viele Schritte?", "Höchstens 8.000", quote: "Höchstens 8 000 Schritte und 1.500 ml"),
            card("Wie viel trinken?", "1500 ml", quote: "Höchstens 8 000 Schritte und 1.500 ml")
        ]).located(in: [page])
        XCTAssertEqual(good.cards.map(\.needsCheck), [false, false, false])
        let deck = good.makeDeck(photos: [Data([1])])
        XCTAssertTrue(deck.cards.allSatisfy { !$0.needsCheck && $0.evidenceChecked })
        XCTAssertFalse(AnkiExport.text(for: deck).contains(T("learn.check")))
    }

    /// Kein Beispielskript trägt eine Warnung.
    func testSamplesHaveNoWarning() throws {
        for name in SampleDeck.names {
            for language in ["de", "en"] {
                let sample = try XCTUnwrap(SampleDeck.analysis(name, language: language))
                XCTAssertEqual(sample.cards.filter(\.needsCheck).map(\.back), [], "\(name) \(language)")
                XCTAssertEqual(sample.questions.filter(\.needsCheck).map(\.explanation), [], "\(name) \(language)")
            }
        }
    }

    func testPhotoThatDoesNotExistIsFlagged() {
        let page = [line("Insulin senkt den Blutzucker")]
        for number in [0, -1, 3] {
            let found = analysis([card("Wirkung von Insulin?", "Es senkt den Blutzucker", quote: page[0].text, photo: number)]).located(in: [page])
            XCTAssertTrue(found.cards[0].needsCheck, "\(number)")
            let deck = Deck(title: "Alt", subject: "internal", photos: [Data([1]), Data([2]), Data([3])])
            found.append(to: deck, photos: [Data([4])])
            XCTAssertTrue(deck.cards[0].needsCheck, "\(number)")
            XCTAssertNil(deck.cards[0].page, "\(number)")
            XCTAssertEqual(deck.pageNumbers, [], "\(number)")
        }
    }

    func testNumbersAreComparedByValue() {
        XCTAssertTrue(Evidence.isBacked("6.50 %", by: "ab 6,5 %"))
        XCTAssertTrue(Evidence.isBacked("1000 mg", by: "1.000 mg"))
        XCTAssertTrue(Evidence.isBacked("1 000 mg", by: "1000 mg"))
        XCTAssertFalse(Evidence.isBacked("100 mg", by: "1000 mg"))
        XCTAssertFalse(Evidence.isBacked("0,5 mg", by: "5 mg"))
        XCTAssertFalse(Evidence.isBacked("1,5", by: "15"))
        XCTAssertTrue(Evidence.isBacked("keine Zahl", by: ""))
    }

    /// Die Begründung einer Fallfrage darf Werte aus dem Fall nennen, die richtige Antwort muss auf dem Foto stehen.
    func testCaseNumbersMayAppearInTheExplanation() {
        var question = thyroid("Mit 45 Jahren ist das fT4 erniedrigt.")
        question.locate(in: [[line("Hypothyreose: TSH erhöht, fT4 erniedrigt")]])
        XCTAssertFalse(question.needsCheck)
        question.explanation = "Mit 46 Jahren ist das fT4 erniedrigt."
        question.locate(in: [[line("Hypothyreose: TSH erhöht, fT4 erniedrigt")]])
        XCTAssertTrue(question.needsCheck)
    }

    /// Ältere Karten holen den Vergleich einmal nach. Danach gilt „Geprüft, stimmt“.
    func testOldCardsAreCheckedOnce() {
        let page = [line("HbA1c ab 6,5 %: Mittel aus 8 bis 12 Wochen")]
        let old = StudyCard(front: "Ab welchem HbA1c?", back: "Ab 7,5 %")
        old.sourceQuote = page[0].text
        old.place = Place(line: page[0].box, answer: [page[0].words[2].box])
        XCTAssertTrue(old.needsSearch)
        let place = old.place
        old.locate(in: page)
        XCTAssertTrue(old.needsCheck)
        XCTAssertEqual(old.place, place)
        old.needsCheck = false
        XCTAssertFalse(old.needsSearch)
        // Liefert die Texterkennung gar nichts, verliert eine gefundene Stelle ihren Beleg nicht.
        let quiet = StudyCard(front: "F", back: "Ab 6,5 %")
        quiet.sourceQuote = page[0].text
        quiet.place = place
        quiet.locate(in: [])
        XCTAssertFalse(quiet.needsCheck)
    }

    func testAnkiNamesWhatIsNotInTheScript() {
        let deck = Deck(title: "S", subject: "internal")
        let general = StudyCard(front: "F", back: "A")
        general.fromMaterial = false
        general.needsCheck = true
        let own = StudyCard(front: "Eigene", back: "B")
        own.isOwn = true
        deck.add(general)
        deck.add(own)
        XCTAssertEqual(AnkiExport.notes(for: general), [T("learn.check"), T("learn.source.general") + "."])
        XCTAssertEqual(AnkiExport.notes(for: own), [])
        XCTAssertTrue(AnkiExport.text(for: deck).contains(T("learn.source.general")))
    }

    /// Der Hinweis der KI geht auch beim Anhängen an ein vorhandenes Skript nicht verloren.
    func testNoteSurvivesAppending() {
        let deck = Deck(title: "S", subject: "internal", note: "Alt")
        let more = analysis([card("F", "A", quote: "")], note: "Unten rechts unscharf")
        more.append(to: deck, photos: [Data([1])])
        more.append(to: deck, photos: [Data([2])])
        XCTAssertEqual(deck.note, "Alt\nUnten rechts unscharf")
    }

    // MARK: Stelle

    /// „Dyspnoe“ steht im Skript als „Atemnot“: Auch das letzte Glied ist verdeckt.
    func testListIsCoveredToItsLastItem() throws {
        let row = line("Pneumonie: Fieber, Husten, Atemnot")
        let place = try XCTUnwrap(SourceFinder.place(quote: row.text, asked: "Welche Zeichen hat eine Pneumonie?", answers: ["Fieber, Husten und Dyspnoe"], in: [row]))
        XCTAssertEqual(place.answer.count, 1)
        XCTAssertEqual(place.answer[0].minX, row.words[1].box.minX, accuracy: 0.001)
        XCTAssertEqual(place.answer[0].maxX, row.words[3].box.maxX, accuracy: 0.001)
        // Auch das erste Glied.
        let front = try XCTUnwrap(SourceFinder.place(quote: row.text, asked: "Welche Zeichen hat eine Pneumonie?", answers: ["Temperaturanstieg, Husten und Atemnot"], in: [row]))
        XCTAssertEqual(front.answer[0].minX, row.words[1].box.minX, accuracy: 0.001)
        // Eine einzelne Antwort bleibt eng.
        let single = try XCTUnwrap(SourceFinder.place(quote: row.text, asked: "Welches Zeichen?", answers: ["Husten"], in: [row]))
        XCTAssertLessThan(single.answer[0].maxX, row.words[3].box.minX)
    }

    func testPlaceFollowsTheNewAnswer() throws {
        let row = line("Hypothyreose: TSH erhöht, fT4 erniedrigt")
        var draft = thyroid()
        draft.locate(in: [[row]])
        XCTAssertEqual(try XCTUnwrap(draft.place).answer[0].midX, row.words[4].box.midX, accuracy: 0.01)
        let original = CardFields(draft)

        // Nur die Fallbeschreibung: Stelle und Begründung bleiben.
        var fields = original
        fields.vignette = "Ein 60-jähriger Mann nimmt zu."
        let before = draft.place
        fields.write(to: &draft, pages: [[row]])
        XCTAssertEqual(draft.place, before)
        XCTAssertEqual(draft.explanation, original.back)

        // „Erhöht“ ist jetzt richtig: neue Stelle, die alte Begründung ist weg.
        fields = CardFields(draft)
        fields.choose(1, original: fields)
        XCTAssertEqual(fields.back, "")
        XCTAssertTrue(fields.isComplete)
        fields.write(to: &draft, pages: [[row]])
        XCTAssertEqual(try XCTUnwrap(draft.place).answer[0].midX, row.words[2].box.midX, accuracy: 0.01)
        XCTAssertEqual(draft.explanation, "")
        XCTAssertEqual(draft.wrongExplanations[0], "")
        XCTAssertEqual(draft.wrongExplanations[1], "")
        XCTAssertEqual(draft.wrongExplanations[2], "Normal nur latent.")
    }

    /// Gespeicherte Karte: Bis die neue Stelle gefunden ist, gibt es keine; nicht gefunden heißt keine.
    func testSavedCardLosesItsOldPlace() throws {
        let row = line("Hypothyreose: TSH erhöht, fT4 erniedrigt")
        let deck = analysis([], [thyroid()]).located(in: [[row]]).makeDeck(photos: [Data([1])])
        let saved = try XCTUnwrap(deck.cards.first)
        let old = try XCTUnwrap(saved.place)
        var fields = CardFields(saved)
        fields.correct = 1
        fields.write(to: saved)
        XCTAssertNil(saved.place)
        XCTAssertTrue(saved.needsSearch)
        XCTAssertEqual(saved.back, "")
        saved.locate(in: [row])
        XCTAssertNotEqual(saved.place, old)
        XCTAssertEqual(try XCTUnwrap(saved.place).answer[0].midX, row.words[2].box.midX, accuracy: 0.01)
        XCTAssertEqual(saved.shortAnswer, "Erhöht")
        fields = CardFields(saved)
        fields.front = "Neue Frage?"
        fields.write(to: saved)
        saved.locate(in: [line("Ganz andere Seite")])
        XCTAssertNil(saved.place)
        XCTAssertTrue(saved.needsCheck)
    }

    func testChoosingBackRestoresTheExplanation() {
        let original = CardFields(thyroid())
        var fields = original
        fields.choose(2, original: original)
        fields.choose(0, original: original)
        XCTAssertEqual(fields, original)
        fields.back = "Eigene Begründung"
        fields.choose(1, original: original)
        XCTAssertEqual(fields.back, "Eigene Begründung")
    }

    // MARK: Lernrunde

    private func pageOfThree() -> Deck {
        let rows = [line("Insulin senkt den Blutzucker", y: 0.2), line("Glukagon hebt den Blutzucker", y: 0.3), line("Somatostatin hemmt beide Hormone", y: 0.4)]
        let deck = analysis([
            card("Was macht Insulin?", "Es senkt den Zucker", quote: rows[0].text), card("Was macht Glukagon?", "Es hebt den Zucker", quote: rows[1].text),
            card("Was macht Somatostatin?", "Es hemmt beide", quote: rows[2].text)
        ]).located(in: [rows]).makeDeck(photos: [Data([1])])
        for card in deck.cards {
            card.box = 3
            card.due = .distantFuture
        }
        return deck
    }

    /// Graue Streifen als Zeile auf der Seite: 2, 3 oder 4.
    private func grey(_ round: LearnRound, _ deck: Deck) -> [Int] {
        guard let card = round.card else { return [] }
        return deck.resting(around: card.place, of: card, coming: round.coming).flatMap(\.rects).map { Int(($0.minY * 10).rounded()) }.sorted()
    }

    /// Drei nicht fällige Karten einer Seite: Was in der Runde noch kommt, bleibt grau, auch nach „Nochmal“.
    func testComingAnswersStayCovered() {
        let deck = pageOfThree()
        let cards = deck.cards.sorted { ($0.place?.line.minY ?? 0) < ($1.place?.line.minY ?? 0) }
        var round = LearnRound(cards)
        XCTAssertEqual(grey(round, deck), [3, 4])
        round.advance(.again)
        XCTAssertEqual(grey(round, deck), [2, 4])
        round.advance(.sure)
        XCTAssertEqual(grey(round, deck), [2])
        round.advance(.sure)
        XCTAssertEqual(grey(round, deck), [])
        XCTAssertEqual(round.card?.id, cards[0].id)
        // Ohne eigene Stelle (Beleg nicht gefunden) verrät die Seite die anderen trotzdem nicht.
        XCTAssertEqual(deck.resting(around: nil, of: cards[0], coming: [cards[1], cards[2]]).count, 2)
    }

    /// Eine ganze Runde: Zähler, Wiederkehr höchstens zweimal, Ende.
    func testWholeRound() {
        let deck = pageOfThree()
        var round = LearnRound(deck.cards)
        let first = deck.cards[0]
        var shown: [UUID] = []
        while let card = round.card, shown.count < 20 {
            shown.append(card.id)
            round.advance(card.id == first.id ? .again : .sure)
        }
        XCTAssertTrue(round.isFinished)
        XCTAssertEqual(shown.count, 5)
        XCTAssertEqual(shown.filter { $0 == first.id }.count, LearnRound.mostTurns)
        XCTAssertEqual(round.known.count, 2)
        XCTAssertEqual(round.seen.count, 3)
        XCTAssertEqual(round.cards.count, 3)
        XCTAssertTrue(round.coming.isEmpty)
    }

    /// Zwei Antworten in einer Zeile: Von der anderen bleibt nur ihr Teil grau, und der Wortlaut der Zeile wird nicht gezeigt.
    @MainActor
    func testSharedLineKeepsTheOtherAnswer() throws {
        let row = line("Hypothyreose: TSH erhöht, fT4 erniedrigt")
        let deck = analysis([card("Wie ist das TSH bei Hypothyreose?", "Erhöht", quote: row.text), card("Wie ist das fT4 bei Hypothyreose?", "Erniedrigt", quote: row.text)])
            .located(in: [[row]]).makeDeck(photos: [Data([1])])
        let tsh = try XCTUnwrap(deck.cards.first { $0.back == "Erhöht" })
        let other = try XCTUnwrap(deck.cards.first { $0.back == "Erniedrigt" })
        let marks = deck.resting(around: tsh.place, of: tsh, coming: [other])
        XCTAssertEqual(marks.flatMap(\.rects).count, 1)
        XCTAssertTrue(try XCTUnwrap(tsh.place).sharesLine(with: marks))
        XCTAssertFalse(SpokenCard.window(tsh, revealed: true, others: marks).contains("erniedrigt"))
        XCTAssertTrue(SpokenCard.window(tsh, revealed: true).contains(row.text))
    }

    // MARK: VoiceOver

    @MainActor
    func testSpokenTextsDoNotTellTheAnswer() throws {
        let deck = pageOfThree()
        for card in deck.cards {
            let text = SpokenCard.window(card, revealed: false)
            XCTAssertFalse(text.contains(card.back) || text.contains(card.sourceQuote), text)
        }
        let question = try XCTUnwrap(analysis([], [thyroid()]).makeDeck(photos: []).cards.first)
        for i in question.options.indices {
            let covered = SpokenCard.option(i, of: question, revealed: false, isStruck: false, isWrongPick: false)
            XCTAssertEqual(covered, "\(LetterDot.name(i)): \(question.options[i])")
            XCTAssertTrue(SpokenCard.option(i, of: question, revealed: false, isStruck: true, isWrongPick: false).contains(T("learn.struck")))
        }
        XCTAssertTrue(SpokenCard.option(0, of: question, revealed: true, isStruck: false, isWrongPick: false).contains(T("exam.right")))
        let wrong = SpokenCard.option(1, of: question, revealed: false, isStruck: false, isWrongPick: true)
        XCTAssertTrue(wrong.contains(question.wrongExplanations[1]) && !wrong.contains(T("exam.right")))
    }
}
