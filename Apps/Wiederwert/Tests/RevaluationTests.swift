import XCTest
@testable import Wiederwert

/// FM1: Ein anderer Zustand lässt den alten Preis nicht unkommentiert stehen, und die App erfindet keine neue Zahl.
/// FM2: Bei unsicherer Marke liest das iPhone das Etikett; nur bestätigter Text geht in die neue Auswertung.
final class RevaluationTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        var analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        analysis.condition.grade = "very_good"
        return analysis
    }

    // MARK: FM1

    func testOtherGradeShowsHintAndKeepsPrice() throws {
        let analysis = try demo()
        XCTAssertNil(Revaluation.hint(analysis))
        let worn = FactPick.withCondition(analysis, grade: "poor")
        XCTAssertEqual(worn.price, analysis.price, "keine erfundene Zahl")
        let hint = try XCTUnwrap(Revaluation.hint(worn))
        XCTAssertTrue(hint.contains(T("condition.very_good")))
        XCTAssertTrue(hint.contains(T("condition.poor")))
        XCTAssertEqual(DraftText.priceDetails(worn, date: .now, ownSales: 0).first, hint)
    }

    /// Mehrmals gewechselt gilt der Preis weiter für die erste Stufe; zurück auf sie ist alles wie vorher.
    func testSeveralChangesAndBack() throws {
        let analysis = try demo()
        let twice = FactPick.withCondition(FactPick.withCondition(analysis, grade: "poor"), grade: "good")
        XCTAssertEqual(Revaluation.pricedGrade(twice), "very_good")
        XCTAssertEqual(FactPick.withCondition(twice, grade: "very_good"), analysis)
    }

    func testHintSurvivesSavingAndOldDataLoads() throws {
        let worn = FactPick.withCondition(try demo(), grade: "poor")
        let data = try JSONEncoder().encode(worn)
        XCTAssertEqual(try JSONDecoder().decode(ResaleAnalysis.self, from: data), worn)
        var old = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertNotNil(old.removeValue(forKey: "priced_grade"))
        let loaded = try JSONDecoder().decode(ResaleAnalysis.self, from: JSONSerialization.data(withJSONObject: old))
        XCTAssertNil(Revaluation.hint(loaded))
    }

    func testOwnPriceNeedsNoHint() {
        XCTAssertTrue(Revaluation.concerns(nil, preselected: false))
        XCTAssertTrue(Revaluation.concerns(PriceDecision(askingPrice: 30, origin: .chosen), preselected: false))
        XCTAssertTrue(Revaluation.concerns(PriceDecision(askingPrice: 30, origin: .own), preselected: true))
        for origin in [PriceOrigin.own, .lastSale, .none] {
            XCTAssertFalse(Revaluation.concerns(PriceDecision(askingPrice: 30, origin: origin), preselected: false), origin.rawValue)
        }
    }

    func testStackItem() throws {
        let item = ClosetItem(analysis: FactPick.withCondition(try demo(), grade: "poor"), photo: nil, strategy: .fair)
        XCTAssertTrue(Revaluation.concerns(item, showPrice: true))
        PriceStep.apply(PriceDecision(askingPrice: 12, origin: .own), to: item)
        XCTAssertFalse(Revaluation.concerns(item, showPrice: true))
        PriceStep.apply(PriceDecision(askingPrice: 12, origin: .chosen), to: item)
        XCTAssertTrue(Revaluation.concerns(item, showPrice: true))
        item.stage = .listed
        XCTAssertFalse(Revaluation.concerns(item, showPrice: true))
    }

    /// Nur mit einer echten neuen Auswertung, und nie so, dass ein bewusst abgelegtes Teil doppelt entsteht.
    func testWhenOffered() {
        XCTAssertTrue(Revaluation.isOffered(canReanalyze: true, isSaved: false, autoSaved: false))
        XCTAssertTrue(Revaluation.isOffered(canReanalyze: true, isSaved: true, autoSaved: true))
        XCTAssertFalse(Revaluation.isOffered(canReanalyze: true, isSaved: true, autoSaved: false))
        XCTAssertFalse(Revaluation.isOffered(canReanalyze: false, isSaved: false, autoSaved: false))
    }

    func testSendsOnlyWhatTheSellerChanged() {
        XCTAssertEqual(Revaluation.additions(size: " M ", grade: "poor", original: "very_good"),
                       [T("correct.size"): "M", T("correct.condition"): T("condition.poor")])
        XCTAssertEqual(Revaluation.additions(size: "", grade: "very_good", original: "very_good"), [:])
        XCTAssertEqual(Revaluation.additions(size: "", grade: nil, original: "very_good"), [:])
    }

    // MARK: FM2

    func testLabelIsAskedOnlyForUnsureOrMissingBrand() throws {
        var analysis = try demo()
        analysis.item.brand = "Lindholm"
        analysis.brandConfidence = "high"
        XCTAssertFalse(LabelText.isAsked(analysis, confirmed: []))
        analysis.brandConfidence = "low"
        XCTAssertTrue(LabelText.isAsked(analysis, confirmed: []))
        XCTAssertFalse(LabelText.isAsked(analysis, confirmed: ["brand"]))
        XCTAssertFalse(LabelText.isAsked(analysis, confirmed: [FactPick.noneID(.brand)]))
        analysis.brandConfidence = "high"
        analysis.item.brand = " "
        XCTAssertTrue(LabelText.isAsked(analysis, confirmed: []))
        analysis.priceSource = ManualItem.source
        XCTAssertFalse(LabelText.isAsked(analysis, confirmed: []), "selbst ausgefüllt")
    }

    func testLabelLines() {
        XCTAssertEqual(LabelText.joined([" LEVI'S ", "", "W32 L34", "Levi's", "100% Cotton"]), "LEVI'S, W32 L34, 100% Cotton")
        XCTAssertEqual(LabelText.joined([]), "")
        let long = LabelText.joined((0..<60).map { "Zeile \($0)" })
        XCTAssertLessThanOrEqual(long.count, LabelText.limit)
        XCTAssertFalse(long.hasSuffix(","))
        XCTAssertEqual(LabelText.additions("  "), [:])
        XCTAssertEqual(LabelText.additions(" COS "), [T("label.field"): "COS"])
    }

    func testReadsNothingFromBrokenPhoto() {
        XCTAssertEqual(LabelText.read(Data([1, 2, 3])), "")
    }
}
