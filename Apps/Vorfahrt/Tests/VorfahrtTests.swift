import XCTest
import SwiftUI
import PhotoCore
@testable import Vorfahrt

final class VorfahrtTests: XCTestCase {
    /// Fester Zeitpunkt (15.01.2027, mittags in der Zeitzone des Geräts), damit nichts vom Tag des Laufs abhängt.
    private let noon: Date = {
        var c = DateComponents()
        c.year = 2027; c.month = 1; c.day = 15; c.hour = 12
        return Calendar.current.date(from: c)!
    }()

    private func day(_ n: Int, from d: Date? = nil) -> Date { Calendar.current.date(byAdding: .day, value: n, to: d ?? noon)! }

    private func bank(_ lang: String) -> [Question] {
        for b in [Bundle.main] + Bundle.allBundles {
            let list = QuestionBank.load(language: lang, bundle: b)
            if !list.isEmpty { return list }
        }
        return []
    }

    private func question(_ points: Int, id: String = UUID().uuidString) -> Question {
        Question(id: id, topic: .signs, basis: .basic, points: points, text: "?", answers: [],
                 number: 1, unit: nil, explanation: "e", sign: nil)
    }

    private func tempURL() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("etavo-test-\(UUID().uuidString).json")
    }

    // MARK: Fragen

    func testQuestionFilesValid() {
        let de = bank("de"), en = bank("en")
        XCTAssertGreaterThanOrEqual(de.count, 266)
        XCTAssertEqual(QuestionBank.problems(de), [])
        XCTAssertEqual(QuestionBank.problems(en), [])
        // Beide Sprachen gleich aufgebaut: gleiche Kennungen, gleiche richtige Antworten.
        XCTAssertEqual(de.map(\.id), en.map(\.id))
        for (a, b) in zip(de, en) {
            XCTAssertEqual(a.answers.map(\.correct), b.answers.map(\.correct), a.id)
            XCTAssertEqual(a.number, b.number, a.id)
            XCTAssertEqual(a.points, b.points, a.id)
            XCTAssertEqual(a.scene, b.scene, a.id)
        }
        // Jedes Thema kommt vor.
        XCTAssertEqual(Set(de.map(\.topic)), Set(Topic.allCases))
        // Untergrenze je Thema, damit keines wieder dünner wird. Ziel sind 40 je Thema (UEBERGABE.md).
        for t in Topic.allCases { XCTAssertGreaterThanOrEqual(de.filter { $0.topic == t }.count, 24, t.rawValue) }
    }

    /// Keine Frage gibt es zweimal, und jede neue Frage nennt in beiden Sprachen ihre Fundstelle.
    func testQuestionsAreUniqueAndNewOnesNameTheirSource() {
        let firstNew: [Character: Int] = ["g": 37, "s": 29, "v": 53, "p": 36, "u": 20, "b": 34, "t": 29, "e": 23]
        for lang in ["de", "en"] {
            let list = bank(lang)
            let keys = list.map { q in ([q.text, q.sign ?? "", q.scene?.rawValue ?? ""] + q.answers.map(\.text)).joined(separator: "|") }
            XCTAssertEqual(Set(keys).count, list.count, lang)
            let new = list.filter { q in q.id.first.flatMap { firstNew[$0] }.map { (Int(q.id.dropFirst()) ?? 0) >= $0 } ?? false }
            XCTAssertGreaterThanOrEqual(new.count, 13)
            for q in new { XCTAssertTrue(q.explanation.contains("§"), "\(lang) \(q.id)") }
        }
    }

    /// Jedes Thema hat eine Seite zum Nachlesen, in beiden Sprachen gleich aufgebaut; jeder Punkt nennt seine Fundstelle.
    func testEveryTopicHasAReadingPage() {
        let de = TopicPages.load(language: "de"), en = TopicPages.load(language: "en")
        XCTAssertEqual(de.map(\.topic), Topic.allCases)
        XCTAssertEqual(en.map(\.topic), Topic.allCases)
        for (a, b) in zip(de, en) {
            XCTAssertTrue((4...6).contains(a.points.count), a.topic.rawValue)
            XCTAssertEqual(a.points.count, b.points.count, a.topic.rawValue)
            XCTAssertEqual(Set(a.points.map(\.title)).count, a.points.count, "Überschriften sind die Kennung der Zeilen")
            XCTAssertEqual(Set(b.points.map(\.title)).count, b.points.count)
            for p in a.points + b.points {
                XCTAssertFalse(p.title.isEmpty || p.text.isEmpty)
                XCTAssertTrue(p.source.contains("§"), p.title)
            }
        }
        // Andere Sprachen zeigen wie bei den Fragen die deutsche Seite.
        XCTAssertEqual(TopicPages.load(language: "pl"), de)
        // Aus jeder Frage erreichbar: Zu ihrem Thema gibt es eine Seite.
        for q in bank("de") { XCTAssertTrue(de.contains { $0.topic == q.topic }, q.id) }
    }

    func testScoringNeedsExactSelection() {
        let q = Question(id: "x", topic: .danger, basis: .basic, points: 4, text: "?",
                         answers: [.init(text: "a", correct: true), .init(text: "b", correct: false), .init(text: "c", correct: true)],
                         number: nil, unit: nil, explanation: "e", sign: nil)
        XCTAssertTrue(q.isCorrect(selected: [0, 2]))
        XCTAssertFalse(q.isCorrect(selected: [0]))
        XCTAssertFalse(q.isCorrect(selected: [0, 1, 2]))
    }

    /// Mischen ändert nur die Reihenfolge; die Bewertung über die Originalplätze bleibt gleich.
    func testShuffleKeepsScoring() {
        var rng = SeededRNG(seed: 3)
        for q in bank("de") where !q.isNumber {
            let m = q.shuffled(using: &rng)
            XCTAssertEqual(Set(m.answers.map(\.text)), Set(q.answers.map(\.text)))
            let right = Set(m.answers.indices.filter { m.answers[$0].correct })
            XCTAssertTrue(m.isCorrect(selected: right))
            XCTAssertTrue(q.isRight(ExamAnswer(picks: m.origins(of: right))))
            XCTAssertEqual(q.ordered(by: m.answers.compactMap(\.origin)).answers, m.answers)
        }
    }

    // MARK: Prüfungsregeln

    func testExamRules() {
        let r = ExamRules()
        XCTAssertTrue(r.evaluate(wrong: [question(5), question(4)]).passed)                    // 9 Punkte
        XCTAssertTrue(r.evaluate(wrong: [question(5), question(3), question(2)]).passed)       // 10 Punkte
        XCTAssertFalse(r.evaluate(wrong: [question(5), question(5)]).passed)                   // zwei 5er
        XCTAssertFalse(r.evaluate(wrong: [question(4), question(4), question(3)]).passed)      // 11 Punkte
    }

    /// Erweiterung (FeV Anlage 7): 20 Fragen, höchstens 6 Fehlerpunkte, zwei 5er immer nicht bestanden.
    func testExtensionRules() {
        let r = ExamRules(.extended)
        XCTAssertEqual(r.count, 20)
        XCTAssertTrue(r.evaluate(wrong: [question(3), question(3)]).passed)
        XCTAssertFalse(r.evaluate(wrong: [question(4), question(3)]).passed)
        XCTAssertFalse(r.evaluate(wrong: [question(5), question(5)]).passed)
        var rng = SeededRNG(seed: 2)
        XCTAssertEqual(r.draw(from: bank("de"), using: &rng).count, 20)
    }

    func testExamDrawHas30Distinct() {
        var rng = SeededRNG(seed: 1)
        let exam = ExamRules().draw(from: bank("de"), using: &rng)
        XCTAssertEqual(exam.count, 30)
        XCTAssertEqual(Set(exam.map(\.id)).count, 30)
        XCTAssertEqual(exam.filter { $0.basis == .basic }.count, 20)
        XCTAssertEqual(exam.filter { $0.basis == .classB }.count, 10)
    }

    @MainActor func testExamKindChangesExam() {
        let store = LearningStore(bank: bank("de"), url: nil)
        XCTAssertEqual(store.startExam(now: noon).questionIDs.count, 30)
        store.setExamKind(AppRecipe.examKind(OnboardingAnswers(values: ["kind": "extension"])))
        let draft = store.startExam(now: noon)
        XCTAssertEqual(draft.questionIDs.count, 20)
        XCTAssertEqual(draft.rules.maxPoints, 6)
    }

    // MARK: Übungsprüfung

    /// Antworten, Markierung und Platz überstehen einen Neustart der App; die Zeit läuft weiter.
    @MainActor func testExamSurvivesRestart() throws {
        let url = tempURL()
        defer { try? FileManager.default.removeItem(at: url) }
        let store = LearningStore(bank: bank("de"), url: url)
        var draft = store.startExam(now: noon)
        let first = try XCTUnwrap(draft.questions(from: store.bank).first { !$0.isNumber })
        draft.toggle(1, in: first.id)
        draft.toggleMark(first.id)
        draft.go(to: 4)
        store.saveExam(draft)
        let again = try XCTUnwrap(LearningStore(bank: bank("en"), url: url).data.openExam)
        XCTAssertEqual(again, draft)
        XCTAssertEqual(again.index, 4)
        XCTAssertEqual(again.answeredCount, 1)
        XCTAssertEqual(again.openCount, 29)
        XCTAssertEqual(again.secondsLeft(now: noon.addingTimeInterval(600)), 35 * 60)
        XCTAssertTrue(again.isTimeUp(now: noon.addingTimeInterval(45 * 60)))
    }

    /// Sprachwechsel mitten in der Frage: andere Texte, gleiche Reihenfolge der Antworten.
    @MainActor func testLanguageSwitchKeepsTheQuestion() throws {
        var rng = SeededRNG(seed: 3)
        let de = bank("de"), en = bank("en")
        let q = try XCTUnwrap(de.first { !$0.isNumber }).shuffled(using: &rng)
        let other = QuizView.localized(q, in: en)
        XCTAssertEqual(other.id, q.id)
        XCTAssertNotEqual(other.text, q.text)
        XCTAssertEqual(other.answers.map(\.origin), q.answers.map(\.origin))
        XCTAssertEqual(other.answers.map(\.correct), q.answers.map(\.correct))
    }

    func testDraftNavigationStaysInside() {
        var d = ExamDraft(kind: .first, questions: [question(3, id: "a"), question(3, id: "b")], start: noon)
        d.go(to: -3); XCTAssertEqual(d.index, 0)
        d.go(to: 9); XCTAssertEqual(d.index, 1)
        d.toggle(2, in: "a"); d.toggle(2, in: "a")
        XCTAssertTrue(d.answer("a").isEmpty)
        d.setNumber(1, in: "b")
        XCTAssertEqual(d.wrong(in: d.questions(from: [question(3, id: "a"), question(3, id: "b")])).map(\.id), ["a"])
    }

    /// Offene Fragen zählen als falsch, der Verlauf enthält die eigenen Antworten, der Lernkasten bekommt nur Beantwortetes.
    @MainActor func testSubmitStoresAnswers() throws {
        let store = LearningStore(bank: bank("de"), url: nil)
        var draft = store.startExam(now: noon)
        let q = try XCTUnwrap(draft.questions(from: store.bank).first { !$0.isNumber })
        for i in q.answers where i.correct { draft.toggle(try XCTUnwrap(i.origin), in: q.id) }
        let rec = store.submitExam(draft, now: noon)
        XCTAssertFalse(rec.passed)
        XCTAssertNil(store.data.openExam)
        let wrong = store.data.exams[0].wrong(in: store.bank)
        XCTAssertEqual(wrong.count, 29)
        XCTAssertFalse(wrong.contains { $0.id == q.id })
        XCTAssertEqual(rec.errorPoints, wrong.reduce(0) { $0 + $1.points })
        XCTAssertEqual(store.state(q.id).right, 1)
        XCTAssertEqual(store.data.cards.count, 1)
        XCTAssertEqual(store.practiceCount(now: noon), 0, "Übungsprüfungen zählen nicht für die Tagesgrenze")
    }

    @MainActor func testExpiredExamIsSubmitted() {
        let store = LearningStore(bank: bank("de"), url: nil)
        var draft = store.startExam(now: noon)
        XCTAssertNil(store.submitExpiredExam(now: noon.addingTimeInterval(60)))
        XCTAssertNotNil(store.data.openExam)
        let q = draft.questions(from: store.bank)[0]
        if q.isNumber { draft.setNumber(1, in: q.id) } else { draft.toggle(0, in: q.id) }
        store.saveExam(draft)
        let rec = store.submitExpiredExam(now: day(1))
        XCTAssertEqual(rec?.timeUp, true)
        XCTAssertEqual(rec?.date, draft.end)
        // Ohne eine einzige Antwort entsteht kein Eintrag.
        _ = store.startExam(now: noon)
        XCTAssertNil(store.submitExpiredExam(now: day(1)))
        XCTAssertNil(store.data.openExam)
        XCTAssertEqual(store.data.exams.count, 1)
    }

    @MainActor func testMistakeShowsOwnAndRightAnswer() {
        let q = Question(id: "x", topic: .danger, basis: .basic, points: 4, text: "?",
                         answers: [.init(text: "a", correct: true, origin: 0), .init(text: "b", correct: false, origin: 1)],
                         number: nil, unit: nil, explanation: "e", sign: nil)
        XCTAssertEqual(MistakeRow.lines(q, ExamAnswer(picks: [1])), [.init(text: "b", kind: .wrong), .init(text: "a", kind: .right)])
        XCTAssertEqual(MistakeRow.lines(q, ExamAnswer()), [.init(text: T("result.unanswered"), kind: .wrong), .init(text: "a", kind: .right)])
        // Teilweise richtig: Das Übersehene ist als solches vermerkt, das richtig Gewählte steht nicht als Fehler da.
        let two = Question(id: "y", topic: .danger, basis: .basic, points: 4, text: "?",
                           answers: [.init(text: "a", correct: true, origin: 0), .init(text: "b", correct: true, origin: 1)],
                           number: nil, unit: nil, explanation: "e", sign: nil)
        XCTAssertEqual(MistakeRow.lines(two, ExamAnswer(picks: [0])), [.init(text: "a", kind: .right), .init(text: "b", kind: .missed)])
        XCTAssertEqual(MistakeRow.lines(question(3), ExamAnswer(number: 2)).map(\.kind), [.wrong, .right])
    }

    /// FeV Anlage 7 Nr. 1.2.3: Zwei falsche Fragen mit 5 Punkten heißen nicht bestanden, obwohl 10 Punkte sonst erlaubt sind.
    /// Geprüft auf dem ganzen Weg: abgeben, Verlauf, Satz im Ergebnis, Auto vor der Ziellinie.
    @MainActor func testTwoFivesFailWithTenPoints() throws {
        let store = LearningStore(bank: bank("de"), url: nil)
        let sample = store.sampleExam(wrong: ["e01", "p01"], date: noon)
        var draft = ExamDraft(kind: .first, questions: store.bank.filter { sample.questionIDs?.contains($0.id) == true }, start: noon)
        draft.answers = try XCTUnwrap(sample.answers)
        let rec = store.submitExam(draft, now: noon)
        XCTAssertEqual(rec.errorPoints, 10)
        XCTAssertEqual(rec.wrong(in: store.bank).map(\.points), [5, 5])
        XCTAssertFalse(rec.passed)
        XCTAssertTrue(rec.failedByFives)
        XCTAssertEqual(ExamResultView.summary(rec), T("result.twoFives", 10))
        let lane = ExamLanes.Lane(rec)
        XCTAssertFalse(lane.passed)
        XCTAssertLessThan(ExamLanes.scale([lane]).distance(lane), 0)
        XCTAssertLessThan(ResultLane.scale(lane).distance(lane), 0)
        // Zehn Punkte ohne zwei Fünfer sind bestanden, elf Punkte scheitern an den Punkten.
        XCTAssertTrue(ExamRules().evaluate(wrong: [question(5), question(3), question(2)]).passed)
        let eleven = store.sampleExam(wrong: ["g01", "g02", "t03"], date: noon)
        XCTAssertEqual(eleven.errorPoints, 11)
        XCTAssertFalse(eleven.failedByFives)
        XCTAssertEqual(ExamResultView.summary(eleven), T("result.tooMany", 11, 10))
    }

    private func lane(_ points: Int, kind: ExamKind = .first, fives: Bool = false) -> ExamLanes.Lane {
        let limit = ExamRules(kind).maxPoints
        return ExamLanes.Lane(ExamRecord(date: noon, errorPoints: points, passed: points <= limit && !fives, byTopic: [:], kind: kind))
    }

    /// Bestanden liegt hinter der Ziellinie, nicht bestanden davor; nie steht ein Auto darauf, und mehr Punkte sind nie weiter vorn.
    @MainActor func testExamLanesPutPassedBehindTheLine() {
        for kind in ExamKind.allCases {
            let limit = ExamRules(kind).maxPoints
            for other in [0, limit, 19, 60] {
                var last = CGFloat.infinity
                for points in 0...60 {
                    let l = lane(points, kind: kind), pair = [l, lane(other, kind: kind)]
                    let scale = ExamLanes.scale(pair), d = scale.distance(l)
                    if points <= limit { XCTAssertGreaterThanOrEqual(d, 22) } else { XCTAssertLessThanOrEqual(d, -22) }
                    // Halbe Autolänge 17: Alles bleibt auf der Fahrbahn.
                    XCTAssertGreaterThanOrEqual(scale.line - d, 17, "\(points)/\(other)")
                    XCTAssertLessThanOrEqual(scale.line - d, ExamLanes.height - 17, "\(points)/\(other)")
                    let fixed = LaneScale(step: 3, line: 100, gap: 22).distance(l)
                    XCTAssertLessThanOrEqual(fixed, last)
                    last = fixed
                    let single = ResultLane.scale(l), x = 393 - single.line + single.distance(l)
                    XCTAssertTrue((25...368).contains(x), "\(points): \(x)")
                }
            }
        }
    }

    /// Maßstäblich: Von 19 zu 14 und von 14 zu 9 Fehlerpunkten sind es gleich viele Punkte, also gleich viel Weg.
    @MainActor func testExamLanesAreToScale() {
        let lanes = [lane(19), lane(14), lane(9)], scale = ExamLanes.scale(lanes), d = lanes.map(scale.distance)
        XCTAssertEqual(scale.step, LaneScale.fullStep)
        XCTAssertEqual(d[1] - d[0], 5 * scale.step, accuracy: 0.001)
        XCTAssertEqual(d[2] - d[1], 5 * scale.step, accuracy: 0.001)
    }

    /// Der Kauf läuft nie ab (`Purchases`: Einmalkauf ohne Ende). Also darf die Bezahlseite kein Ende nennen und kein Abo.
    func testPaywallNamesTheRealDuration() {
        XCTAssertNotNil(AppRecipe.config.subscriptions.oneTime.lifetimeID)
        XCTAssertNil(AppRecipe.config.subscriptions.oneTime.passID)
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        XCTAssertTrue(T("paywall.sub").contains("dauerhaft"))
        XCTAssertFalse(T("paywall.sub").contains("bis Sie"))
        XCTAssertTrue(T("paywall.free.exams", FreeLimits.examsPerDay).contains("Übungsprüfung am"))
    }

    /// Straße der Bezahlseite: 15 Markierungen bis zur Haltelinie, dahinter noch Weg bis zum Ziel, alles auf dem geraden Stück.
    @MainActor func testPaywallRoadMatchesTheFreeLimit() {
        let track = PaywallRoad.track(height: 455)
        let stop = track.point(PaywallRoad.way(to: 170))
        XCTAssertEqual(stop.x, PaywallRoad.x, accuracy: 0.5)
        XCTAssertEqual(stop.y, 170, accuracy: 1)
        XCTAssertEqual(track.point(PaywallRoad.way(to: 337)).y, 337, accuracy: 1)
    }

    /// Die App nennt keine Prüfungszeit als amtlich: Vor dem Start steht keine, im Rechenweg heißt sie „unsere Übungszeit“.
    func testExamTimeIsNotSoldAsOfficial() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        for lang in AppLang.codes {
            UserDefaults.standard.set(lang, forKey: AppLang.key)
            let r = ExamRules()
            XCTAssertFalse(T("exam.own", r.count).contains("45"), lang)
            XCTAssertFalse(T("exam.rules", r.count, r.maxPoints).contains("45"), lang)
            XCTAssertTrue(T("exam.timeNote", r.minutes).contains("45"), lang)
            XCTAssertTrue(T("exam.stand").contains("2027"), lang)
        }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        XCTAssertTrue(T("exam.timeNote", 45).contains("unsere Übungszeit"))
        // Überall, wo Fragen beworben werden, steht, dass es eigene sind.
        for s in [T("q.welcome.own", 253), T("topics.own", 253), T("exam.own", 30)] {
            XCTAssertTrue(s.contains("eigene") && s.contains("amtlichen"), s)
        }
    }

    func testReadinessLevelIsCautious() {
        XCTAssertEqual(Readiness.level(low: 10, high: 34), .early)
        XCTAssertEqual(Readiness.level(low: 34, high: 58), .unsure)
        XCTAssertEqual(Readiness.level(low: 59, high: 99), .unsure, "Das untere Ende der Spanne entscheidet")
        XCTAssertEqual(Readiness.level(low: 60, high: 80), .good)
    }

    // MARK: Lernkasten, Plan, Reife

    func testLeitnerPath() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        var s = CardState()
        s = Leitner.answer(s, correct: false, now: now)
        XCTAssertEqual(s.stage, .shaky)
        XCTAssertTrue(Leitner.isDue(s, now: now))
        s = Leitner.answer(s, correct: true, now: now)
        XCTAssertEqual(s.stage, .almost)
        // Noch zweimal am selben Tag richtig: zählt als Treffer, macht aber nicht „sicher“.
        let due = s.due
        s = Leitner.answer(Leitner.answer(s, correct: true, now: now), correct: true, now: now)
        XCTAssertEqual(s.stage, .almost)
        XCTAssertEqual(s.streak, 0)
        XCTAssertEqual(s.due, due)
        XCTAssertEqual(s.right, 3)
        s = Leitner.answer(s, correct: true, now: day(1, from: now))
        XCTAssertEqual(s.stage, .almost)
        s = Leitner.answer(s, correct: true, now: day(4, from: now))
        XCTAssertEqual(s.stage, .solid)
        XCTAssertFalse(Leitner.isDue(s, now: day(4, from: now)))
        s = Leitner.answer(s, correct: false, now: day(4, from: now))
        XCTAssertEqual(s.stage, .shaky)
        XCTAssertEqual(s.wrong, 2)
    }

    func testReadinessRangeGrowsWithKnowledge() {
        let b = bank("de")
        let none = Readiness.estimate(bank: b, states: [:], tallies: [:], runs: 200)
        var all: [String: CardState] = [:]
        for q in b { all[q.id] = CardState(stage: .solid) }
        // Wer 253 Fragen bis „sicher“ gebracht hat, hat jede mehrmals beantwortet.
        let tallies: [Stage: HitTally] = [.new: .init(right: 180, total: 253), .almost: .init(right: 500, total: 540),
                                          .solid: .init(right: 245, total: 250)]
        let full = Readiness.estimate(bank: b, states: all, tallies: tallies, runs: 200)
        XCTAssertLessThan(none.high, full.high)
        XCTAssertGreaterThanOrEqual(full.low, 60)
        XCTAssertEqual(none.confidence, 0)
        XCTAssertEqual(none.answers, 0)
        XCTAssertNil(none.weakest)
        XCTAssertEqual(full.confidence, 2)
        XCTAssertLessThanOrEqual(full.low, full.high)
    }

    /// Die Prüfungsreife kommt aus den eigenen Treffern: gleicher Lernkasten, schlechtere Quote → kleinere Spanne nach oben;
    /// mehr Antworten → engere Spanne.
    func testReadinessUsesOwnAnswers() {
        let b = bank("de")
        var all: [String: CardState] = [:]
        for q in b { all[q.id] = CardState(stage: .almost) }
        let good = Readiness.estimate(bank: b, states: all, tallies: [.almost: .init(right: 196, total: 200)])
        let bad = Readiness.estimate(bank: b, states: all, tallies: [.almost: .init(right: 140, total: 200)])
        XCTAssertGreaterThan(good.low, bad.high)
        let few = Readiness.rate(.almost, [.almost: .init(right: 9, total: 10)])
        let many = Readiness.rate(.almost, [.almost: .init(right: 900, total: 1000)])
        XCTAssertGreaterThan(few.error, many.error * 5)
    }

    @MainActor func testAnswersFeedReadiness() {
        let store = LearningStore(bank: bank("de"), url: nil)
        let before = store.readiness
        for q in store.bank.prefix(60) { store.record(q, correct: false, now: noon) }
        XCTAssertEqual(store.stageTallies[.new], HitTally(right: 0, total: 60))
        XCTAssertEqual(store.readiness.answers, 60)
        XCTAssertLessThanOrEqual(store.readiness.high, before.high)
    }

    func testDailyPlan() {
        let p = DailyPlan.today(newLeft: 400, due: 12, daysLeft: 23)
        XCTAssertEqual(p.fresh, 20)
        XCTAssertEqual(p.review, 12)
        XCTAssertEqual(DailyPlan.today(newLeft: 400, due: 50, daysLeft: 2).fresh, 0)
        // Kurz vor der Prüfung nie „Heute frei“, solange Fragen ungesehen sind; am Prüfungstag nichts Neues.
        for d in 1...3 { XCTAssertEqual(DailyPlan.today(newLeft: 253, due: 0, daysLeft: d), DailyPlan.Leg(fresh: 20, review: 0)) }
        XCTAssertEqual(DailyPlan.today(newLeft: 253, due: 12, daysLeft: 2), DailyPlan.Leg(fresh: 8, review: 12))
        XCTAssertEqual(DailyPlan.today(newLeft: 253, due: 0, daysLeft: 0).total, 0)
        XCTAssertEqual(DailyPlan.today(newLeft: 5, due: 0, daysLeft: nil).fresh, 5)
        XCTAssertEqual(DailyPlan.today(newLeft: 0, due: 0, daysLeft: 10).total, 0)
        let capped = DailyPlan.today(newLeft: 400, due: 12, daysLeft: 23).capped(to: 15)
        XCTAssertEqual(capped, DailyPlan.Leg(fresh: 3, review: 12))
    }

    /// Der Satz „alle Fragen kommen dran“ steht nur da, wenn es stimmt.
    func testPlanForecastIsHonest() {
        XCTAssertEqual(DailyPlan.unseenAtExam(newLeft: 253, due: 0, daysLeft: 60, limit: nil), 0)
        XCTAssertGreaterThan(DailyPlan.unseenAtExam(newLeft: 253, due: 0, daysLeft: 14, limit: 15), 100)
        XCTAssertEqual(DailyPlan.unseenAtExam(newLeft: 253, due: 0, daysLeft: 0, limit: nil), 253)
        XCTAssertGreaterThanOrEqual(DailyPlan.unseenAtExam(newLeft: 253, due: 0, daysLeft: 14, limit: 15),
                                    DailyPlan.unseenAtExam(newLeft: 253, due: 0, daysLeft: 14, limit: nil))
    }

    // MARK: Etappe und Gratis-Grenze

    /// Heute: „noch N Fragen“ sinkt mit jeder Antwort der Etappe, andere Runden zählen nicht.
    @MainActor func testLegProgress() {
        let store = LearningStore(bank: bank("de"), url: nil)
        let start = store.legProgress(now: noon)
        XCTAssertEqual(start.done, 0)
        XCTAssertGreaterThan(start.total, 0)
        let qs = store.todayQuestions(now: noon)
        XCTAssertEqual(qs.count, start.total)
        store.record(qs[0], correct: true, now: noon)
        XCTAssertEqual(store.legProgress(now: noon).done, 0)
        store.record(qs[1], correct: false, leg: true, now: noon)
        store.record(qs[2], correct: true, leg: true, now: noon)
        XCTAssertEqual(store.legProgress(now: noon).done, 2)
        store.finishLeg(now: noon)
        XCTAssertFalse(store.isLegDone(now: noon), "Erst fertig, wenn alle Fragen beantwortet sind")
    }

    /// Wer nach der letzten Antwort schließt, statt „Abschließen“ zu tippen, hat die Etappe trotzdem geschafft (auch nach Neustart).
    @MainActor func testLegCountsWithoutFinishButton() {
        let url = tempURL()
        defer { try? FileManager.default.removeItem(at: url) }
        let store = LearningStore(bank: bank("de"), url: url)
        for q in store.todayQuestions(now: noon) { store.record(q, correct: true, leg: true, now: noon) }
        XCTAssertTrue(store.isLegDone(now: noon))
        XCTAssertEqual(LearningStore(bank: bank("de"), url: url).streak(now: noon), 1)
    }

    /// Eine Etappe über Mitternacht zählt für den Tag, an dem sie begann; der neue Tag hat seine eigene.
    @MainActor func testLegAcrossMidnight() {
        let store = LearningStore(bank: bank("de"), url: nil)
        let midnight = Calendar.current.startOfDay(for: day(1))
        let started = midnight.addingTimeInterval(-600), after = midnight.addingTimeInterval(600)
        let qs = store.todayQuestions(now: started)
        for (i, q) in qs.enumerated() { store.record(q, correct: true, leg: true, started: started, now: i < 3 ? started : after) }
        XCTAssertTrue(store.isLegDone(now: started))
        XCTAssertFalse(store.isLegDone(now: after))
        XCTAssertEqual(store.legProgress(now: after).done, 0)
        XCTAssertGreaterThan(store.legProgress(now: after).total, 0)
    }

    /// Eine Prüfung von 23:50 bis nach Mitternacht verbraucht nicht die Gratis-Prüfung des neuen Tages.
    @MainActor func testExamCountsForItsStart() {
        let store = LearningStore(bank: bank("de"), url: nil)
        let midnight = Calendar.current.startOfDay(for: day(1))
        let draft = store.startExam(now: midnight.addingTimeInterval(-600))
        store.submitExam(draft, now: midnight.addingTimeInterval(900))
        XCTAssertEqual(store.examsToday(now: midnight.addingTimeInterval(1000)), 0)
        XCTAssertEqual(store.examsToday(now: noon), 1)
    }

    @MainActor func testFreeLimitIsEnforced() {
        let store = LearningStore(bank: bank("de"), url: nil)
        store.setAccess(false, now: noon)
        XCTAssertEqual(store.round(store.bank, now: noon).count, FreeLimits.legQuestions)
        for q in store.bank.prefix(10) { store.record(q, correct: true, now: noon) }
        XCTAssertEqual(store.practiceLeft(now: noon), 5)
        XCTAssertLessThanOrEqual(store.todayPlan(now: noon).total, 5)
        for q in store.bank.dropFirst(10).prefix(5) { store.record(q, correct: true, now: noon) }
        XCTAssertTrue(store.round(store.bank, now: noon).isEmpty)
        // Am nächsten Tag wieder frei, mit Vollversion ohne Grenze.
        XCTAssertEqual(store.practiceLeft(now: day(1)), FreeLimits.legQuestions)
        store.setAccess(true, now: noon)
        XCTAssertNil(store.practiceLeft(now: noon))
        XCTAssertEqual(store.round(store.bank, now: noon).count, store.bank.count)
    }

    /// Gratis endet die Etappe an der Grenze und gilt als geschafft; nach dem Kauf wächst sie auf den vollen Umfang.
    @MainActor func testLegGrowsAfterPurchase() {
        let store = LearningStore(bank: bank("de"), url: nil)
        store.setExamDate(day(12))
        store.setAccess(false, now: noon)
        let qs = store.todayQuestions(now: noon)
        XCTAssertEqual(qs.count, 15)
        for q in qs { store.record(q, correct: true, leg: true, now: noon) }
        store.finishLeg(now: noon)
        XCTAssertTrue(store.isLegDone(now: noon))
        XCTAssertEqual(store.streak(now: noon), 1)
        store.setAccess(true, now: noon)
        // 12 Tage bis zur Prüfung, davon 9 mit neuen Fragen: alle Fragen auf 9 Tage verteilt (266 Fragen: 30), nicht zusätzlich zu den 15.
        XCTAssertEqual(store.legProgress(now: noon).total, Int((Double(store.bank.count) / 9).rounded(.up)))
        XCTAssertFalse(store.todayQuestions(now: noon).isEmpty)
    }

    /// Etappe begonnen, dann die Gratis-Grenze mit Themenfragen aufgebraucht: Mehr geht heute nicht, also zählt der Tag für die Serie.
    @MainActor func testStartedLegIsDoneWhenOtherRoundsUseUpTheLimit() {
        let store = LearningStore(bank: bank("de"), url: nil)
        store.setAccess(false, now: noon)
        for q in store.todayQuestions(now: noon).prefix(7) { store.record(q, correct: true, leg: true, now: noon) }
        XCTAssertFalse(store.isLegDone(now: noon))
        for q in store.bank.suffix(7) { store.record(q, correct: true, now: noon) }
        XCTAssertFalse(store.isLegDone(now: noon), "Eine Frage ist noch frei")
        for q in store.bank.suffix(1) { store.record(q, correct: true, now: noon) }
        XCTAssertEqual(store.practiceLeft(now: noon), 0)
        XCTAssertTrue(store.isLegDone(now: noon))
        XCTAssertEqual(store.streak(now: noon), 1)
    }

    /// Die Etappen-Nummer: rückt mit jeder Antwort vor und nach der Etappe auf den nächsten Tag.
    @MainActor func testRoadMovesForward() {
        let store = LearningStore(bank: bank("de"), url: nil)
        store.setExamDate(day(10))
        let start = store.road(now: noon)
        XCTAssertEqual(start.stage, 1)
        XCTAssertEqual(start.total, 10)
        XCTAssertEqual(start.progress, 0)
        let qs = store.todayQuestions(now: noon)
        store.record(qs[0], correct: true, leg: true, now: noon)
        let mid = store.road(now: noon).progress
        XCTAssertGreaterThan(mid, 0)
        for q in qs.dropFirst() { store.record(q, correct: true, leg: true, now: noon) }
        store.finishLeg(now: noon)
        let end = store.road(now: noon)
        XCTAssertGreaterThan(end.progress, mid)
        XCTAssertEqual(end.progress, 0.1, accuracy: 0.0001)
        XCTAssertEqual(store.road(now: day(1)).stage, 2)
    }

    /// Auf jeder Straße fährt das Auto mit jeder Antwort weiter, steht vor der ersten Markierung noch auf dem Bild und hat die
    /// Ziellinie immer vor sich.
    @MainActor func testCarFollowsAnswersOnEveryRoad() {
        for (i, form) in (RoadForm.all + [RoadForm.large]).enumerated() {
            for marks in [1, 10, 15, 40] {
                var last = -CGFloat.infinity
                for done in 0...marks {
                    let s = RoadView.carPosition(form: form, marks: marks, done: Double(done))
                    XCTAssertGreaterThan(s, last, "Straße \(i)")
                    last = s
                }
                let step = form.track.length * (form.last - form.first) / CGFloat(marks)
                XCTAssertLessThan(last, form.track.length * form.last + step * RoadView.finishGap)
                XCTAssertEqual(RoadView.carPosition(form: form, marks: marks, done: 99), last, "Nie über die letzte Markierung hinaus")
            }
            let start = form.track.point(RoadView.carPosition(form: form, marks: 15, done: 0))
            let finish = form.track.point(form.track.length * form.last + form.track.length * (form.last - form.first) / 15 * RoadView.finishGap)
            for p in [start, finish] {
                XCTAssertTrue((12...RoadForm.designWidth - 12).contains(p.x) && (0...form.height).contains(p.y), "Straße \(i): \(p)")
            }
        }
        XCTAssertNotEqual(RoadForm.of(stage: 1), RoadForm.of(stage: 2))
        XCTAssertEqual(RoadForm.of(stage: 1), RoadForm.of(stage: 1 + RoadForm.all.count))
    }

    /// „12 von 15 richtig“ zählt die ganze Etappe, auch wenn sie in zwei Runden gefahren wurde.
    @MainActor func testLegScoreCountsWholeLeg() {
        let store = LearningStore(bank: bank("de"), url: nil)
        XCTAssertNil(store.legScore(now: noon))
        let qs = store.todayQuestions(now: noon)
        for (i, q) in qs.enumerated() { store.record(q, correct: i > 1, leg: true, now: noon) }
        store.record(store.bank[0], correct: true, now: noon)
        XCTAssertEqual(store.legScore(now: noon)?.right, qs.count - 2)
        XCTAssertEqual(store.legScore(now: noon)?.count, qs.count)
        XCTAssertNil(store.legScore(now: day(1)))
    }

    /// Tage-Bild: geschaffte Tage, heute, verpasste und der Prüfungstag an der richtigen Stelle.
    @MainActor func testDayGrid() throws {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = Calendar.current.timeZone
        // 15.01.2027 ist ein Freitag.
        let weeks = DayGrid.weeks(done: [day(-2), day(-1)], today: noon, exam: day(10), calendar: cal)
        XCTAssertEqual(weeks.count, 3)
        XCTAssertEqual(weeks[0].days, [nil, nil, .done, .done, .today, .open, .open])
        XCTAssertEqual(weeks[2].days, [.exam, nil, nil, nil, nil, nil, nil])
        let missed = DayGrid.weeks(done: [day(-3), day(-1)], today: noon, exam: day(3), calendar: cal)
        XCTAssertEqual(missed[0].days[2], .missed)
        // Ohne Termin vier Wochen, vergangener Termin zählt wie keiner, nie mehr als acht Spalten.
        XCTAssertEqual(DayGrid.weeks(done: [], today: noon, exam: nil, calendar: cal).count, 5)
        XCTAssertEqual(DayGrid.weeks(done: [], today: noon, exam: day(-5), calendar: cal).count, 5)
        XCTAssertFalse(DayGrid.weeks(done: [], today: noon, exam: day(-5), calendar: cal).flatMap(\.days).contains(.exam))
        XCTAssertEqual(DayGrid.weeks(done: [day(-30)], today: noon, exam: day(200), calendar: cal).count, DayGrid.maxWeeks)
        XCTAssertEqual(DayGrid.weeks(done: [day(-30)], today: noon, exam: day(200), calendar: cal)[0].days[4], .today)
    }

    /// Reicht das Bild in den nächsten Monat, steht dessen Name da, auch wenn er schon in der zweiten Woche beginnt.
    @MainActor func testDayGridNamesEveryMonth() throws {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = Calendar.current.timeZone
        let christmas = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 25, hour: 12)))
        let weeks = DayGrid.weeks(done: [], today: christmas, exam: day(14, from: christmas), calendar: cal)
        let list = DayGrid.monthColumns(weeks, calendar: cal)
        // Die Woche vom 28. Dezember bis 3. Januar beginnt noch im Dezember: „Jan“ steht erst unter der Woche ab 4. Januar.
        XCTAssertEqual(list.map { $0.column }, [0, 2])
        XCTAssertEqual(list.map { cal.component(.month, from: $0.date) }, [12, 1])
        // Endet das Bild mit dieser Woche, bekommt der Januar trotzdem seinen Namen.
        let short = DayGrid.monthColumns(DayGrid.weeks(done: [], today: christmas, exam: day(8, from: christmas), calendar: cal), calendar: cal)
        XCTAssertEqual(short.map { $0.column }, [0, 1])
        XCTAssertEqual(short.map { cal.component(.month, from: $0.date) }, [12, 1])
        XCTAssertTrue(DayGrid.needsShortMonths([0, 1]))
        XCTAssertFalse(DayGrid.needsShortMonths([0, 4]))
        XCTAssertTrue(DayGrid.needsShortMonths([0, 3, 7]))
    }

    /// Trennstellen ändern nur den Umbruch, nie den Text.
    func testSoftHyphensKeepText() {
        for q in bank("de") {
            for a in q.answers {
                XCTAssertEqual(Hyphens.soft(a.text, language: "de").replacingOccurrences(of: "\u{00AD}", with: ""), a.text)
            }
        }
        XCTAssertEqual(Hyphens.soft("Bei Rot", language: "de"), "Bei Rot")
    }

    @MainActor func testWelcomeOnlyOnce() {
        XCTAssertTrue(WelcomeView.isNeeded(seen: false, shotStage: nil))
        XCTAssertFalse(WelcomeView.isNeeded(seen: true, shotStage: nil))
        XCTAssertFalse(WelcomeView.isNeeded(seen: false, shotStage: "2"))
        XCTAssertTrue(WelcomeView.isNeeded(seen: false, shotStage: "0"))
    }

    @MainActor func testExamDay() {
        let store = LearningStore(bank: bank("de"), url: nil)
        XCTAssertEqual(store.examDay(now: noon), .none)
        store.setExamDate(day(3), rough: true)
        XCTAssertEqual(store.examDay(now: noon), .ahead(3))
        XCTAssertEqual(store.data.examDateIsRough, true)
        store.setExamDate(noon)
        XCTAssertEqual(store.examDay(now: noon), .today)
        XCTAssertNil(store.data.examDateIsRough)
        store.setExamDate(day(-2))
        XCTAssertEqual(store.examDay(now: noon), .past)
        XCTAssertNil(store.planningDays(now: noon))
        XCTAssertGreaterThan(store.todayPlan(now: noon).total, 0)
    }

    func testQuestionnaireSetsDateAndKind() {
        XCTAssertEqual(AppRecipe.examDate(OnboardingAnswers(values: ["when": "2w"]), now: noon), day(14))
        XCTAssertNil(AppRecipe.examDate(OnboardingAnswers(values: ["when": "none"]), now: noon))
        XCTAssertEqual(AppRecipe.examKind(OnboardingAnswers(values: ["kind": "first"])), .first)
        XCTAssertEqual(AppRecipe.examKind(OnboardingAnswers(values: ["kind": "extension"])), .extended)
    }

    // MARK: Speichern

    @MainActor func testDeleteAllRemovesEverything() {
        let url = tempURL()
        let store = LearningStore(bank: bank("de"), url: url)
        store.record(store.bank[0], correct: true, now: noon)
        store.setReminder(minutes: 600)
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
        store.deleteAll()
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
        XCTAssertEqual(LearningStore(bank: bank("de"), url: url).data, LearningData())
    }

    /// Lässt sich die Datei nicht entfernen, bleibt der Lernstand, und die App erfährt es.
    @MainActor func testFailedDeleteIsReportedAndKeepsProgress() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer {
            try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: folder.path)
            try? FileManager.default.removeItem(at: folder)
        }
        let store = LearningStore(bank: bank("de"), url: folder.appendingPathComponent("stand.json"))
        store.setReminder(minutes: 600)
        try FileManager.default.setAttributes([.posixPermissions: 0o555], ofItemAtPath: folder.path)
        XCTAssertFalse(store.deleteAll())
        XCTAssertEqual(store.data.reminderMinutes, 600)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: folder.path)
        XCTAssertTrue(store.deleteAll())
        XCTAssertEqual(store.data, LearningData())
    }

    @MainActor func testDamagedFileIsKept() throws {
        let url = tempURL()
        try Data("kaputt".utf8).write(to: url)
        let store = LearningStore(bank: bank("de"), url: url)
        XCTAssertTrue(store.wasDamaged)
        XCTAssertEqual(try Data(contentsOf: LearningStore.damagedURL(for: url)), Data("kaputt".utf8))
        store.deleteAll()
        XCTAssertFalse(FileManager.default.fileExists(atPath: LearningStore.damagedURL(for: url).path))
    }

    /// Beim Start gesperrt, danach lesbar, aber beschädigt: Auch dann bleibt eine Kopie, und nichts wird überschrieben.
    @MainActor func testLockedFileIsNotOverwritten() throws {
        let url = tempURL()
        let copy = LearningStore.damagedURL(for: url)
        defer { for u in [url, copy] { try? FileManager.default.removeItem(at: u) } }
        // Ein Ordner an der Stelle der Datei: vorhanden, aber nicht lesbar.
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        let store = LearningStore(bank: bank("de"), url: url)
        XCTAssertFalse(store.wasDamaged)
        store.setReminder(minutes: 600)
        XCTAssertTrue(store.saveFailed)
        try FileManager.default.removeItem(at: url)
        try Data("kaputt".utf8).write(to: url)
        store.loadIfLocked()
        XCTAssertTrue(store.wasDamaged)
        XCTAssertFalse(store.saveFailed)
        store.setReminder(minutes: 660)
        XCTAssertEqual(try Data(contentsOf: copy), Data("kaputt".utf8))
        XCTAssertEqual(LearningStore(bank: bank("de"), url: url).data.reminderMinutes, 660)
    }

    /// Lernstände der ersten Fassung (ohne die neuen Felder) laden weiter.
    @MainActor func testOldDataStillLoads() throws {
        let url = tempURL()
        defer { try? FileManager.default.removeItem(at: url) }
        let old = """
        {"cards":{"g01":{"stage":2,"streak":0,"due":0,"right":1,"wrong":0,"flagged":true}},"doneDays":[],"signPhotosUsed":1,
        "exams":[{"id":"7C2B8A44-0D5C-4C3E-9A63-6A5E9B0C1D2E","date":790000000,"errorPoints":4,"passed":true,"byTopic":{"signs":4}}]}
        """
        try Data(old.utf8).write(to: url)
        let store = LearningStore(bank: bank("de"), url: url)
        XCTAssertFalse(store.wasDamaged)
        XCTAssertEqual(store.state("g01").stage, .almost)
        XCTAssertEqual(store.data.exams.first?.errorPoints, 4)
        XCTAssertNil(store.data.exams.first?.questionIDs)
    }

    /// Alle Bildschirmfotos zeigen dieselben Zahlen, und Lernkasten, Etappe und Verlauf passen zusammen.
    @MainActor func testDemoIsConsistent() {
        let store = LearningStore(bank: bank("de"), url: nil)
        store.practiceLimit = FreeLimits.legQuestions
        store.seedDemo(now: noon)
        XCTAssertEqual(store.counts, [.shaky: 9, .new: 131, .almost: 84, .solid: 42])
        XCTAssertEqual(store.counts(topic: .priority)[.shaky], 3)
        XCTAssertEqual(store.mostShaky, .priority)
        XCTAssertEqual(store.data.exams.map(\.errorPoints), [19, 14, 9])
        XCTAssertEqual(store.data.exams.map(\.passed), [false, false, true])
        for e in store.data.exams { XCTAssertEqual(Set(e.questionIDs ?? []).count, 30) }
        XCTAssertEqual(store.data.doneDays.count, 11)
        XCTAssertEqual(store.streak(now: noon), 8)
        XCTAssertEqual(store.road(now: noon).stage, 12)
        XCTAssertEqual(store.examDay(now: noon), .ahead(38))
        XCTAssertEqual(store.legProgress(now: noon).done, 7)
        XCTAssertEqual(store.legProgress(now: noon).total, 15)
        XCTAssertEqual(store.todayQuestions(now: noon).count, 8)
        XCTAssertEqual(Readiness.level(low: store.readiness.low, high: store.readiness.high), .unsure)
        store.seedLegDone(now: noon)
        XCTAssertTrue(store.isLegDone(now: noon))
        XCTAssertEqual(store.legScore(now: noon)?.right, 13)
        XCTAssertEqual(store.streak(now: noon), 9)
        XCTAssertEqual(store.road(now: noon).stage, 12)
    }

    /// Beispieldaten ersetzen den Lernstand ganz, sie mischen sich nie mit echten Antworten.
    @MainActor func testSeedsReplaceEverything() {
        let store = LearningStore(bank: bank("de"), url: nil)
        for q in store.bank { store.record(q, correct: true, now: noon) }
        store.seedDemo(now: noon)
        XCTAssertEqual(store.data.cards.count, 135)
        store.seedNext(now: noon)
        XCTAssertEqual(store.road(now: noon).stage, 13)
        XCTAssertEqual(store.examDay(now: noon), .ahead(37))
        XCTAssertEqual(store.data.exams.count, 3)
        store.seedStart(now: noon)
        XCTAssertTrue(store.data.cards.isEmpty && store.data.exams.isEmpty)
        XCTAssertEqual(store.road(now: noon).stage, 1)
        XCTAssertEqual(store.legProgress(now: noon).total, 10)
        store.seedDemo(now: noon)
        store.seedPlan(now: noon)
        XCTAssertTrue(store.data.cards.isEmpty)
    }

    // MARK: Schilder

    @MainActor func testSignCatalogIsDrawn() {
        let de = SignCatalog.load(language: "de"), en = SignCatalog.load(language: "en")
        XCTAssertGreaterThanOrEqual(de.count, 50)
        XCTAssertEqual(de.map(\.number), en.map(\.number))
        XCTAssertEqual(Set(de.map(\.number)).count, de.count)
        XCTAssertEqual(Set(de.map(\.number)), SignView.drawn)
        XCTAssertEqual(Set(de.map(\.group)), Set(SignInfo.Group.allCases))
        XCTAssertTrue((de + en).allSatisfy { !$0.name.isEmpty && !$0.meaning.isEmpty })
        // Jedes Schild einer Frage steht auch in der Übersicht.
        XCTAssertTrue(Set(bank("de").compactMap(\.sign)).isSubset(of: SignView.drawn))
    }

    /// Ein falscher Symbol-Name bliebe in der Zeichnung einfach leer.
    func testSignSymbolsExist() {
        for s in SignSymbol.allCases { XCTAssertNotNil(UIImage(systemName: s.rawValue), s.rawValue) }
    }

    /// Nur ein erkanntes Schild verbraucht ein Gratis-Foto.
    func testOnlyRecognizedSignCounts() {
        let sign = SignResult.Sign(number: "205", name: "n", category: "priority", meaning: "m", what_to_do: "w", certainty: "high")
        XCTAssertTrue(SignResult(found: "sign", signs: [sign], country_hint: "DE", confidence: 1, note: "").countsAsScan)
        XCTAssertFalse(SignResult(found: "none", signs: [], country_hint: "DE", confidence: 1, note: "").countsAsScan)
    }

    /// Ohne erreichbaren Dienst gibt es einen Fehler, nie ein erfundenes Schild.
    @MainActor func testNoInventedSign() {
        XCTAssertNil(AppRecipe.services().analysis.demoResult)
    }

    @MainActor func testQuestionsShowTheirJunction() {
        let scenes = Set(bank("de").compactMap(\.scene))
        XCTAssertEqual(scenes, Set(JunctionScene.allCases))
        for s in JunctionScene.allCases {
            XCTAssertTrue(JunctionView.cars(s).contains { $0.car == .own }, s.rawValue)
            XCTAssertEqual(Set(JunctionView.cars(s).map { $0.car }), Set(JunctionView.order(s, sign: nil).keys), s.rawValue)
        }
    }

    /// § 8 und § 9 StVO: rechts vor links, Linksabbieger warten auf den Gegenverkehr. Bei p35 kommt für Blau das graue Auto von rechts.
    @MainActor func testJunctionOrder() throws {
        XCTAssertEqual(JunctionView.order(.rightAndOncoming, sign: nil), [.oncoming: 1, .fromRight: 2, .own: 3])
        XCTAssertEqual(JunctionView.order(.right, sign: nil), [.fromRight: 1, .own: 2])
        XCTAssertEqual(JunctionView.order(.right, sign: "306"), [.own: 1, .fromRight: 2])
        XCTAssertEqual(JunctionView.order(.left, sign: nil), [.own: 1, .fromLeft: 2])
        XCTAssertEqual(JunctionView.order(.oncomingLeft, sign: nil), [.oncoming: 1, .own: 2])
        // Die gezeichnete Reihenfolge widerspricht keiner Frage: Wer selbst warten muss, steht nie auf Platz 1.
        for lang in ["de", "en"] {
            let p35 = try XCTUnwrap(bank(lang).first { $0.id == "p35" })
            XCTAssertEqual(p35.scene, .rightAndOncoming)
            XCTAssertEqual(p35.answers.map(\.correct), [true, true, false])
            let blueFirst = lang == "de" ? "Blau zuerst" : "blue goes first"
            XCTAssertFalse(([p35.explanation] + p35.answers.compactMap(\.why)).joined(separator: " ").contains(blueFirst), lang)
        }
    }

    /// Auflösung: Je Auto ein Satz, in der gefahrenen Reihenfolge, auch bei gemischten Antworten. Andere Kreuzungen behalten ihre Antworten.
    @MainActor func testReasonsBelongToTheirCar() throws {
        for lang in ["de", "en"] {
            let p35 = try XCTUnwrap(bank(lang).first { $0.id == "p35" })
            for origins in [[0, 1, 2], [2, 1, 0], [1, 2, 0]] {
                let q = p35.ordered(by: origins)
                let reasons = try XCTUnwrap(JunctionView.reasons(q), lang)
                XCTAssertEqual(reasons.map { $0.car }, [.oncoming, .fromRight], lang)
                XCTAssertEqual(reasons.map { q.answers[$0.answer].origin }, [1, 0], lang)
            }
            for q in bank(lang) where q.id != "p35" { XCTAssertNil(JunctionView.reasons(q), q.id) }
        }
    }

    /// Neben der Kreuzung steht je Auto nur ein kurzer Satz; die ganze Regel mit beiden Fundstellen bleibt dahinter.
    func testJunctionReasonsStayShort() throws {
        for lang in ["de", "en"] {
            let p35 = try XCTUnwrap(bank(lang).first { $0.id == "p35" })
            for answer in p35.answers { XCTAssertLessThanOrEqual((answer.why ?? "").count, 28, lang) }
            XCTAssertTrue(p35.explanation.contains("StVO § 8"), lang)
            XCTAssertTrue(p35.explanation.contains("StVO § 9"), lang)
        }
    }

    /// Solange der erste Satz der Erklärung nicht ganz zu sehen ist, sagt eine Zeile am Fuß, dass sie folgt.
    func testHintWhileTheRuleIsBelow() {
        XCTAssertTrue(RuleSight.isBelow(end: 640, page: 514))
        XCTAssertTrue(RuleSight.isBelow(end: 520, page: 514), "angeschnitten zählt als verdeckt")
        XCTAssertFalse(RuleSight.isBelow(end: 480, page: 514))
        XCTAssertFalse(RuleSight.isBelow(end: 0, page: 514), "noch nicht gemessen")
    }

    /// Auf dem iPhone SE in zwei Zeilen: jede Begründung der Handy-Frage.
    func testPhoneReasonsFitTwoLines() throws {
        let regular = try XCTUnwrap(UIFont(name: "NataSans-Regular", size: 15))
        let q = try XCTUnwrap(bank("de").first { $0.id == "v08" })
        XCTAssertTrue(q.explanation.contains("§"))
        for answer in q.answers {
            let text: String = answer.why ?? ""
            let width: CGFloat = (text as NSString).size(withAttributes: [.font: regular]).width
            XCTAssertLessThan(width, 2 * 287 * 0.94, text)
        }
    }

    /// Die Kreuzung der Auflösung nutzt den Platz großer iPhones und lässt auf dem kleinen Raum für die Sätze darunter.
    @MainActor func testSolvedJunctionFitsThePage() {
        XCTAssertEqual(JunctionView.solvedHeight(page: 460), 210)
        XCTAssertEqual(JunctionView.solvedHeight(page: 517), 210, "iPhone SE")
        XCTAssertEqual(JunctionView.solvedHeight(page: 700), 300)
        for page in stride(from: CGFloat(300), through: 1200, by: 50) {
            XCTAssertTrue((210...300).contains(JunctionView.solvedHeight(page: page)))
        }
    }

    /// Namen stehen allein am Auto: in jeder Sprache da und groß geschrieben.
    @MainActor func testCarsHaveNames() {
        inEveryLanguage { code in
            for car in [JunctionView.Car.own, .oncoming, .fromRight, .fromLeft] {
                let label = JunctionView.label(car)
                XCTAssertFalse(label.hasPrefix("scene."), code)
                XCTAssertEqual(String(label.prefix(1)), label.prefix(1).uppercased(), code)
            }
            // Die Überschrift ist wortgleich, nur der letzte Teil bleibt zusammen.
            for scene in JunctionScene.allCases {
                let heading = JunctionView.heading(scene, sign: nil)
                XCTAssertEqual(heading.replacingOccurrences(of: "\u{00A0}", with: " "),
                               JunctionView.orderText(scene, sign: nil).replacingOccurrences(of: "\u{00A0}", with: " "), code)
            }
            if code == "de" { XCTAssertEqual(JunctionView.heading(.rightAndOncoming, sign: nil), "Erst Grau, dann Blau, dann\u{00A0}Sie.") }
        }
    }

    /// § 19 Abs. 1 StVO: Vor und auf dem Bahnübergang dürfen Kraftfahrzeuge nicht überholt werden.
    func testNoOvertakingAtLevelCrossing() throws {
        for lang in ["de", "en"] {
            let q = try XCTUnwrap(bank(lang).first { $0.id == "g06" })
            XCTAssertEqual(q.sign, "201")
            XCTAssertEqual(q.topic, .signs)
            let answer = try XCTUnwrap(q.answers.first { $0.text.contains(lang == "de" ? "überholen" : "overtake") })
            XCTAssertTrue(answer.correct)
            XCTAssertTrue((answer.why ?? "").contains("19"), lang)
        }
    }

    @MainActor func testAnswerStates() {
        XCTAssertEqual(AnswerRow.outcome(chosen: true, correct: true), .right)
        XCTAssertEqual(AnswerRow.outcome(chosen: false, correct: true), .missed)
        XCTAssertEqual(AnswerRow.outcome(chosen: true, correct: false), .wrong)
        XCTAssertEqual(AnswerRow.outcome(chosen: false, correct: false), .neutral)
    }

    // MARK: Erinnerung und Sprachen

    /// „Aktiv“ nur, wenn erlaubt und wirklich vorgemerkt.
    @MainActor func testReminderStatusIsHonest() {
        XCTAssertEqual(StageReminder.status(wanted: nil, authorized: true, scheduled: true), .off)
        XCTAssertEqual(StageReminder.status(wanted: 1080, authorized: true, scheduled: true), .active)
        XCTAssertEqual(StageReminder.status(wanted: 1080, authorized: false, scheduled: true), .blocked)
        XCTAssertEqual(StageReminder.status(wanted: 1080, authorized: true, scheduled: false), .blocked)
        XCTAssertEqual(ProfileView.minutes(ProfileView.time(7 * 60 + 25)), 445)
    }

    /// Keine Erinnerung nach geschaffter Etappe, keine ab dem Prüfungstag, keine in der Vergangenheit.
    func testReminderDays() {
        let at18 = StageReminder.dates(minutes: 18 * 60, examDate: nil, doneToday: false, now: noon)
        XCTAssertEqual(at18.count, StageReminder.daysAhead)
        XCTAssertTrue(Calendar.current.isDate(at18[0], inSameDayAs: noon))
        let done = StageReminder.dates(minutes: 18 * 60, examDate: nil, doneToday: true, now: noon)
        XCTAssertTrue(Calendar.current.isDate(done[0], inSameDayAs: day(1)))
        let early = StageReminder.dates(minutes: 9 * 60, examDate: nil, doneToday: false, now: noon)
        XCTAssertTrue(Calendar.current.isDate(early[0], inSameDayAs: day(1)))
        XCTAssertEqual(StageReminder.dates(minutes: 18 * 60, examDate: day(3), doneToday: false, now: noon).count, 3)
        XCTAssertTrue(StageReminder.dates(minutes: 18 * 60, examDate: noon, doneToday: false, now: noon).isEmpty)
        XCTAssertEqual(Set(StageReminder.ids).count, StageReminder.daysAhead + 1)
    }

    /// Lange Schildnamen haben Trennstellen, der Name selbst bleibt gleich.
    func testSignNamesCanBreak() {
        let soft = "\u{00AD}"
        for s in SignCatalog.load(language: "de") {
            let h = SignCatalog.hyphenated(s.name)
            XCTAssertEqual(h.replacingOccurrences(of: soft, with: ""), s.name)
            for word in h.components(separatedBy: CharacterSet(charactersIn: " -\u{00AD}")) { XCTAssertLessThanOrEqual(word.count, 12, s.name) }
        }
    }

    func testContentLanguage() {
        XCTAssertEqual(ContentLang.resolve(choice: "", app: "de"), "de")
        XCTAssertEqual(ContentLang.resolve(choice: "", app: "en"), "en")
        XCTAssertEqual(ContentLang.resolve(choice: "", app: "pl"), "de")
        XCTAssertEqual(ContentLang.resolve(choice: "en", app: "pl"), "en")
    }

    func testCountOneUsesSingularInEveryLanguage() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        for lang in AppLang.codes {
            UserDefaults.standard.set(lang, forKey: AppLang.key)
            XCTAssertEqual(T("topics.flagged", 1), String(format: T("topics.flagged.one"), 1), lang)
            if lang != "pl" { XCTAssertNotEqual(T("topics.flagged", 1), String(format: T("topics.flagged"), 1), lang) }
            XCTAssertEqual(T("topics.flagged", 2), String(format: T("topics.flagged"), 2), lang)
            XCTAssertFalse(T("today.days", 1).contains(".one"), lang)
        }
        UserDefaults.standard.set("en", forKey: AppLang.key)
        let day = Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: 31))!
        XCTAssertEqual(day.formatted(.dateTime.day(.twoDigits).month(.twoDigits).locale(AppLang.locale)), "31/01")
    }

    /// Kern-Texte (Bezahlseite, Fehler) kommen in der gewählten App-Sprache, mit dem Wortlaut der App.
    func testKernTextsFollowAppLanguage() {
        var seen: Set<String> = []
        for lang in AppLang.codes {
            let t = KernTexts.all(language: lang)
            XCTAssertGreaterThan(t.count, 100, lang)
            XCTAssertNotNil(t["error.offline"], lang)
            seen.insert(t["plan.lifetime"] ?? "")
        }
        XCTAssertEqual(seen.count, AppLang.codes.count)
        let de = KernTexts.all(language: "de")
        XCTAssertEqual(de["plan.lifetime"], "Bis zur Prüfung")
        XCTAssertFalse((de["error.offline"] ?? "").contains("Prüfe "))
    }

    // MARK: Begründungen, Tagesziel, Schild des Tages

    /// Nach dem Prüfen steht unter jeder Antwort ein Satz, in beiden Fragensprachen.
    func testEveryAnswerHasReason() {
        for lang in ["de", "en"] {
            let list = bank(lang)
            XCTAssertFalse(list.isEmpty)
            for q in list { for a in q.answers { XCTAssertFalse((a.why ?? "").isEmpty, "\(lang) \(q.id)") } }
        }
    }

    func testDailyGoal() {
        XCTAssertEqual(DailyPlan.today(newLeft: 400, due: 12, daysLeft: 23, goal: 25), DailyPlan.Leg(fresh: 13, review: 12))
        XCTAssertEqual(DailyPlan.today(newLeft: 400, due: 50, daysLeft: 23, goal: 25), DailyPlan.Leg(fresh: 0, review: 25))
        XCTAssertEqual(DailyPlan.today(newLeft: 253, due: 0, daysLeft: 0, goal: 25).total, 0)
    }

    /// Mehr am Tag heißt nie weniger bis zur Prüfung, und die Gratis-Grenze gilt auch mit eigenem Ziel.
    @MainActor func testGoalChangesPlan() {
        let store = LearningStore(bank: bank("de"), url: nil)
        store.seedPlan(now: noon)
        let few = store.seenAtExam(perDay: 15, now: noon), many = store.seenAtExam(perDay: 40, now: noon)
        XCTAssertEqual(few, 75, "15 am Tag, 14 Tage: 5 neue und 10 Wiederholungen im Schnitt")
        XCTAssertGreaterThan(many, few)
        XCTAssertLessThanOrEqual(many, store.bank.count)
        store.setDailyGoal(25)
        XCTAssertEqual(store.todayQuestions(now: noon).count, 25)
        store.practiceLimit = 15
        XCTAssertEqual(store.todayQuestions(now: noon).count, 15)
        store.setDailyGoal(nil)
        XCTAssertNil(store.data.dailyGoal)
    }

    /// Nacheinander kommt jedes Zeichen dran, bevor sich eines wiederholt.
    @MainActor func testSignOfTheDayWalksThroughCatalog() {
        let count = SignCatalog.load(language: "de").count
        let seen = Set((0..<count).compactMap { SignCatalog.ofTheDay(language: "de", now: day($0))?.number })
        XCTAssertEqual(seen.count, count)
        XCTAssertEqual(SignCatalog.ofTheDay(language: "de", now: noon), SignCatalog.ofTheDay(language: "de", now: noon.addingTimeInterval(3600)))
    }

    /// Die Bezahlseite des Kerns bleibt zu, auch wenn ein Startschalter sie öffnen will: Etavo zeigt die eigene.
    @MainActor func testOwnPaywallOnly() {
        XCTAssertFalse(AppRecipe.services().isPaywallPresented)
    }

    // MARK: Klare Aussagen

    /// Der Plan behauptet nur dann, dass ein Tagesziel reicht, wenn wirklich alle Fragen drankommen.
    @MainActor func testPlanStatementIsHonest() {
        let store = LearningStore(bank: bank("de"), url: nil)
        store.seedPlan(now: noon)
        let total = store.bank.count
        for n in [15, 25, 40] {
            let seen = store.seenAtExam(perDay: n, now: noon)
            XCTAssertLessThan(seen, total)
            XCTAssertEqual(FirstPlanView.statement(perDay: n, seen: seen, total: total), T("plan.seen", seen))
            // Die Rechnung darunter geht auf: neue Fragen und Wiederholungen füllen genau alle Tage.
            let text = FirstPlanView.reckoning(perDay: n, days: 14, seen: seen, total: total)
            XCTAssertEqual(text, T("plan.sum", 14, n, seen, 14 * n - seen))
        }
        XCTAssertEqual(FirstPlanView.reckoning(perDay: 40, days: 14, seen: total, total: total), T("plan.repeats"))
        XCTAssertEqual(FirstPlanView.statement(perDay: 40, seen: total, total: total), T("plan.enough", 40, total))
    }

    /// „Vorfahrt üben“ beginnt mit den unsicheren Fragen dieses Themas und bleibt eine kurze Runde.
    @MainActor func testTopicRoundStartsWithShaky() {
        let store = LearningStore(bank: bank("de"), url: nil)
        store.seedDemo(now: noon)
        let round = store.topicRound(.priority)
        XCTAssertEqual(round.count, FreeLimits.legQuestions)
        XCTAssertEqual(Set(round.map(\.id)).count, round.count)
        XCTAssertTrue(round.allSatisfy { $0.topic == .priority })
        XCTAssertTrue(round.prefix(3).allSatisfy { store.state($0.id).stage == .shaky })
        XCTAssertNotEqual(store.state(round[3].id).stage, .shaky)
    }

    /// Übersehen ist etwas anderes als falsch gewählt.
    @MainActor func testVerdictTellsMissedFromWrong() {
        let q = Question(id: "x", topic: .danger, basis: .basic, points: 4, text: "?",
                         answers: [.init(text: "a", correct: true), .init(text: "b", correct: true), .init(text: "c", correct: false)],
                         number: nil, unit: nil, explanation: "e", sign: nil)
        XCTAssertEqual(QuestionBody.verdict(q, selected: [0, 1], number: nil), .right)
        XCTAssertEqual(QuestionBody.verdict(q, selected: [0], number: nil), .missed)
        XCTAssertEqual(QuestionBody.verdict(q, selected: [0, 2], number: nil), .wrongPick)
        XCTAssertEqual(QuestionBody.verdict(question(3), selected: [], number: 1), .right)
        XCTAssertEqual(QuestionBody.verdict(question(3), selected: [], number: 2), .wrongPick)
        XCTAssertEqual(Set(["quiz.right", "quiz.wrong", "quiz.wrongPick"].map { T($0) }).count, 3)
    }

    @MainActor func testLastSentence() {
        XCTAssertEqual(QuizView.lastSentence("Kreuzung ohne Zeichen und ohne Ampel. Sie wollen links abbiegen. Wen müssen Sie durchfahren lassen?"),
                       "Wen müssen Sie durchfahren lassen?")
        XCTAssertEqual(QuizView.lastSentence("Sie nähern sich diesem Zeichen. Was gilt?"), "Sie nähern sich diesem Zeichen. Was gilt?")
        XCTAssertEqual(QuizView.lastSentence("Was gilt für das Handy am Steuer?"), "Was gilt für das Handy am Steuer?")
        // Lage und Fragesatz ergeben zusammen immer den ganzen Text, bei jeder Frage.
        for lang in ["de", "en"] {
            for q in bank(lang) {
                let p = QuizView.parts(q.text)
                XCTAssertFalse(p.question.isEmpty, q.id)
                XCTAssertEqual((p.lead + p.question).filter { !$0.isWhitespace }, q.text.filter { !$0.isWhitespace }, q.id)
            }
        }
    }

    /// Das Auto im Balken (mit Spiegeln 32,6 hoch) ist gut zu sehen und bleibt ganz auf der Straße.
    @MainActor func testStripCarFitsTheRoad() {
        let high: CGFloat = 32.6 * RoadStrip.carScale
        XCTAssertLessThan(high, RoadStrip.height - 3)
        XCTAssertGreaterThan(RoadStrip.carLength, 34)
    }

    /// Gelber Streifen, Auto und weiße Striche liegen hintereinander, ohne sich zu berühren, von der ersten bis zur letzten Frage.
    @MainActor func testStripShowsTheProgress() {
        for width in [CGFloat(327), 345, 392] {
            for total in [1, 10, 15, 20, 30] {
                var last: CGFloat = 0
                for done in 0...total {
                    let plan = RoadStrip.plan(total: total, done: done, width: width)
                    XCTAssertEqual(plan.open, total - done)
                    XCTAssertGreaterThan(plan.car, last, "jede Antwort bringt das Auto weiter")
                    last = plan.car
                    XCTAssertGreaterThan(plan.car - RoadStrip.carLength / 2, plan.passed)
                    XCTAssertLessThan(plan.car + RoadStrip.carLength / 2, plan.ahead)
                    let end: CGFloat = plan.ahead + plan.step * CGFloat(plan.open)
                    XCTAssertEqual(end, width - RoadStrip.pad, accuracy: 0.01)
                }
            }
        }
        // Ohne Breite und mit unsinnigen Zahlen: kein Absturz, kein Rückwärts.
        XCTAssertEqual(RoadStrip.plan(total: 0, done: 5, width: 0).open, 0)
        XCTAssertEqual(RoadStrip.plan(total: 15, done: -3, width: 327).passed, RoadStrip.pad)
    }

    /// „30 von 30“ passt in jeder Sprache neben die Knöpfe des iPhone SE (375 minus Ränder, zwei runde Knöpfe, Sprachschalter, Abstände).
    @MainActor func testCountFitsBesideTheButtons() throws {
        let font = try XCTUnwrap(UIFont(name: "NataSans-SemiBold", size: 17))
        let room: CGFloat = 375 - 48 - 2 * 44 - 76 - 3 * 10
        inEveryLanguage { code in
            let text: String = T("quiz.count", 30, 30)
            let width: CGFloat = (text as NSString).size(withAttributes: [.font: font]).width
            XCTAssertLessThan(width, room, code)
        }
    }

    /// Der Grund steht beim Urteil, wo kein Bild ist; unter einem Bild bleibt er hinter „Regel dazu“.
    @MainActor func testTheReasonStandsWithTheVerdict() {
        for lang in ["de", "en"] {
            for q in bank(lang) {
                if q.scene == nil, q.sign == nil {
                    XCTAssertEqual(QuestionBody.tip(q), QuizView.split(q.explanation).tip, q.id)
                } else {
                    XCTAssertNil(QuestionBody.tip(q), q.id)
                }
            }
        }
    }

    /// „Richtig gewählt“, „Übersehen“, „Falsch gewählt“: in jeder Sprache drei Wörter; nur nicht gewählte falsche Antworten bleiben ohne.
    @MainActor func testEveryChosenAnswerIsNamed() {
        let states: [AnswerRow.Outcome] = [.right, .missed, .wrong]
        XCTAssertTrue(states.allSatisfy { SolvedRow.tints($0) })
        XCTAssertFalse(SolvedRow.tints(.neutral))
        XCTAssertNil(SolvedRow.word(.neutral))
        XCTAssertFalse(SolvedRow.stands(.right), "Richtiges lässt sich auf- und zuklappen")
        inEveryLanguage { code in
            let words: [String] = states.compactMap { SolvedRow.word($0) }
            XCTAssertEqual(Set(words).count, 3, code)
            XCTAssertFalse(words.contains("quiz.state.rightPick"), code)
            if code == "de" { XCTAssertEqual(words, ["Richtig gewählt", "Übersehen", "Falsch gewählt"]) }
        }
    }

    /// Auflösung: Falsches und Übersehenes ist immer begründet, Richtiges nach einem Tipp. Ist alles richtig, steht eine Begründung offen.
    @MainActor func testReasonsStayInReach() {
        let q = Question(id: "x", topic: .danger, basis: .basic, points: 4, text: "?",
                         answers: [.init(text: "a", correct: false, why: "A"), .init(text: "b", correct: true, why: "B"),
                                   .init(text: "c", correct: true, why: "C")],
                         number: nil, unit: nil, explanation: "e", sign: nil)
        func shown(_ selected: Set<Int>, _ toggled: Set<Int> = []) -> [Int] {
            q.answers.indices.filter { QuestionBody.showsReason($0, of: q, selected: selected, toggled: toggled) }
        }
        XCTAssertEqual(shown([1, 2]), [1])
        XCTAssertEqual(shown([1, 2], [0, 2]), [0, 1, 2])
        XCTAssertEqual(shown([1, 2], [1]), [])
        XCTAssertEqual(shown([1]), [2])
        XCTAssertEqual(shown([0, 1]), [0, 2])
        XCTAssertEqual(shown([0, 1], [0, 1, 2]), [0, 1, 2], "Farbige Blöcke lassen sich nicht zuklappen")
        XCTAssertFalse(QuestionBody.showsReason(9, of: q, selected: [], toggled: [9]))
        // Jede Antwort der Sammlung hat eine Begründung, und Vorlesehilfen hören sie auch zugeklappt.
        for lang in ["de", "en"] {
            for item in bank(lang) {
                for answer in item.answers { XCTAssertFalse((answer.why ?? "").isEmpty, item.id) }
            }
        }
        XCTAssertEqual(SolvedRow.spoken("a", outcome: .neutral, why: "A"), "a. A")
        XCTAssertEqual(SolvedRow.spoken("b", outcome: .missed, why: "B"), "b. " + T("quiz.state.missed") + ". B")
    }

    /// „Th“ darf in keinem Schnitt zu einem Zeichen verschmelzen (die Originalschrift rückt das h unter das T).
    func testCapitalTStaysApart() throws {
        for name in ["NataSans-Light", "NataSans-Regular", "NataSans-SemiBold"] {
            let font = try XCTUnwrap(UIFont(name: name, size: 100), name)
            func width(_ s: String) -> CGFloat { (s as NSString).size(withAttributes: [.font: font]).width }
            XCTAssertGreaterThan(width("Th") - width("T") - width("h"), -3, name)
        }
    }

    // MARK: Hilfen

    @MainActor func testTipSplit() {
        let a = QuizView.split("Wo ein Ball rollt, ist ein Kind oft nicht weit. Bremsbereit sein und langsamer fahren.")
        XCTAssertEqual(a.tip, "Wo ein Ball rollt, ist ein Kind oft nicht weit.")
        XCTAssertEqual(a.rest, "Bremsbereit sein und langsamer fahren.")
        let b = QuizView.split("Höchstens 50 km/h, z. B. bei Nebel (StVO § 3 Abs. 1).")
        XCTAssertEqual(b.rest, "")
    }

    @MainActor func testNumberInput() {
        XCTAssertEqual(QuestionBody.parse("1,6"), 1.6)
        XCTAssertEqual(QuestionBody.parse(" 50 "), 50)
        XCTAssertNil(QuestionBody.parse(","))
    }

    func testSearch() {
        let bank = bank("de")
        XCTAssertFalse(QuestionSearch.find("NEBEL", in: bank).isEmpty)
        XCTAssertFalse(QuestionSearch.find("Sichtweite nebel", in: bank).isEmpty)
        XCTAssertTrue(QuestionSearch.find("   ", in: bank).isEmpty)
        XCTAssertTrue(QuestionSearch.find("xyzqwv", in: bank).isEmpty)
    }

    // MARK: Nachprüfung 27.12.2026

    private func inEveryLanguage(_ body: (String) throws -> Void) rethrows {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        for lang in AppLang.codes {
            UserDefaults.standard.set(lang, forKey: AppLang.key)
            try body(lang)
        }
    }

    /// N1: Kein Text der App nennt eine Chance zu bestehen, in keiner Sprache.
    func testNoTextPromisesAChanceOfPassing() throws {
        let banned = ["chance zu bestehen", "bestehens-chance", "chance of passing", "chance de réussir", "probabilidad de aprobar",
                      "probabilità di superare", "probabilidade de passar", "slaagkans", "szansa na zdanie"]
        for lang in AppLang.codes {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: lang))
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
            for (key, value) in table { for b in banned { XCTAssertFalse(value.lowercased().contains(b), "\(lang) \(key)") } }
        }
    }

    /// N1: Prozente erst ab 127 gesehenen Fragen (die Hälfte der ersten Fassung), dann immer mit Vorbehalt daneben; vorher steht nur Belegtes da.
    @MainActor func testEstimateNeedsEnoughQuestions() throws {
        let store = LearningStore(bank: bank("de"), url: nil)
        XCTAssertNil(ExamHomeView.statement(store).facts)
        // Fest bei 127, auch wenn die Sammlung wächst: Wer seine Schätzung hatte, behält sie.
        XCTAssertGreaterThanOrEqual(store.bank.count, 253, "Die Sammlung wird nur größer")
        let half = 127
        XCTAssertEqual(store.estimateNeeds, half)
        // 105 Fragen in 14 Tagen ohne Fehler, dazu eine bestandene Prüfung: früher „94 bis 100 %“.
        for q in store.bank.prefix(105) { store.record(q, correct: true, now: noon) }
        var draft = ExamDraft(kind: .first, questions: Array(store.bank.prefix(30)), start: noon)
        for q in draft.questions(from: store.bank) {
            if q.isNumber { draft.setNumber(q.number, in: q.id) } else { for a in q.answers where a.correct { draft.toggle(try XCTUnwrap(a.origin), in: q.id) } }
        }
        XCTAssertTrue(store.submitExam(draft, now: noon).passed)
        XCTAssertFalse(store.hasEstimate)
        try inEveryLanguage { lang in
            let early = ExamHomeView.statement(store)
            XCTAssertFalse((early.main + (early.facts ?? "")).contains("%"), lang)
            XCTAssertTrue(try XCTUnwrap(early.facts).contains("105"), lang)
            XCTAssertTrue(early.main.contains("\(half)"), lang)
        }
        for q in store.bank.dropFirst(105).prefix(half - 106) { store.record(q, correct: false, now: noon) }
        XCTAssertFalse(store.hasEstimate, "eine Frage zu wenig")
        store.record(store.bank[half - 1], correct: false, now: noon)
        XCTAssertTrue(store.hasEstimate)
        inEveryLanguage { lang in
            let s = ExamHomeView.statement(store)
            XCTAssertTrue(s.main.contains("%"), lang)
            XCTAssertEqual(s.caveat, T("today.estimateNote"), lang)
            XCTAssertTrue((s.facts ?? "").contains("\(half)") && (s.facts ?? "").contains("\(half - 105)"), lang)
        }
    }

    /// N2: Der Kern liest Dateidaten (Zwischenspeicher der Schild-Ergebnisse); beide Gründe müssen gemeldet sein.
    func testPrivacyManifestNamesBothReasons() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(NSDictionary(contentsOf: url))
        let types = try XCTUnwrap(plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        XCTAssertEqual(Set(types.flatMap { $0["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? [] }), ["CA92.1", "C617.1"])
    }

    /// N3: Jede Frage eines Teils kommt gleich oft dran; Umfang und Aufteilung jeder Prüfung stimmen, kein Thema fehlt im Grundstoff.
    func testExamDrawsEveryQuestionEquallyOften() {
        let list = bank("de"), runs = 2000
        for rules in [ExamRules(), ExamRules(.extended)] {
            var rng = SeededRNG(seed: 11), hits: [String: Int] = [:]
            for _ in 0..<runs {
                let exam = rules.draw(from: list, using: &rng)
                XCTAssertEqual(Set(exam.map(\.id)).count, rules.count)
                XCTAssertEqual(exam.filter { $0.basis == .basic }.count, rules.basicCount)
                XCTAssertEqual(exam.filter { $0.basis == .classB }.count, rules.classCount)
                if rules.kind == .first { XCTAssertEqual(Set(exam.filter { $0.basis == .basic }.map(\.topic)), Set(list.filter { $0.basis == .basic }.map(\.topic))) }
                for q in exam { hits[q.id, default: 0] += 1 }
            }
            for basis in [Basis.basic, .classB] {
                let part = list.filter { $0.basis == basis }
                let expected = Double(runs * (basis == .basic ? rules.basicCount : rules.classCount)) / Double(part.count)
                for q in part {
                    let n = Double(hits[q.id] ?? 0)
                    XCTAssertGreaterThan(n, expected * 0.6, q.id)
                    XCTAssertLessThan(n, expected * 1.4, q.id)
                    XCTAssertLessThan(n, Double(runs) / 2, q.id)
                }
            }
        }
    }

    /// K1: Jeder Fehler im Ergebnis nennt sein Thema, wie die Ladentexte es versprechen.
    @MainActor func testMistakeNamesItsTopic() {
        inEveryLanguage { lang in
            for q in bank("de") {
                XCTAssertEqual(MistakeRow.topic(q), T("topic.\(q.topic.rawValue)"), lang)
                XCTAssertFalse(MistakeRow.topic(q).contains("topic."), lang)
            }
        }
    }

    /// K2: Nach dem Prüfungstag ruht die Erinnerung nur; die Uhrzeit bleibt, und ein neuer Termin weckt sie wieder.
    @MainActor func testReminderPausesAndComesBack() {
        let store = LearningStore(bank: bank("de"), url: nil)
        store.setReminder(minutes: 18 * 60)
        store.setExamDate(day(-1))
        XCTAssertTrue(StageReminder.isPaused(store, now: noon))
        XCTAssertTrue(StageReminder.dates(store, now: noon).isEmpty)
        XCTAssertEqual(store.data.reminderMinutes, 18 * 60)
        store.setExamDate(day(5))
        XCTAssertFalse(StageReminder.isPaused(store, now: noon))
        XCTAssertEqual(StageReminder.dates(store, now: noon).count, 5)
        // Ein nur ungefährer Termin beendet nichts, die App fragt nach dem richtigen.
        store.setExamDate(day(-1), rough: true)
        XCTAssertFalse(StageReminder.dates(store, now: noon).isEmpty)
        XCTAssertNotEqual(T("road.captionPastRough"), T("road.captionPast"))
    }

    /// K3: „Heute“ und „Prüfung“ öffnen dieselbe angefangene Prüfung; ist ihre Zeit vorbei, erscheint das Ergebnis.
    @MainActor func testResumeExamFromToday() throws {
        let store = LearningStore(bank: bank("de"), url: nil), nav = AppNav()
        nav.session = nil
        nav.resumeExam(store)
        XCTAssertNil(nav.session)
        let open = store.startExam(now: .now)
        nav.resumeExam(store)
        XCTAssertEqual(nav.session?.kind, .exam(open))
        nav.session = nil
        var late = store.startExam(now: Date.now.addingTimeInterval(-3600))
        let q = try XCTUnwrap(late.questions(from: store.bank).first)
        if q.isNumber { late.setNumber(1, in: q.id) } else { late.toggle(0, in: q.id) }
        store.saveExam(late)
        nav.resumeExam(store)
        XCTAssertNil(nav.session)
        XCTAssertEqual(nav.finished?.timeUp, true)
    }

    /// K4: Mehrere Schilder auf einem Foto gehen nicht verloren.
    func testAllSignsOfAPhotoAreShown() {
        func sign(_ n: String) -> SignResult.Sign { .init(number: n, name: n, category: "priority", meaning: "m", what_to_do: "w", certainty: "high") }
        let r = SignResult(found: "sign", signs: [sign("205"), sign("274"), sign("283")], country_hint: "DE", confidence: 1, note: "")
        XCTAssertEqual(r.others.map(\.number), ["274", "283"])
        XCTAssertTrue(SignResult(found: "sign", signs: [sign("205")], country_hint: "DE", confidence: 1, note: "").others.isEmpty)
    }

    /// K5: Dieselbe Frage am selben Tag mehrmals richtig hebt die Trefferquote nicht; am nächsten Tag zählt sie wieder.
    @MainActor func testHitRateCountsFirstAnswerPerDay() {
        let store = LearningStore(bank: bank("de"), url: nil), q = store.bank[0]
        store.record(q, correct: false, now: noon)
        for _ in 0..<5 { store.record(q, correct: true, now: noon) }
        XCTAssertEqual(store.stageTallies.values.reduce(0) { $0 + $1.total }, 1)
        XCTAssertEqual(store.stageTallies.values.reduce(0) { $0 + $1.right }, 0)
        XCTAssertEqual(store.state(q.id).right, 5)
        store.record(q, correct: true, now: day(1))
        XCTAssertEqual(store.stageTallies.values.reduce(0) { $0 + $1.total }, 2)
    }

    /// K6: Eine abends geöffnete Runde verbraucht nicht die Gratis-Fragen von morgen.
    @MainActor func testEveningRoundKeepsTomorrowFree() {
        let store = LearningStore(bank: bank("de"), url: nil)
        store.setAccess(false, now: noon)
        let evening = noon.addingTimeInterval(10 * 3600), morning = day(1).addingTimeInterval(-4 * 3600)
        let round = store.todayQuestions(now: evening)
        for q in round.prefix(8) { store.record(q, correct: true, leg: true, started: evening, now: morning) }
        XCTAssertEqual(store.practiceLeft(now: morning), FreeLimits.legQuestions)
        XCTAssertEqual(store.practiceCount(now: evening), 8)
        // Heute schon geübt, dann noch eine Antwort aus der Runde von gestern: Der Stand von heute bleibt.
        store.record(store.bank[200], correct: true, started: morning, now: morning)
        store.record(store.bank[201], correct: true, started: evening, now: morning)
        XCTAssertEqual(store.practiceCount(now: morning), 1)
    }

    /// K7: Unter der Wahl steht, was sie heute nicht ändert.
    @MainActor func testGoalNote() {
        XCTAssertEqual(ProfileView.goalNote(legStarted: false, limit: nil), "")
        XCTAssertEqual(ProfileView.goalNote(legStarted: true, limit: nil), T("me.perDay.tomorrow"))
        XCTAssertTrue(ProfileView.goalNote(legStarted: true, limit: 15).contains("15"))
        let store = LearningStore(bank: bank("de"), url: nil)
        XCTAssertFalse(store.isLegStarted(now: noon))
        store.record(store.todayQuestions(now: noon)[0], correct: true, leg: true, now: noon)
        XCTAssertTrue(store.isLegStarted(now: noon))
        XCTAssertFalse(store.isLegStarted(now: day(1)))
    }

    /// K8: Verwerfen gibt die Gratis-Prüfung nicht zurück, außer es war noch nichts beantwortet.
    @MainActor func testDiscardedExamIsUsedUp() throws {
        let store = LearningStore(bank: bank("de"), url: nil)
        store.discardExam(store.startExam(now: noon), now: noon)
        XCTAssertEqual(store.examsToday(now: noon), 0)
        var draft = store.startExam(now: noon)
        let q = try XCTUnwrap(draft.questions(from: store.bank).first)
        if q.isNumber { draft.setNumber(1, in: q.id) } else { draft.toggle(0, in: q.id) }
        store.discardExam(draft, now: noon)
        XCTAssertNil(store.data.openExam)
        XCTAssertTrue(store.data.exams.isEmpty)
        XCTAssertEqual(store.examsToday(now: noon), 1)
        XCTAssertEqual(store.examsToday(now: day(1)), 0)
    }

    /// K9: Fragen zu Verkehrszeichen nennen ihre Fundstelle, und die Sammlung zeigt ihren Stand.
    func testSourcesAndDate() {
        let ids = ["p02", "p03", "p04", "p05", "s01", "s02", "s03", "s04", "s05", "s06", "s07", "s25", "b01", "b02", "b33", "v50", "v51"]
        for lang in ["de", "en"] {
            let list = bank(lang)
            for id in ids {
                let text = list.first { $0.id == id }?.explanation ?? ""
                XCTAssertTrue(text.contains("StVO") || text.contains("FeV"), "\(lang) \(id)")
            }
        }
        inEveryLanguage { XCTAssertTrue(T("questions.stand").contains("2026"), $0) }
    }

    /// K10: Scheitert das Speichern, merkt es die App; klappt es wieder, ist der Hinweis erledigt.
    @MainActor func testFailedSaveIsNoticed() throws {
        let block = tempURL()
        try Data("x".utf8).write(to: block)
        defer { try? FileManager.default.removeItem(at: block) }
        // Der „Ordner“ ist eine Datei: Schreiben muss scheitern.
        let store = LearningStore(bank: bank("de"), url: block.appendingPathComponent("stand.json"))
        XCTAssertFalse(store.saveFailed)
        store.setReminder(minutes: 600)
        XCTAssertTrue(store.saveFailed)
        try FileManager.default.removeItem(at: block)
        store.setReminder(minutes: 660)
        XCTAssertFalse(store.saveFailed)
    }

    /// K11: Der Hinweis auf neue Regeln steht offen da, sobald der Termin am oder nach dem 1. Juli 2027 liegt.
    func testNewRulesHintDependsOnDate() throws {
        let cal = Calendar.current
        let june = try XCTUnwrap(cal.date(from: DateComponents(year: 2027, month: 6, day: 30, hour: 23)))
        XCTAssertFalse(ExamRules.mayChange(by: nil))
        XCTAssertFalse(ExamRules.mayChange(by: june))
        XCTAssertTrue(ExamRules.mayChange(by: day(1, from: june)))
    }

    /// Vorschau auf „Heute“: Wiederholungen und neue Fragen ergeben zusammen die offene Etappe.
    @MainActor func testLegMixMatchesLeg() {
        let store = LearningStore(bank: bank("de"), url: nil)
        store.seedDemo(answered: 0, now: noon)
        let mix = store.legMix(now: noon)
        XCTAssertEqual(mix.review, 9)
        XCTAssertEqual(mix.fresh, 6)
        XCTAssertFalse(mix.topics.isEmpty)
        let line = TodayView.mixLine(mix)
        XCTAssertTrue(line.contains(T("today.mixReview", 9)) && line.contains(T("today.mixNew", 6)))
        XCTAssertTrue(line.contains(T(mix.topics[0].titleKey)))
        XCTAssertEqual(TodayView.mixLine((review: 0, fresh: 0, topics: [])), "")
    }

    // MARK: Design, Runde 1 (28.12.2026)

    /// E1: Unter dem Urteil stehen mit Schätzung nur zwei Zeilen, der Vorbehalt immer offen; alles Belegte geht hinter „So rechnen wir“
    /// nicht verloren. Ohne Schätzung bleibt das Belegte offen stehen.
    @MainActor func testExamPageShowsTwoShortLines() throws {
        let store = LearningStore(bank: bank("de"), url: nil)
        for q in store.bank.prefix(20) { store.record(q, correct: true, now: noon) }
        let early = ExamHomeView.statement(store)
        XCTAssertEqual(early.below, [try XCTUnwrap(early.facts)])
        XCTAssertTrue(early.behind.isEmpty)
        store.seedDemo(now: noon)
        XCTAssertTrue(store.hasEstimate)
        inEveryLanguage { lang in
            let s = ExamHomeView.statement(store)
            XCTAssertEqual(s.below, [T("today.estimateNote")], lang)
            XCTAssertEqual(s.behind, [s.facts], lang)
            // Bei 13 pt passen rund 55 Zeichen in eine Zeile.
            XCTAssertLessThanOrEqual(s.main.count, 48, lang)
            XCTAssertLessThanOrEqual(s.below[0].count, 55, lang)
        }
    }

    /// E1: Titel, Urteil, zwei Zeilen, Fahrbahn und beide Knöpfe bleiben 16 pt über der Menüleiste (iPhone mit 402 x 874 pt, Leiste ab 785).
    @MainActor func testExamButtonsFitAboveTheBar() {
        let text: CGFloat = 217, results: CGFloat = ExamLanes.height + ExamLanes.numbers, buttons: CGFloat = 2 * ExamHomeView.gap + 124
        XCTAssertLessThanOrEqual(text + results + buttons, 785 - 16)
        // Auch auf dem kleinsten iPhone (375 x 667 pt, Leiste ab 611, Text endet bei 178) sind beide Knöpfe ganz zu sehen.
        XCTAssertLessThanOrEqual(178 + results + buttons, 611)
    }

    private func distance(_ p: CGPoint, _ r: CGRect) -> CGFloat {
        let dx: CGFloat = max(r.minX - p.x, max(0, p.x - r.maxX))
        let dy: CGFloat = max(r.minY - p.y, max(0, p.y - r.maxY))
        return (dx * dx + dy * dy).squareRoot()
    }

    /// E2: Keine Tagesstraße ist auf einem 402 pt breiten iPhone höher als 380 pt, Fahrbahn samt Rand liegt ganz im Bild,
    /// und die Zahl berührt die Fahrbahn nicht.
    @MainActor func testDayRoadsLeaveRoomBelow() {
        for (i, form) in RoadForm.all.enumerated() {
            let high = form.height * 402 / RoadForm.designWidth
            XCTAssertTrue((360...380).contains(high), "Straße \(i): \(high)")
            XCTAssertEqual(form.width, 78, "Straße \(i)")
            let half: CGFloat = form.width / 2 + 6
            let seen: [CGPoint] = form.track.points.filter { $0.x >= 0 && $0.x <= RoadForm.designWidth }
            let heights: [CGFloat] = seen.map { $0.y }
            let top: CGFloat = heights.min() ?? -1000, bottom: CGFloat = heights.max() ?? 1000
            XCTAssertGreaterThanOrEqual(top, half, "Straße \(i)")
            XCTAssertLessThanOrEqual(bottom + half, form.height, "Straße \(i)")
            let wide: CGFloat = form.place == .middle ? 150 : 165
            let room: CGFloat = RoadForm.designWidth - wide
            let x: CGFloat = form.place == .left ? 24 : (form.place == .right ? room - 24 : room / 2)
            let number = CGRect(x: x, y: form.numberY + 14, width: wide, height: 86)
            let near = form.track.points.map { distance($0, number) }.min() ?? 0
            XCTAssertGreaterThan(near, half, "Straße \(i)")
        }
    }

    /// E2: Der Sprachhinweis steht nur, wo es die Fragen nicht in der App-Sprache gibt, und nur bis er geschlossen wird; dann kommt das Schild.
    @MainActor func testContentHintReplacesTheSign() {
        XCTAssertTrue(ContentHint.isOpen(seen: false, app: "pl"))
        XCTAssertFalse(ContentHint.isOpen(seen: true, app: "pl"))
        for lang in ContentLang.codes { XCTAssertFalse(ContentHint.isOpen(seen: false, app: lang)) }
    }

    /// Nach dem Prüfen hat jeder Zustand sein eigenes Zeichen, Wort und seine Farbe: richtig, übersehen, falsch gewählt.
    @MainActor func testEveryStateHasItsOwnSign() {
        XCTAssertEqual(AnswerBox.symbol(.right, chosen: true), "checkmark")
        XCTAssertEqual(AnswerBox.symbol(.missed, chosen: false), "exclamationmark")
        XCTAssertEqual(AnswerBox.symbol(.wrong, chosen: true), "xmark")
        XCTAssertNil(AnswerBox.symbol(.neutral, chosen: false))
        XCTAssertNil(AnswerBox.symbol(nil, chosen: false))
        let states: [AnswerRow.Outcome] = [.right, .missed, .wrong]
        XCTAssertEqual(Set(states.map { AnswerBox.color($0) }).count, 3)
        XCTAssertNil(AnswerRow.word(.neutral))
        inEveryLanguage { code in
            let words: [String] = states.compactMap { AnswerRow.word($0) }
            XCTAssertEqual(Set(words).count, 3, code)
            if code == "de" { XCTAssertEqual(words, ["Richtig", "Übersehen", "Falsch gewählt"]) }
        }
        // Das Urteil über der Lösung trägt dasselbe Zeichen wie die Antworten.
        XCTAssertEqual(QuestionBody.outcome(.right), .right)
        XCTAssertEqual(QuestionBody.outcome(.missed), .missed)
        XCTAssertEqual(QuestionBody.outcome(.wrongPick), .wrong)
    }

    /// E3: Nach dem Prüfen steht die Frage noch da, bei jeder Frage; das Bild einer Kreuzung behält seine Größe.
    @MainActor func testQuestionStaysAfterChecking() throws {
        for lang in ["de", "en"] {
            for q in bank(lang) {
                let kept = QuestionBody.kept(q)
                XCTAssertFalse(kept.isEmpty, q.id)
                XCTAssertTrue(q.text.hasSuffix(kept), q.id)
                if q.scene == nil { XCTAssertEqual(kept, q.text, q.id) }
            }
        }
        let p35 = try XCTUnwrap(bank("de").first { $0.id == "p35" })
        XCTAssertEqual(QuestionBody.kept(p35), "Wen müssen Sie durchfahren lassen?")
        XCTAssertLessThanOrEqual(JunctionView(scene: .right).height, 220)
    }

    /// E4: Wer an zwei Fünfern scheitert, liest an der Linie genau das und nie „Bestanden bis 10“.
    @MainActor func testFivesCaptionNamesTheReason() {
        let store = LearningStore(bank: bank("de"), url: nil)
        let fives = ExamLanes.Lane(store.sampleExam(wrong: ["e01", "p01"], date: noon))
        XCTAssertTrue(fives.fives)
        inEveryLanguage { lang in
            XCTAssertEqual(ResultLane.caption(fives), T("exam.fivesLine"), lang)
            XCTAssertNotEqual(T("exam.fivesLine"), "exam.fivesLine", lang)
            XCTAssertFalse(ResultLane.caption(fives).contains("10"), lang)
            XCTAssertTrue(fives.spoken.contains(T("exam.fivesLine")), lang)
            for other in [lane(4), lane(10), lane(11)] { XCTAssertEqual(ResultLane.caption(other), T("exam.passLine", 10), lang) }
        }
    }

    /// E4: Geschlossen zeigt der Pfeil nach unten, offen nach oben; Thema und Punkte stehen immer da.
    @MainActor func testMistakeRowArrowAndDetail() throws {
        XCTAssertEqual(MistakeRow.arrow(open: false), "chevron.down")
        XCTAssertEqual(MistakeRow.arrow(open: true), "chevron.up")
        let e01 = try XCTUnwrap(bank("de").first { $0.id == "e01" })
        inEveryLanguage { lang in
            XCTAssertTrue(MistakeRow.detail(e01).contains(T(e01.topic.titleKey)) && MistakeRow.detail(e01).contains("5"), lang)
        }
    }

    /// E5: „Heute“ steht unter der Woche, in der heute liegt.
    @MainActor func testTodayIsUnderItsWeek() throws {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = Calendar.current.timeZone
        let monday = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 28, hour: 9)))
        let weeks = DayGrid.weeks(done: [day(-10, from: monday)], today: monday, exam: day(38, from: monday), calendar: cal)
        let column = try XCTUnwrap(DayGrid.todayColumn(weeks, now: monday, calendar: cal))
        XCTAssertTrue(weeks[column].days.contains(.today))
        XCTAssertEqual(weeks[column].monday, cal.startOfDay(for: monday))
        XCTAssertEqual(DayGrid.todayColumn(weeks, now: day(6, from: monday), calendar: cal), column)
        XCTAssertEqual(DayGrid.todayColumn(weeks, now: day(7, from: monday), calendar: cal), column + 1)
        XCTAssertNil(DayGrid.todayColumn(weeks, now: day(400, from: monday), calendar: cal))
        // Derselbe Kalender wie auf dem Foto: „Jan“ eine Spalte rechts von „Heute“.
        XCTAssertEqual(DayGrid.monthColumns(weeks, calendar: cal).map { $0.column }, [0, column + 1, column + 5])
    }

    /// M1: Die beiden Pannen-Fragen sagen genau, was § 15 StVO regelt.
    func testBreakdownSourcesAreExact() throws {
        for lang in ["de", "en"] {
            let b02 = try XCTUnwrap(bank(lang).first { $0.id == "b02" }).explanation, b08 = try XCTUnwrap(bank(lang).first { $0.id == "b08" }).explanation
            XCTAssertTrue(b02.contains(lang == "de" ? "§ 15 nennt etwa 100 m bei schnellem Verkehr" : "§ 15 names about 100 m for fast traffic"), lang)
            XCTAssertTrue(b08.contains(lang == "de" ? "Warnblinker und Warndreieck: StVO § 15" : "hazard lights and warning triangle: StVO § 15"), lang)
        }
    }

    /// M3: Der Hinweis erscheint einmal je Ausfall, egal auf welcher Seite, und nach einem neuen Ausfall wieder.
    @MainActor func testSaveWarningAppearsOncePerFailure() {
        let nav = AppNav()
        XCTAssertFalse(nav.needsSaveWarning(failed: false))
        XCTAssertTrue(nav.needsSaveWarning(failed: true))
        XCTAssertFalse(nav.needsSaveWarning(failed: true))
        XCTAssertFalse(nav.needsSaveWarning(failed: false))
        XCTAssertTrue(nav.needsSaveWarning(failed: true))
        XCTAssertEqual(Notice.saveFailed.text, T("data.saveFailed"))
    }

    /// M4: Nur eine heute begonnene Prüfung verbraucht die Gratis-Prüfung von heute, also steht der Satz auch nur dann da.
    @MainActor func testQuitTextNamesTheFreeExamOnlyToday() throws {
        let store = LearningStore(bank: bank("de"), url: nil), midnight = Calendar.current.startOfDay(for: day(1))
        var draft = store.startExam(now: midnight.addingTimeInterval(-600))
        let before = midnight.addingTimeInterval(-60), after = midnight.addingTimeInterval(60)
        XCTAssertFalse(ExamRunView.quitText(draft, limited: true, now: before).contains(T("exam.quit.free")))
        let q = try XCTUnwrap(draft.questions(from: store.bank).first)
        if q.isNumber { draft.setNumber(1, in: q.id) } else { draft.toggle(0, in: q.id) }
        XCTAssertTrue(ExamRunView.quitText(draft, limited: true, now: before).contains(T("exam.quit.free")))
        XCTAssertFalse(ExamRunView.quitText(draft, limited: false, now: before).contains(T("exam.quit.free")))
        XCTAssertEqual(ExamRunView.quitText(draft, limited: true, now: after), T("exam.quit.msg"))
    }

    /// Unter dem Startknopf steht, wie viele Übungsprüfungen heute noch gratis sind; danach, dass es morgen weitergeht.
    @MainActor func testFreeExamsLeftAreShown() throws {
        let store = LearningStore(bank: bank("de"), url: nil)
        XCTAssertTrue(ExamHomeView.note(store, hasAccess: false, now: noon).contains(T("exam.freeLeft", FreeLimits.examsPerDay)))
        XCTAssertEqual(ExamHomeView.note(store, hasAccess: true, now: noon), T("exam.own", 30))
        var draft = store.startExam(now: noon)
        XCTAssertEqual(ExamHomeView.note(store, hasAccess: false, now: noon), T("exam.own", 30), "Eine angefangene Prüfung wartet")
        let q = try XCTUnwrap(draft.questions(from: store.bank).first)
        if q.isNumber { draft.setNumber(1, in: q.id) } else { draft.toggle(0, in: q.id) }
        store.submitExam(draft, now: noon)
        XCTAssertEqual(ExamHomeView.note(store, hasAccess: false, now: noon), T("exam.freeUsed"))
        XCTAssertTrue(ExamHomeView.note(store, hasAccess: false, now: day(1)).contains(T("exam.freeLeft", 1)))
    }

    /// Die Schild-Kamera schickt Foto und zufällige Geräte-Kennung; beides ist gemeldet, nichts davon verknüpft oder zum Verfolgen.
    func testPrivacyManifestNamesWhatIsSent() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let list = try XCTUnwrap(NSDictionary(contentsOf: url)?["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        XCTAssertEqual(Set(list.compactMap { $0["NSPrivacyCollectedDataType"] as? String }),
                       ["NSPrivacyCollectedDataTypeDeviceID", "NSPrivacyCollectedDataTypePhotosorVideos"])
        for item in list {
            XCTAssertEqual(item["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
            XCTAssertEqual(item["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
            XCTAssertEqual(item["NSPrivacyCollectedDataTypePurposes"] as? [String], ["NSPrivacyCollectedDataTypePurposeAppFunctionality"])
        }
    }

    @MainActor func testNumberInputReadsOtherDigits() {
        XCTAssertEqual(QuestionBody.parse("\u{0665}\u{0660}"), 50)
        XCTAssertEqual(QuestionBody.parse("\u{06F2}\u{066B}\u{06F5}"), 2.5)
        XCTAssertNil(QuestionBody.parse("abc"))
    }

    func testDatesStayGregorian() throws {
        XCTAssertEqual(Date.FormatStyle.app.calendar.identifier, .gregorian)
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = Calendar.current.timeZone
        let june = try XCTUnwrap(gregorian.date(from: DateComponents(year: 2027, month: 6, day: 30, hour: 12)))
        let july = try XCTUnwrap(gregorian.date(from: DateComponents(year: 2027, month: 7, day: 2, hour: 12)))
        for id in [Calendar.Identifier.islamicUmmAlQura, .buddhist] {
            var device = Calendar(identifier: id)
            device.timeZone = gregorian.timeZone
            XCTAssertFalse(ExamRules.mayChange(by: june, calendar: device))
            XCTAssertTrue(ExamRules.mayChange(by: july, calendar: device))
        }
    }

    @MainActor func testExamDateSheetKeepsTodaysDate() throws {
        let morning = try XCTUnwrap(Calendar.current.date(bySettingHour: 7, minute: 0, second: 0, of: noon))
        XCTAssertEqual(ExamDateSheet.initialDraft(exam: morning, now: noon), morning)
        XCTAssertEqual(ExamDateSheet.initialDraft(exam: day(-1), now: noon), day(28))
        XCTAssertEqual(ExamDateSheet.initialDraft(exam: nil, now: noon), day(28))
    }

    func testOnlyTheShownPhotoCounts() {
        var run = PhotoRun()
        let first = run.begin()
        XCTAssertTrue(run.isCurrent(first))
        run.cancel()
        XCTAssertFalse(run.isCurrent(first))
        let second = run.begin()
        XCTAssertTrue(run.isCurrent(second))
        XCTAssertFalse(run.isCurrent(first))
    }

    @MainActor func testSignatureMomentIsShort() {
        XCTAssertLessThanOrEqual(LegDoneView.driveDelay + LegDoneView.driveTime, 1)
    }

    /// Begründungen und nicht gewählte Antworten sind in beiden Aussehen gut lesbar (mindestens 7:1 auf dem Seitengrund).
    @MainActor func testReasonsAreEasyToRead() {
        func light(_ color: Color, _ style: UIUserInterfaceStyle) -> Double {
            let shown = UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: style))
            var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
            shown.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
            func linear(_ value: CGFloat) -> Double {
                let v = Double(value)
                return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
        }
        for style in [UIUserInterfaceStyle.light, .dark] {
            let text: Double = light(Palette.reading, style)
            let ground: Double = light(Palette.bg, style)
            let ratio: Double = (max(text, ground) + 0.05) / (min(text, ground) + 0.05)
            XCTAssertGreaterThanOrEqual(ratio, 7)
        }
    }
}
