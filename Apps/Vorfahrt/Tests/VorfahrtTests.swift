import XCTest
@testable import Vorfahrt

final class VorfahrtTests: XCTestCase {
    private func bank(_ lang: String) -> [Question] {
        for b in [Bundle.main] + Bundle.allBundles {
            let list = QuestionBank.load(language: lang, bundle: b)
            if !list.isEmpty { return list }
        }
        return []
    }

    func testQuestionFilesValid() {
        let de = bank("de"), en = bank("en")
        XCTAssertGreaterThanOrEqual(de.count, 40)
        XCTAssertEqual(QuestionBank.problems(de), [])
        XCTAssertEqual(QuestionBank.problems(en), [])
        // Beide Sprachen gleich aufgebaut: gleiche Kennungen, gleiche richtige Antworten.
        XCTAssertEqual(de.map(\.id), en.map(\.id))
        for (a, b) in zip(de, en) {
            XCTAssertEqual(a.answers.map(\.correct), b.answers.map(\.correct), a.id)
            XCTAssertEqual(a.number, b.number, a.id)
            XCTAssertEqual(a.points, b.points, a.id)
        }
        // Jedes Thema kommt vor.
        XCTAssertEqual(Set(de.map(\.topic)), Set(Topic.allCases))
    }

    func testScoringNeedsExactSelection() {
        let q = Question(id: "x", topic: .danger, basis: .basic, points: 4, text: "?",
                         answers: [.init(text: "a", correct: true), .init(text: "b", correct: false), .init(text: "c", correct: true)],
                         number: nil, unit: nil, explanation: "e", sign: nil)
        XCTAssertTrue(q.isCorrect(selected: [0, 2]))
        XCTAssertFalse(q.isCorrect(selected: [0]))
        XCTAssertFalse(q.isCorrect(selected: [0, 1, 2]))
    }

    func testExamRules() {
        func q(_ p: Int) -> Question {
            Question(id: UUID().uuidString, topic: .signs, basis: .basic, points: p, text: "?", answers: [],
                     number: 1, unit: nil, explanation: "e", sign: nil)
        }
        XCTAssertTrue(ExamRules.evaluate(wrong: [q(5), q(4)]).passed)          // 9 Punkte
        XCTAssertTrue(ExamRules.evaluate(wrong: [q(5), q(3), q(2)]).passed)    // 10 Punkte
        XCTAssertFalse(ExamRules.evaluate(wrong: [q(5), q(5)]).passed)         // zwei 5er
        XCTAssertFalse(ExamRules.evaluate(wrong: [q(4), q(4), q(3)]).passed)   // 11 Punkte
    }

    func testExamDrawHas30Distinct() {
        var rng = SeededRNG(seed: 1)
        let exam = ExamRules.draw(from: bank("de"), using: &rng)
        XCTAssertEqual(exam.count, 30)
        XCTAssertEqual(Set(exam.map(\.id)).count, 30)
    }

    func testLeitnerPath() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        var s = CardState()
        s = Leitner.answer(s, correct: false, now: now)
        XCTAssertEqual(s.stage, .shaky)
        XCTAssertTrue(Leitner.isDue(s, now: now))
        s = Leitner.answer(s, correct: true, now: now)
        XCTAssertEqual(s.stage, .almost)
        s = Leitner.answer(s, correct: true, now: now)
        XCTAssertEqual(s.stage, .almost)
        s = Leitner.answer(s, correct: true, now: now)
        XCTAssertEqual(s.stage, .solid)
        XCTAssertFalse(Leitner.isDue(s, now: now))
        s = Leitner.answer(s, correct: false, now: now)
        XCTAssertEqual(s.stage, .shaky)
        XCTAssertEqual(s.wrong, 2)
    }

    func testReadinessRangeGrowsWithKnowledge() {
        let b = bank("de")
        let none = Readiness.estimate(bank: b, states: [:], runs: 200)
        var all: [String: CardState] = [:]
        for q in b { all[q.id] = CardState(stage: .solid) }
        let full = Readiness.estimate(bank: b, states: all, runs: 200)
        XCTAssertLessThan(none.high, full.high)
        XCTAssertGreaterThanOrEqual(full.low, 60)
        XCTAssertEqual(none.confidence, 0)
        XCTAssertEqual(full.confidence, 2)
        XCTAssertLessThanOrEqual(full.low, full.high)
    }

    func testDailyPlan() {
        let p = DailyPlan.today(newLeft: 400, due: 12, daysLeft: 23)
        XCTAssertEqual(p.fresh, 20)
        XCTAssertEqual(p.review, 12)
        XCTAssertEqual(DailyPlan.today(newLeft: 400, due: 50, daysLeft: 2).fresh, 0)
        XCTAssertEqual(DailyPlan.today(newLeft: 5, due: 0, daysLeft: nil).fresh, 5)
        XCTAssertEqual(DailyPlan.today(newLeft: 0, due: 0, daysLeft: 10).total, 0)
    }

    func testTipSplit() {
        let a = QuizView.split("Wo ein Ball rollt, ist ein Kind oft nicht weit. Bremsbereit sein und langsamer fahren.")
        XCTAssertEqual(a.tip, "Wo ein Ball rollt, ist ein Kind oft nicht weit.")
        XCTAssertEqual(a.rest, "Bremsbereit sein und langsamer fahren.")
        let b = QuizView.split("Höchstens 50 km/h, z. B. bei Nebel (StVO § 3 Abs. 1).")
        XCTAssertEqual(b.rest, "")
    }

    func testSearch() {
        let bank = bank("de")
        XCTAssertFalse(QuestionSearch.find("NEBEL", in: bank).isEmpty)
        XCTAssertFalse(QuestionSearch.find("Sichtweite nebel", in: bank).isEmpty)
        XCTAssertTrue(QuestionSearch.find("   ", in: bank).isEmpty)
        XCTAssertTrue(QuestionSearch.find("xyzqwv", in: bank).isEmpty)
    }

    /// Heute (Design v2): „noch N Fragen“ sinkt mit jeder Antwort der Etappe, andere Runden zählen nicht.
    @MainActor func testLegProgress() {
        let store = LearningStore(bank: bank("de"), url: nil)
        let start = store.legProgress()
        XCTAssertEqual(start.done, 0)
        XCTAssertGreaterThan(start.total, 0)
        let qs = store.todayQuestions()
        store.record(qs[0], correct: true)
        XCTAssertEqual(store.legProgress().done, 0)
        store.record(qs[1], correct: false, leg: true)
        store.record(qs[2], correct: true, leg: true)
        XCTAssertEqual(store.legProgress().done, 2)
        XCTAssertLessThanOrEqual(store.legProgress().done, store.legProgress().total)
    }
}
