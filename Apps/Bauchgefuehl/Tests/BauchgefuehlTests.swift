import XCTest
@testable import Bauchgefuehl

final class BauchgefuehlTests: XCTestCase {
    private func demo() throws -> FoodCheckAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoCheck", withExtension: "json"))
        return try JSONDecoder().decode(FoodCheckAnalysis.self, from: Data(contentsOf: url))
    }

    private func item(_ name: String, _ status: String, risk: String = "none") -> FoodItem {
        FoodItem(name: name, status: status, risk: risk, reason: "", saferOption: "")
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.items.count, 4)
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .caution)
        // Die strengste Zutat steht oben.
        XCTAssertEqual(SafetyRules.sortedItems(analysis).first?.status, "caution")
    }

    func testVerdictIsNeverMilderThanWorstItem() throws {
        var analysis = try demo()
        analysis.verdict = "ok"
        analysis.items = [item("Nudeln", "ok"), item("Ei", "avoid")]
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .avoid)
    }

    func testKeywordNetCatchesRiskyFoodsTheAIRatedOk() throws {
        var analysis = try demo()
        analysis.verdict = "ok"
        analysis.items = [item("Räucherlachs", "ok")]
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .avoid)
        analysis.items = [item("Thunfisch aus der Dose", "ok")]
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .caution)
        analysis.items = [item("Weintrauben", "ok")]
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .ok, "Wein in Weintrauben darf nicht anschlagen")
    }

    func testAlcoholAlwaysAvoid() throws {
        var analysis = try demo()
        analysis.verdict = "ok"
        analysis.items = [item("Soße", "ok")]
        analysis.containsAlcohol = true
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .avoid)
    }

    func testPoorPhotoOrNoFoodIsUnclear() throws {
        var analysis = try demo()
        analysis.photoQuality = "poor"
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .unclear)
        XCTAssertFalse(analysis.isUsable)
        analysis.photoQuality = "good"
        analysis.isFood = false
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .unclear)
    }

    func testCaffeineOverLimitNeedsCaution() throws {
        var analysis = try demo()
        analysis.verdict = "ok"
        analysis.items = [item("Kaffee", "ok")]
        analysis.caffeineMg = 90
        // "Kaffee" ist in der Wortliste "Vorsicht" (Koffein zählt mit).
        XCTAssertEqual(SafetyRules.finalVerdict(analysis, caffeineToday: 0), .caution)
        analysis.items = [item("Schokokuchen", "ok")]
        XCTAssertEqual(SafetyRules.finalVerdict(analysis, caffeineToday: 50), .ok)
        XCTAssertEqual(SafetyRules.finalVerdict(analysis, caffeineToday: 150), .caution)
    }

    func testLowConfidenceIsNeverGreen() throws {
        var analysis = try demo()
        analysis.verdict = "ok"
        analysis.items = [item("Müsliriegel", "ok")]
        analysis.confidence = "medium"
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .ok)
        analysis.confidence = "low"
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .caution)
    }

    func testUnknownStatusCountsAsCaution() {
        XCTAssertEqual(Verdict(raw: "maybe"), .caution)
        XCTAssertEqual(SafetyRules.itemVerdict(item("Etwas", "unclear")), .caution)
    }

    func testWeekFromDueDate() {
        let calendar = Calendar(identifier: .gregorian)
        let now = calendar.date(from: DateComponents(year: 2026, month: 6, day: 1, hour: 10))!
        let due = Pregnancy.dueDate(fromWeek: 12, now: now, calendar: calendar)
        XCTAssertEqual(Pregnancy.daysUntilDue(due, now: now, calendar: calendar), 196)
        let progress = Pregnancy.progress(due: due, now: now, calendar: calendar)
        XCTAssertEqual(progress.week, 12)
        XCTAssertEqual(progress.day, 0)
        let later = calendar.date(byAdding: .day, value: 11, to: now)!
        let next = Pregnancy.progress(due: due, now: later, calendar: calendar)
        XCTAssertEqual(next.week, 13)
        XCTAssertEqual(next.day, 4)
    }

    func testTrimesters() {
        XCTAssertEqual(Pregnancy.trimester(week: 5), 1)
        XCTAssertEqual(Pregnancy.trimester(week: 12), 1)
        XCTAssertEqual(Pregnancy.trimester(week: 13), 2)
        XCTAssertEqual(Pregnancy.trimester(week: 27), 2)
        XCTAssertEqual(Pregnancy.trimester(week: 28), 3)
    }

    func testCaffeineTotalsOnlyToday() {
        let yesterday = Date.now.addingTimeInterval(-86_400)
        let entries = [CaffeineEntry(mg: 80, kind: "espresso"), CaffeineEntry(mg: 45, kind: "blackTea"),
                       CaffeineEntry(date: yesterday, mg: 300, kind: "coffee")]
        XCTAssertEqual(Caffeine.total(entries), 125)
        XCTAssertEqual(Caffeine.calmDays(entries, days: 1), 0)
    }

    func testSupplementStreak() {
        let defaults = UserDefaults(suiteName: "bauch.tests")!
        defaults.removePersistentDomain(forName: "bauch.tests")
        let calendar = Calendar.current
        for offset in 0..<5 {
            SupplementLog.toggle(on: calendar.date(byAdding: .day, value: -offset, to: .now)!, defaults: defaults)
        }
        XCTAssertTrue(SupplementLog.isTaken(defaults: defaults))
        XCTAssertEqual(SupplementLog.streak(defaults: defaults).current, 5)
        SupplementLog.toggle(defaults: defaults)
        XCTAssertFalse(SupplementLog.isTaken(defaults: defaults))
    }

    func testLexiconSearchFindsEntries() {
        XCTAssertFalse(Lexicon.entries.isEmpty)
        XCTAssertEqual(Set(Lexicon.entries.map(\.id)).count, Lexicon.entries.count)
        XCTAssertTrue(Lexicon.search("", in: .fish).allSatisfy { $0.category == .fish })
    }
}
