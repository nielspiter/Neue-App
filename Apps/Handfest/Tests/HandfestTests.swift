import XCTest
import PhotoCore
@testable import Handfest

final class HandfestTests: XCTestCase {
    private func demo() throws -> RepairAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoRepair", withExtension: "json"))
        return try JSONDecoder().decode(RepairAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertTrue(analysis.diyAllowed)
        XCTAssertEqual(analysis.severityLevel, .minor)
        XCTAssertEqual(analysis.diy.difficulty, 1)
        XCTAssertFalse(analysis.questionsForPro.isEmpty)
    }

    /// Strom, Gas, Statik und Asbest: nie selbst machen, auch wenn die KI etwas anderes sagt.
    func testSafetyRulesOverrideTheAI() throws {
        for hazard in ["electrical", "gas", "structural", "asbestos"] {
            var analysis = try demo()
            analysis.safety.hazard = hazard
            analysis.safety.proOnly = false
            XCTAssertFalse(analysis.diyAllowed, hazard)
        }
        var electrics = try demo()
        electrics.issue.category = "electrical"
        XCTAssertFalse(electrics.diyAllowed)
        var flagged = try demo()
        flagged.safety.proOnly = true
        XCTAssertFalse(flagged.diyAllowed)
        var noSteps = try demo()
        noSteps.diy.steps = []
        XCTAssertFalse(noSteps.diyAllowed)
    }

    func testQuoteVerdicts() {
        let estimate = PriceEstimate(low: 100, typical: 160, high: 260)
        XCTAssertEqual(QuoteCheck.verdict(amount: 60, estimate: estimate), .suspiciouslyLow)
        XCTAssertEqual(QuoteCheck.verdict(amount: 150, estimate: estimate), .fair)
        XCTAssertEqual(QuoteCheck.verdict(amount: 300, estimate: estimate), .high)
        XCTAssertEqual(QuoteCheck.verdict(amount: 400, estimate: estimate), .tooHigh)
        let quotes = [Quote(company: "A", amount: 50), Quote(company: "B", amount: 180), Quote(company: "C", amount: 230)]
        XCTAssertEqual(QuoteCheck.best(quotes, estimate: estimate)?.company, "B")
    }

    func testPlanStepsAndProgress() throws {
        let analysis = try demo()
        let pro = Planner.steps(path: .pro, analysis: analysis, isTenant: true).map(\.id)
        XCTAssertEqual(pro, ["secure", "landlord", "quotes", "compare", "book", "finish"])
        let diy = Planner.steps(path: .diy, analysis: analysis, isTenant: false)
        XCTAssertEqual(diy.map(\.id), ["secure", "shop", "guide", "finish"])
        let done = Planner.completed(diy, done: ["secure", "shop"], quotes: [], checkedDIY: Set(0..<analysis.diy.steps.count),
                                     diyStepCount: analysis.diy.steps.count, isFinished: false)
        XCTAssertEqual(done, ["secure", "shop", "guide"])
        XCTAssertEqual(Planner.current(diy, completed: done)?.id, "finish")
        let twoQuotes = Planner.completed(Planner.steps(path: .pro, analysis: analysis, isTenant: false), done: [],
                                          quotes: [Quote(company: "A", amount: 1), Quote(company: "B", amount: 2)],
                                          checkedDIY: [], diyStepCount: 0, isFinished: false)
        XCTAssertTrue(twoQuotes.contains("quotes"))
    }

    func testSavingsOnlyForFinishedDIY() throws {
        let analysis = try demo()
        XCTAssertEqual(Ledger.savings(path: .diy, isDone: true, finalCost: 20, analysis: analysis), 140)
        XCTAssertEqual(Ledger.savings(path: .diy, isDone: true, finalCost: 0, analysis: analysis), 135)
        XCTAssertEqual(Ledger.savings(path: .pro, isDone: true, finalCost: 150, analysis: analysis), 0)
        XCTAssertEqual(Ledger.savings(path: .diy, isDone: false, finalCost: 20, analysis: analysis), 0)
        XCTAssertEqual(Ledger.savings(path: .diy, isDone: true, finalCost: 500, analysis: analysis), 0)
    }

    func testSeasons() {
        XCTAssertEqual(SeasonCard.season(month: 1), "winter")
        XCTAssertEqual(SeasonCard.season(month: 4), "spring")
        XCTAssertEqual(SeasonCard.season(month: 7), "summer")
        XCTAssertEqual(SeasonCard.season(month: 10), "autumn")
    }

    func testContextHasNoPersonalData() {
        let context = AppRecipe.context(answers: OnboardingAnswers(values: ["housing": "rent", "skill": "none", "tools": "basic", "area": "city"]))
        XCTAssertEqual(Set(context.keys), ["housing", "skill", "tools", "area"])
    }
}
