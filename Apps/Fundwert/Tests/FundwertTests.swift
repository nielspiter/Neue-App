import XCTest
import SwiftData
import PhotoCore
@testable import Fundwert

@MainActor
final class FundwertTests: XCTestCase {
    private lazy var container: ModelContainer = {
        // swiftlint:disable:next force_try
        try! ModelContainer(for: Find.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }()

    private func demo() throws -> AntiqueAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json"))
        return try JSONDecoder().decode(AntiqueAnalysis.self, from: Data(contentsOf: url))
    }

    private func makeFind(_ analysis: AntiqueAnalysis? = nil, asking: Double = 0) throws -> Find {
        let find = Find(analysis: try analysis ?? demo(), photo: nil, askingPrice: asking)
        container.mainContext.insert(find)
        return find
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.checklist.count, 4)
        XCTAssertEqual(analysis.checklist.first?.place, "Unterseite, mittig unter der Glasur")
        XCTAssertEqual(analysis.marks.count, 1)
        XCTAssertEqual(analysis.period.midYear, 1890)
        XCTAssertEqual(analysis.condition.level, 3)
    }

    func testUnusableWithoutObjectOrValue() throws {
        var analysis = try demo()
        analysis.isAntiqueOrArt = false
        XCTAssertFalse(analysis.isUsable)
        analysis = try demo()
        analysis.value = PriceEstimate(low: 0, typical: 0, high: 0)
        XCTAssertFalse(analysis.isUsable)
    }

    func testFleaVerdict() {
        let value = PriceEstimate(low: 40, typical: 70, high: 110)
        XCTAssertEqual(Valuation.verdict(asking: 15, value: value), .bargain)
        XCTAssertEqual(Valuation.verdict(asking: 40, value: value), .bargain)
        XCTAssertEqual(Valuation.verdict(asking: 60, value: value), .fair)
        XCTAssertEqual(Valuation.verdict(asking: 100, value: value), .pricey)
        XCTAssertEqual(Valuation.verdict(asking: 150, value: value), .tooExpensive)
    }

    func testOfferIsBelowAskingAndFriendly() {
        let value = PriceEstimate(low: 40, typical: 70, high: 110)
        let offer = Valuation.offer(asking: 100, value: value)
        XCTAssertLessThan(offer, 100)
        XCTAssertGreaterThanOrEqual(offer, 40)
        XCTAssertEqual(offer.truncatingRemainder(dividingBy: 5), 0)
        // Auch bei einem sehr günstigen Stand-Preis wird weniger als verlangt vorgeschlagen.
        XCTAssertLessThan(Valuation.offer(asking: 30, value: PriceEstimate(low: 200, typical: 300, high: 400)), 30)
    }

    func testAppraisalAdvice() throws {
        var analysis = try demo()
        XCTAssertFalse(Valuation.appraisalAdvised(analysis))
        analysis.value = PriceEstimate(low: 300, typical: 450, high: 700)
        XCTAssertTrue(Valuation.appraisalAdvised(analysis))
        analysis = try demo()
        analysis.appraisal.recommended = true
        XCTAssertTrue(Valuation.appraisalAdvised(analysis))
    }

    func testTotalsUseAppraisalAndSkipSoldAndFleaSkips() throws {
        let a = try makeFind()
        let b = try makeFind()
        b.appraisedValue = 1000
        let sold = try makeFind()
        sold.decision = .sold
        _ = try makeFind(asking: 50) // nicht gekauft: nicht in der Sammlung
        let totals = Valuation.totals(of: [a, b, sold])
        XCTAssertEqual(totals.count, 2)
        XCTAssertEqual(totals.low, 180 + 1000)
        XCTAssertEqual(totals.typical, 260 + 1000)
        XCTAssertEqual(totals.appraisedCount, 1)
        let flea = try makeFind(asking: 50)
        XCTAssertFalse(flea.inCollection)
        XCTAssertEqual(Valuation.totals(of: [flea]).count, 0)
    }

    func testErasSortedOldestFirstUndatedLast() throws {
        var old = try demo()
        old.period = Period(label: "um 1830", yearFrom: 1825, yearTo: 1840, confidence: "medium")
        var undated = try demo()
        undated.period = Period(label: "", yearFrom: 0, yearTo: 0, confidence: "low")
        let finds = [try makeFind(), try makeFind(undated), try makeFind(old)]
        let eras = Valuation.eras(of: finds)
        XCTAssertEqual(eras.map(\.century), [19, 0])
        XCTAssertEqual(eras.first?.finds.first?.analysis?.period.yearFrom, 1825)
        XCTAssertEqual(Valuation.century(of: 1900), 19)
        XCTAssertEqual(Valuation.century(of: 1901), 20)
    }

    func testStageFollowsChecklistEvidenceAndDecision() throws {
        let find = try makeFind()
        XCTAssertEqual(Valuation.stage(of: find), .estimated)
        XCTAssertEqual(Valuation.nextCheck(find)?.id, "maker_mark")
        find.checked = Set(find.analysis!.checklist.map(\.id))
        XCTAssertEqual(Valuation.checkProgress(find), 1)
        XCTAssertEqual(Valuation.stage(of: find), .checked)
        find.evidence = ["maker_mark": Data([1]), "damage": Data([2])]
        XCTAssertEqual(Valuation.stage(of: find), .documented)
        find.appraisedValue = 300
        XCTAssertEqual(Valuation.stage(of: find), .appraised)
        find.decision = .keep
        XCTAssertEqual(Valuation.stage(of: find), .decided)
        XCTAssertNil(Valuation.nextUp([find]))
    }

    func testDossierContainsFactsAndDisclaimer() throws {
        let find = try makeFind()
        find.checked = ["maker_mark"]
        find.notes = "Von Oma geerbt"
        let text = Valuation.dossier(for: find)
        XCTAssertTrue(text.contains("Meissen"))
        XCTAssertTrue(text.contains("Von Oma geerbt"))
        XCTAssertTrue(text.contains(find.analysis!.checklist[0].title))
        XCTAssertTrue(text.contains(Money.range(find.analysis!.value)))
    }

    func testDemoHasCertaintyAndDealerPrice() throws {
        let analysis = try demo()
        XCTAssertEqual(Certainty(analysis.identification?.confidence), .medium)
        XCTAssertEqual(Certainty(analysis.valueConfidence), .medium)
        XCTAssertEqual(Certainty(nil), .low)
        XCTAssertFalse(analysis.valueBasis?.isEmpty ?? true)
        XCTAssertGreaterThan(analysis.dealerPrice?.high ?? 0, analysis.value.high)
    }

    func testOlderSavedResultWithoutNewFieldsStillDecodes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json"))
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
        for key in ["identification", "value_confidence", "value_basis", "dealer_price"] { json.removeValue(forKey: key) }
        let analysis = try JSONDecoder().decode(AntiqueAnalysis.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertNil(analysis.identification)
        XCTAssertTrue(analysis.isUsable)
    }

    func testApplyNewAnalysisKeepsMatchingChecks() throws {
        let find = try makeFind()
        find.checked = ["maker_mark", "wear"]
        var updated = try demo()
        updated.object.title = "Meissen Kanne, korrigiert"
        updated.checklist.removeAll { $0.id == "wear" }
        find.apply(updated)
        XCTAssertEqual(find.title, "Meissen Kanne, korrigiert")
        XCTAssertEqual(find.checked, ["maker_mark"])
    }

    func testInventoryListsPiecesAndSeparatesAppraised() throws {
        let a = try makeFind()
        let b = try makeFind()
        b.appraisedValue = 900
        let skipped = try makeFind(asking: 40)
        let text = Valuation.inventory(of: [a, b, skipped])
        XCTAssertTrue(text.contains("1. \(a.title)"))
        XCTAssertTrue(text.contains("2. \(b.title)"))
        XCTAssertFalse(text.contains("\n3. "))
        XCTAssertTrue(text.contains(Money.format(900, currency: "EUR")))
    }

    func testUnclearValueIsLeftOutOfTotalsAndBlocksBuyAdvice() throws {
        let clear = try makeFind()
        var unclearAnalysis = try demo()
        unclearAnalysis.valueConfidence = "low"
        let unclear = try makeFind(unclearAnalysis)
        let totals = Valuation.totals(of: [clear, unclear])
        XCTAssertEqual(totals.count, 1)
        XCTAssertEqual(totals.unclearCount, 1)
        XCTAssertEqual(totals.low, 180)
        unclear.appraisedValue = 400
        XCTAssertEqual(Valuation.totals(of: [clear, unclear]).count, 2)
        XCTAssertEqual(Valuation.recommendation(for: unclearAnalysis, asking: 20), .dontBuyUnclear)
    }

    func testRecommendationIsOneClearStep() throws {
        var analysis = try demo()
        XCTAssertEqual(Valuation.recommendation(for: analysis, asking: 300), .leave)
        if case .buyUpTo(let range) = Valuation.recommendation(for: analysis, asking: 100) {
            XCTAssertEqual(range.low, 180)
            XCTAssertEqual(range.high, 260)
        } else {
            XCTFail("Flohmarkt unter dem Wert sollte eine Kaufgrenze nennen")
        }
        analysis.value = PriceEstimate(low: 400, typical: 600, high: 900)
        if case .askExpert = Valuation.recommendation(for: analysis, asking: 0) {} else { XCTFail("Gutachter erwartet") }
        analysis = try demo()
        analysis.valueConfidence = "high"
        analysis.selling.bestChannel = "keep"
        XCTAssertEqual(Valuation.recommendation(for: analysis, asking: 0), .keep)
    }
}
