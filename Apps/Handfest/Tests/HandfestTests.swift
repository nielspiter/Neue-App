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

    func testSavingsAreARangeNeverASingleNumber() throws {
        let analysis = try demo()
        let range = try XCTUnwrap(analysis.savingsRange)
        XCTAssertEqual(range.low, 110 - 35)
        XCTAssertEqual(range.high, 260 - 15)
    }

    func testOlderSavedAnalysisDecodesWithoutNewFields() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoRepair", withExtension: "json"))
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
        object.removeValue(forKey: "assumptions")
        object.removeValue(forKey: "quote_items")
        let old = try JSONDecoder().decode(RepairAnalysis.self, from: JSONSerialization.data(withJSONObject: object))
        XCTAssertEqual(old.assumptions, [])
        XCTAssertTrue(old.isUsable)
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
    }

    func testContextHasNoPersonalData() {
        let context = AppRecipe.context(answers: OnboardingAnswers(values: ["trade": "tiling", "smallBusiness": "yes", "clients": "mixed"]))
        XCTAssertEqual(Set(context.keys), ["skill", "tools"])
    }

    func testPhotoItemsAreSuggestionsWithRange() throws {
        let items = PhotoItems.lineItems(from: try demo())
        XCTAssertFalse(items.isEmpty)
        XCTAssertTrue(items.allSatisfy(\.isSuggestion))
        XCTAssertTrue(items.allSatisfy { $0.unitPriceCents > 0 && $0.unitPriceCents % 100 == 0 })
        XCTAssertTrue(items.allSatisfy { !$0.detail.isEmpty })
    }

    func testSuggestionsKeepTheirPriceRange() throws {
        let entries = PhotoItems.suggestions(from: try demo())
        let first = try XCTUnwrap(entries.first)
        XCTAssertEqual(first.low, 3_500)
        XCTAssertEqual(first.high, 7_000)
        XCTAssertEqual(first.item.unitPriceCents, 5_300)
        XCTAssertTrue(entries.allSatisfy { $0.low <= $0.item.netCents && $0.item.netCents <= $0.high })
    }

    /// Die Preisspanne der KI ist nur für den Betrieb: Nach dem Übernehmen steht sie nicht auf dem Blatt des Kunden.
    func testAcceptedSuggestionDropsTheEstimate() throws {
        var item = try XCTUnwrap(PhotoItems.lineItems(from: try demo()).first)
        item.accept()
        XCTAssertFalse(item.isSuggestion)
        XCTAssertEqual(item.detail, "")
        var own = LineItem(title: "Armatur", detail: "Chrom, 35 mm", unitPriceCents: 100, isSuggestion: true)
        own.accept()
        XCTAssertEqual(own.detail, "Chrom, 35 mm", "eigener Text bleibt")
    }

    func testEstimateTicksStayCountable() {
        XCTAssertEqual(EstimateScale.step(limit: 9_500, width: 350), 500, "bis 95 €: ein Strich je 5 €")
        for limit in [1, 9_500, 250_000, 100_000_000] {
            XCTAssertGreaterThanOrEqual(350 * CGFloat(EstimateScale.step(limit: limit, width: 350)) / CGFloat(limit), 5)
        }
    }
}
