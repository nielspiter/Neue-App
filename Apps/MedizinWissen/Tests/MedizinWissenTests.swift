import XCTest
import SwiftData
@testable import MedizinWissen

final class MedizinWissenTests: XCTestCase {
    /// Eigener Speicher im Arbeitsspeicher, damit SwiftData-Objekte in den Tests sicher angelegt werden können.
    private var container: ModelContainer?

    override func setUpWithError() throws {
        container = try ModelContainer(for: Deck.self, StudyCard.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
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
        for (i, answer) in answers.enumerated() {
            Repetition.apply(answer, to: deck.cards[i], now: day("2026-12-14 09:0\(i)"), calendar: calendar)
        }
        let trail = Repetition.errorTrail(deck.cards, subject: deck.subject)
        XCTAssertEqual(trail, [.again, .unsure, .again, .sure, .sure, .again]) // älteste links, höchstens 6
        let focus = try XCTUnwrap(Repetition.focusSubject(deck.cards))
        XCTAssertEqual(focus.subject, deck.subject)
        XCTAssertEqual(focus.cards.count, 3)
    }
}
