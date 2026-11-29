import XCTest
@testable import Leichtraum

final class LeichtraumTests: XCTestCase {
    private func load(_ name: String) throws -> DeclutterPlan {
        let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"))
        return try JSONDecoder().decode(DeclutterPlan.self, from: Data(contentsOf: url))
    }

    func testDemoDecodes() throws {
        let plan = try load("DemoPlan")
        XCTAssertTrue(plan.isUsable)
        XCTAssertEqual(plan.space.kind, "wardrobe")
        XCTAssertFalse(plan.space.hiddenNote.isEmpty)
        XCTAssertEqual(plan.items.count, 8)
        // Der Mensch entscheidet: zu Beginn ist nichts entschieden.
        XCTAssertTrue(plan.items.allSatisfy { $0.decision == nil })
        XCTAssertTrue(plan.items.contains { !$0.sure })
        // Die erste Aufgabe ist die kürzeste.
        XCTAssertEqual(plan.tasks.first?.minutesMax, plan.tasks.map(\.minutesMax).min())
        XCTAssertTrue(plan.tasks.allSatisfy { !$0.why.isEmpty })
    }

    func testAfterDemoHasChangesAndNoTasks() throws {
        let after = try load("DemoAfter")
        XCTAssertTrue(after.isUsable)
        XCTAssertTrue(after.tasks.isEmpty)
        XCTAssertEqual(after.changes.count, 3)
    }

    func testBadPhotoIsNotUsable() throws {
        let json = #"{"is_space":false,"photo_problem":"too_dark","space":{"name":"","kind":"other","summary":"Zu dunkel.","hidden_note":""},"zones":[],"tasks":[],"items":[],"changes":[],"storage_tip":"","encouragement":""}"#
        let plan = try JSONDecoder().decode(DeclutterPlan.self, from: Data(json.utf8))
        XCTAssertFalse(plan.isUsable)
        XCTAssertEqual(plan.photoProblem, "too_dark")
    }

    func testProgressCountsDecisionsAndTasks() {
        let items = [
            PlanItem(name: "A", zone: "z", decision: .donate),
            PlanItem(name: "B", zone: "z")
        ]
        let tasks = [PlanTask(title: "T", zone: "z", isDone: true), PlanTask(title: "U", zone: "z")]
        XCTAssertEqual(Tally.of(items: items, tasks: tasks), 0.5, accuracy: 0.001)
        XCTAssertEqual(Tally.of(items: [], tasks: []), 0)
    }

    func testLetGoCountsOnlyDoneNonKeep() {
        let items = [
            PlanItem(name: "A", zone: "z", decision: .donate, isDone: true),
            PlanItem(name: "B", zone: "z", decision: .keep, isDone: true),
            PlanItem(name: "C", zone: "z", decision: .trash),
            PlanItem(name: "D", zone: "z", isDone: true)
        ]
        XCTAssertEqual(Tally.letGo(items), 1)
        XCTAssertEqual(Tally.counts(items)[.donate], 1)
        XCTAssertNil(Tally.counts(items)[.sell])
    }

    func testOddValuesAreCleaned() throws {
        let json = #"{"name":"X","zone":"","sure":true,"question":"","suggestion":"burn","reason":"","worth_a_look":false}"#
        let item = try JSONDecoder().decode(PlanItem.self, from: Data(json.utf8))
        XCTAssertEqual(item.suggestion, .keep)
        XCTAssertNil(item.decision)
        let task = try JSONDecoder().decode(PlanTask.self, from: Data(#"{"title":"T","zone":"z","why":"","minutes_min":200,"minutes_max":3,"steps":[]}"#.utf8))
        XCTAssertEqual(task.minutesMin, 3)
        XCTAssertEqual(task.minutesMax, 60)
        XCTAssertFalse(task.isDone)
    }

    func testGentleStreakAllowsOneRestDay() {
        let calendar = Calendar(identifier: .gregorian)
        let now = calendar.date(from: DateComponents(year: 2026, month: 11, day: 28, hour: 12))!
        func day(_ back: Int) -> Date { calendar.date(byAdding: .day, value: -back, to: now)! }
        XCTAssertEqual(Tally.gentleStreak([day(0), day(1), day(3), day(4)], now: now, calendar: calendar), 4)
        XCTAssertEqual(Tally.gentleStreak([day(0), day(3)], now: now, calendar: calendar), 1)
        // Heute noch nichts getan bricht die Serie nicht.
        XCTAssertEqual(Tally.gentleStreak([day(1), day(2)], now: now, calendar: calendar), 2)
        XCTAssertEqual(Tally.gentleStreak([], now: now, calendar: calendar), 0)
    }

    func testDecisionSurvivesSaving() throws {
        var items = try load("DemoPlan").items
        items[0].decision = .trash
        items[0].isDone = true
        let back = try JSONDecoder().decode([PlanItem].self, from: JSONEncoder().encode(items))
        XCTAssertEqual(back[0].decision, .trash)
        XCTAssertTrue(back[0].isDone)
        XCTAssertNil(back[1].decision)
    }

    /// Messlatte Nr. 37: Ein unsicheres, noch nicht entschiedenes Ding erscheint nirgends als erledigt oder einsortiert
    /// (Stapel-Zähler, „losgelassen“, Fortschritt). Erst die Entscheidung des Menschen zählt.
    func testUnsureUndecidedItemNeverCountsAsSure() {
        let unsure = PlanItem(name: "Alte Kabel", zone: "Boden", sure: false, question: "Gehören sie zu einem Gerät?",
                              suggestion: .trash, reason: "", isDone: true)
        XCTAssertEqual(Tally.counts([unsure]).values.reduce(0, +), 0)
        XCTAssertEqual(Tally.letGo([unsure]), 0)
        XCTAssertEqual(Tally.of(items: [unsure], tasks: []), 0)
        var decided = unsure
        decided.decision = .donate
        XCTAssertEqual(Tally.counts([decided])[.donate], 1)
        XCTAssertEqual(Tally.letGo([decided]), 1)
    }
}
