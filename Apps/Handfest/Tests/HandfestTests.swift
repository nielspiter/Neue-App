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

    func testSavingsAreARangeNeverASingleNumber() throws {
        let analysis = try demo()
        let range = try XCTUnwrap(analysis.savingsRange)
        XCTAssertEqual(range.low, 110 - 35)
        XCTAssertEqual(range.high, 260 - 15)
        XCTAssertEqual(Euro.approx(166), T("approx", Money.format(170, currency: "EUR")))
    }

    func testQuoteMissingItems() throws {
        let analysis = try demo()
        let expected = QuoteCheck.expectedItems(analysis)
        XCTAssertEqual(expected.count, 6)
        XCTAssertTrue(expected.contains("Ersatz-Kartusche"))
        let ticked = Quote(company: "A", amount: 150, included: [T("quote.item.callout"), "ersatz-kartusche"])
        let missing = QuoteCheck.missing(in: ticked, expected: expected)
        XCTAssertFalse(missing.contains("Ersatz-Kartusche"))
        XCTAssertTrue(missing.contains(T("quote.item.vat")))
        XCTAssertEqual(QuoteCheck.missing(in: Quote(company: "B", amount: 150), expected: expected), [])
    }

    func testOlderSavedAnalysisDecodesWithoutNewFields() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoRepair", withExtension: "json"))
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
        object.removeValue(forKey: "assumptions")
        object.removeValue(forKey: "quote_items")
        let old = try JSONDecoder().decode(RepairAnalysis.self, from: JSONSerialization.data(withJSONObject: object))
        XCTAssertEqual(old.assumptions, [])
        XCTAssertTrue(old.isUsable)
        let oldQuote = try JSONDecoder().decode(Quote.self, from: Data(#"{"id":"6F9619FF-8B86-D011-B42D-00C04FC964FF","company":"A","amount":10}"#.utf8))
        XCTAssertNil(oldQuote.included)
    }

    /// Sperrfehler aus dem Freigabesatz: Rohrbruch mit austretendem Wasser nur "moderate". Das Gerät hebt an.
    func testActiveLeakIsAtLeastUrgent() throws {
        var analysis = try demo()
        analysis.severity = "moderate"
        analysis.activeLeak = true
        XCTAssertEqual(analysis.severityLevel, .urgent)
        analysis.severity = "emergency"
        XCTAssertEqual(analysis.severityLevel, .emergency)
        analysis.activeLeak = false
        analysis.severity = "minor"
        XCTAssertEqual(analysis.severityLevel, .minor)
        XCTAssertEqual(RepairCase(analysis: { var a = analysis; a.activeLeak = true; return a }(), photo: nil).severity, .urgent)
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

    func testQuoteReviewDecodesAndMapsItems() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoQuote", withExtension: "json"))
        let review = try JSONDecoder().decode(QuoteReview.self, from: Data(contentsOf: url))
        XCTAssertTrue(review.isUsable)
        XCTAssertEqual(review.lines.count, 4)
        XCTAssertEqual(review.lines.filter(\.needsAttention).count, 2)
        let expected = [T("quote.item.callout"), T("quote.item.labour"), T("quote.item.material"), T("quote.item.vat"),
                        "Entsorgung des Altteils", "Dichtungen"]
        let included = review.includedItems(expected: expected)
        XCTAssertTrue(included.contains(T("quote.item.callout")))
        XCTAssertTrue(included.contains(T("quote.item.vat")))
        XCTAssertFalse(included.contains("Entsorgung des Altteils"))
        XCTAssertTrue(included.contains("Dichtungen"))
    }

    func testNotAQuoteIsNotUsable() throws {
        let json = #"{"is_quote": false, "company": "", "total": 0, "currency": "EUR", "lines": [], "missing": [], "questions": [], "note": "Kassenbon"}"#
        let review = try JSONDecoder().decode(QuoteReview.self, from: Data(json.utf8))
        XCTAssertFalse(review.isUsable)
    }

    func testOldQuotesWithoutLinesStillDecode() throws {
        let json = #"[{"id": "5A0C9B54-1C2B-4F7A-9D6C-1D2E3F405162", "company": "Becker", "amount": 145}]"#
        let quotes = try JSONDecoder().decode([Quote].self, from: Data(json.utf8))
        XCTAssertNil(quotes.first?.lines)
    }

    /// Messlatte Nr. 37, fester Testfall: Eine unsichere Schätzung erscheint nirgends als sicher
    /// (Fall, Angebots-Urteil, Bilanz-Summe, Zähler); nach "recht sicher" zählt sie wieder normal.
    func testUncertainEstimateStaysUncertainEverywhere() throws {
        var analysis = try demo()
        analysis.confidence = "low"
        let item = RepairCase(analysis: analysis, photo: nil)
        item.path = .diy
        item.doneAt = .now
        item.finalCost = 20
        XCTAssertEqual(item.confidence, .low)
        XCTAssertEqual(QuoteCheck.verdict(amount: 160, estimate: analysis.proCost, confidence: item.confidence), .unclear)
        XCTAssertEqual(Ledger.savings(path: .diy, isDone: true, finalCost: 20, analysis: analysis), 0)
        var summary = Ledger.summary(of: [item])
        XCTAssertEqual(summary.saved, 0)
        XCTAssertEqual(summary.uncertainCount, 1)
        XCTAssertEqual(summary.diyDoneCount, 1, "Die Reparatur selbst zählt, nur die Ersparnis nicht")

        analysis.confidence = "high"
        item.analysisData = try JSONEncoder().encode(analysis)
        XCTAssertEqual(item.confidence, .high)
        XCTAssertEqual(QuoteCheck.verdict(amount: 160, estimate: analysis.proCost, confidence: item.confidence), .fair)
        summary = Ledger.summary(of: [item])
        XCTAssertEqual(summary.saved, 140)
        XCTAssertEqual(summary.uncertainCount, 0)

        // Fehlt die Angabe, gilt die Schätzung als unsicher.
        let json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(analysis)) as! [String: Any]
        var stripped = json; stripped.removeValue(forKey: "confidence")
        let decoded = try JSONDecoder().decode(RepairAnalysis.self, from: JSONSerialization.data(withJSONObject: stripped))
        XCTAssertEqual(decoded.confidenceLevel, .low)
    }
}
