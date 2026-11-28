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
        XCTAssertEqual(plan.items.count, 9)
        XCTAssertEqual(plan.letGoCount, 6)
        XCTAssertEqual(plan.count(.sell), 2)
        XCTAssertFalse(plan.tasks.isEmpty)
        XCTAssertEqual(plan.saleRange.low, 55)
        XCTAssertEqual(plan.saleRange.high, 100)
    }

    func testAfterDemoIsBetter() throws {
        let before = try load("DemoPlan")
        let after = try load("DemoAfter")
        XCTAssertTrue(after.isUsable)
        XCTAssertTrue(after.tasks.isEmpty)
        XCTAssertEqual(Tally.improvement(before: before.space.score, after: after.space.score), 43)
    }

    func testImprovementNeverNegative() {
        XCTAssertEqual(Tally.improvement(before: 60, after: 40), 0)
        XCTAssertEqual(Tally.improvement(before: 60, after: nil), 0)
    }

    func testProgressCountsItemsAndTasks() {
        let items = [
            PlanItem(name: "A", zone: "z", decision: .donate, reason: "", isDone: true),
            PlanItem(name: "B", zone: "z", decision: .keep, reason: "")
        ]
        let tasks = [PlanTask(title: "T", zone: "z", minutes: 15, steps: [], isDone: true), PlanTask(title: "U", zone: "z", minutes: 15, steps: [])]
        XCTAssertEqual(Tally.of(items: items, tasks: tasks), 0.5, accuracy: 0.001)
        XCTAssertEqual(Tally.of(items: [], tasks: []), 0)
    }

    func testSoldValueUsesMiddleOfDoneSales() {
        let items = [
            PlanItem(name: "Jacke", zone: "z", decision: .sell, reason: "", valueLow: 30, valueHigh: 50, isDone: true),
            PlanItem(name: "Tasche", zone: "z", decision: .sell, reason: "", valueLow: 20, valueHigh: 40),
            PlanItem(name: "Shirt", zone: "z", decision: .donate, reason: "", isDone: true)
        ]
        XCTAssertEqual(Tally.soldValue(items), 40, accuracy: 0.001)
    }

    func testOddValuesAreCleaned() throws {
        let json = #"{"name":"X","zone":"","decision":"burn","reason":"","value_low":-5,"value_high":-9}"#
        let item = try JSONDecoder().decode(PlanItem.self, from: Data(json.utf8))
        XCTAssertEqual(item.decision, .keep)
        XCTAssertEqual(item.valueLow, 0)
        XCTAssertEqual(item.valueHigh, 0)
        let task = try JSONDecoder().decode(PlanTask.self, from: Data(#"{"title":"T","zone":"z","minutes":200,"steps":[]}"#.utf8))
        XCTAssertEqual(task.minutes, 60)
        XCTAssertFalse(task.isDone)
    }

    func testDoneStateSurvivesSaving() throws {
        var items = try load("DemoPlan").items
        items[0].isDone = true
        let data = try JSONEncoder().encode(items)
        let back = try JSONDecoder().decode([PlanItem].self, from: data)
        XCTAssertTrue(back[0].isDone)
        XCTAssertEqual(back[0].decision, items[0].decision)
    }
}
