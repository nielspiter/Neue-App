import XCTest
import SwiftData
import PhotoCore
@testable import Entdeckerfuchs

final class EntdeckerfuchsTests: XCTestCase {
    /// SwiftData-Modelle brauchen einen geladenen Speicher (nur im Arbeitsspeicher).
    private var container: ModelContainer?

    override func setUpWithError() throws {
        container = try ModelContainer(for: Find.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func demo() throws -> FindAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json"))
        return try JSONDecoder().decode(FindAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoDecodesAndCleans() throws {
        let analysis = try demo().cleaned
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.kind, .animals)
        XCTAssertEqual(analysis.quiz.count, 3)
        XCTAssertFalse(analysis.traits.contains("unbekannt"), "Unbekannte Merkmale werden entfernt")
        XCTAssertTrue(analysis.traits.contains("red"))
    }

    func testPeopleAreRefusedAndEmptied() throws {
        var analysis = try demo()
        analysis.subjectKind = "person"
        let cleaned = analysis.cleaned
        XCTAssertFalse(cleaned.isUsable)
        XCTAssertTrue(cleaned.explanation.isEmpty)
        XCTAssertTrue(cleaned.quiz.isEmpty)
        analysis.subjectKind = "unsuitable"
        XCTAssertFalse(analysis.cleaned.isUsable)
    }

    func testNatureIsNeverSafeToTouchOrEat() {
        XCTAssertEqual(SafetyRules.effective(kind: "fungus", category: .plants, proposed: .none), .dontTouch)
        XCTAssertEqual(SafetyRules.effective(kind: "plant", category: .plants, proposed: .none), .dontEat)
        XCTAssertEqual(SafetyRules.effective(kind: "animal", category: .animals, proposed: .none), .dontTouch)
        XCTAssertEqual(SafetyRules.effective(kind: "thing", category: .home, proposed: .keepAway), .keepAway)
        XCTAssertEqual(SafetyRules.effective(kind: "thing", category: .vehicles, proposed: .none), .none)
        // Die KI kann nur verschärfen, nie lockern.
        XCTAssertEqual(SafetyRules.effective(kind: "plant", category: .plants, proposed: .keepAway), .keepAway)
        XCTAssertNotNil(SafetyRules.note(for: .dontEat, aiNote: ""))
        XCTAssertNil(SafetyRules.note(for: .none, aiNote: "egal"))
    }

    func testMushroomNeverSure() throws {
        var analysis = try demo()
        analysis.subjectKind = "fungus"
        analysis.confidence = "sure"
        XCTAssertEqual(analysis.cleaned.certainty, .fairlySure)
    }

    func testInvalidQuizQuestionsDropped() throws {
        var analysis = try demo()
        analysis.quiz.append(QuizQuestion(question: "Kaputt", options: ["a"], correct: 3))
        analysis.quiz.append(QuizQuestion(question: "", options: ["a", "b"], correct: 0))
        XCTAssertEqual(analysis.cleaned.quiz.count, 3)
    }

    @MainActor
    func testMissionMatchesTraitsOrCategory() throws {
        let find = Find(analysis: try demo().cleaned, photo: nil)
        container?.mainContext.insert(find)
        let red = try XCTUnwrap(Mission.all.first { $0.id == "red" })
        let wheels = try XCTUnwrap(Mission.all.first { $0.id == "wheels" })
        let alive = try XCTUnwrap(Mission.all.first { $0.id == "alive" })
        XCTAssertTrue(red.isMet(by: find))
        XCTAssertFalse(wheels.isMet(by: find))
        XCTAssertTrue(alive.isMet(by: find))
        XCTAssertTrue(Mission.isDone(red, finds: [find]))
    }

    func testMissionOfTheDayRotates() {
        let cal = Calendar(identifier: .gregorian)
        let day1 = Date(timeIntervalSince1970: 1_800_000_000)
        let day2 = cal.date(byAdding: .day, value: 1, to: day1)!
        XCTAssertNotEqual(Mission.ofTheDay(day1, calendar: cal), Mission.ofTheDay(day2, calendar: cal))
        XCTAssertEqual(Mission.ofTheDay(day1, calendar: cal), Mission.ofTheDay(day1.addingTimeInterval(60), calendar: cal))
    }

    func testAlbumQuizIsValidAndStable() {
        let quiz = [QuizQuestion(question: "Farbe?", options: ["Rot", "Blau", "Grün"], correct: 0)]
        let finds: [(name: String, quiz: [QuizQuestion])] = [("Bagger", quiz), ("Pusteblume", []), ("Schnecke", []), ("Wolke", [])]
        let a = AlbumQuiz.build(from: finds, count: 5, seed: 42)
        let b = AlbumQuiz.build(from: finds, count: 5, seed: 42)
        XCTAssertEqual(a, b)
        XCTAssertEqual(a.count, 5)
        for item in a {
            XCTAssertTrue(item.options.indices.contains(item.correct))
            if item.id.hasPrefix("p") { XCTAssertEqual(item.options[item.correct], item.findName) }
        }
    }

    func testDailyAllowance() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "kids-test"))
        defaults.removePersistentDomain(forName: "kids-test")
        let today = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertEqual(DailyAllowance.left(now: today, defaults: defaults), AppRecipe.freePerDay)
        DailyAllowance.record(now: today, defaults: defaults)
        DailyAllowance.record(now: today, defaults: defaults)
        XCTAssertEqual(DailyAllowance.left(now: today, defaults: defaults), AppRecipe.freePerDay - 2)
        let tomorrow = today.addingTimeInterval(86_400)
        XCTAssertEqual(DailyAllowance.left(now: tomorrow, defaults: defaults), AppRecipe.freePerDay)
    }

    func testParentGateTask() {
        let task = ParentGateTask(a: 7, b: 8)
        XCTAssertTrue(task.isCorrect("56"))
        XCTAssertTrue(task.isCorrect(" 56 "))
        for _ in 0..<20 {
            let r = ParentGateTask.random()
            XCTAssertGreaterThanOrEqual(r.answer, 36)
            XCTAssertFalse(r.prompt.contains("num."), "Zahlwort fehlt")
        }
        XCTAssertFalse(task.isCorrect("15"))
        XCTAssertFalse(task.prompt.contains("7"), "Zahlen stehen als Wort da, nicht als Ziffer")
    }

    func testProfileContextHasNoPersonalData() {
        let profile = FamilyProfile(answers: OnboardingAnswers(values: ["age": "3-5", "interests": "animals,sky", "read": "button"]))
        XCTAssertEqual(profile.ageBand, .small)
        XCTAssertFalse(profile.autoRead)
        XCTAssertEqual(Set(profile.context.keys), ["age_band", "interests"])
        XCTAssertEqual(profile.context["interests"], "animals, sky and weather")
    }

    func testStripArticle() {
        XCTAssertEqual(FindResultView.stripArticle("ein Kartoffelkäfer"), "Kartoffelkäfer")
        XCTAssertEqual(FindResultView.stripArticle("a beetle"), "beetle")
        XCTAssertEqual(FindResultView.stripArticle("Bagger"), "Bagger")
    }

    @MainActor
    func testWeekReport() throws {
        let now = Date().addingTimeInterval(60)
        let a = Find(analysis: try demo().cleaned, photo: nil)
        a.quizAsked = 4
        a.quizCorrect = 3
        let old = Find(analysis: try demo().cleaned, photo: nil)
        old.date = now.addingTimeInterval(-20 * 86_400)
        container?.mainContext.insert(a)
        container?.mainContext.insert(old)
        let report = WeekReport.make(finds: [a, old], now: now)
        XCTAssertEqual(report.finds, 1)
        XCTAssertEqual(report.categories, [.animals])
        XCTAssertEqual(report.quizRate ?? 0, 0.75, accuracy: 0.001)
    }

    func testContentGuardRefusesAdultTopics() throws {
        var analysis = try demo()
        analysis.funFact = "Manche Leute trinken dazu Bier."
        let cleaned = analysis.cleaned
        XCTAssertFalse(cleaned.isUsable)
        XCTAssertEqual(cleaned.subjectKind, "unsuitable")
        XCTAssertTrue(cleaned.explanation.isEmpty)
    }

    func testContentGuardRemovesFalseSafety() throws {
        var analysis = try demo()
        analysis.explanation.append("Diese Beere ist essbar.")
        analysis.quiz[0].options[1] = "Sie ist ungiftig"
        let cleaned = analysis.cleaned
        XCTAssertTrue(cleaned.isUsable)
        XCTAssertFalse(cleaned.explanation.contains { $0.contains("essbar") })
        XCTAssertEqual(cleaned.quiz.count, 2)
        // Harmlose Tier-Wörter bleiben erlaubt.
        XCTAssertFalse(ContentGuard.contains("Die Mücke trinkt Blut.", any: ContentGuard.blocked))
    }

    @MainActor
    func testMonthChallengeCountsOnlyThisMonth() throws {
        let cal = Calendar(identifier: .gregorian)
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let a = Find(analysis: try demo().cleaned, photo: nil)
        a.date = now
        let b = Find(analysis: try demo().cleaned, photo: nil)
        b.date = now.addingTimeInterval(-40 * 86_400)
        container?.mainContext.insert(a)
        container?.mainContext.insert(b)
        let animals = MonthChallenge(id: "animals", category: .animals, target: 5)
        XCTAssertEqual(animals.progress(finds: [a, b], now: now, calendar: cal), 1)
        let pages = MonthChallenge(id: "pages", category: nil, target: 4)
        XCTAssertEqual(pages.progress(finds: [a, b], now: now, calendar: cal), 1)
        XCTAssertNotEqual(MonthChallenge.ofTheMonth(now, calendar: cal), MonthChallenge.ofTheMonth(now.addingTimeInterval(32 * 86_400), calendar: cal))
    }
}
