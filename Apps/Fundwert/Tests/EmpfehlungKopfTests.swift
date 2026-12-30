import XCTest
@testable import Fundwert

/// Die eine Empfehlung oben im Ergebnis.
final class EmpfehlungKopfTests: XCTestCase {
    private func demo() throws -> AntiqueAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json"))
        return try JSONDecoder().decode(AntiqueAnalysis.self, from: Data(contentsOf: url))
    }

    /// Ein schlichtes, sicher bestimmtes Stück ohne Gutachter-Grund.
    private func plain(channel: String) throws -> AntiqueAnalysis {
        var a = try demo()
        a.appraisal.recommended = false
        a.reproductionRisk = "low"
        a.value.low = 20
        a.value.typical = 30
        a.value.high = 40
        a.valueConfidence = "high"
        a.identification = Identification(confidence: "high", reason: "")
        a.selling.bestChannel = channel
        a.clarify = nil
        return a
    }

    func testSellAndKeep() throws {
        let sell = try plain(channel: "flea_market")
        XCTAssertEqual(Valuation.headline(for: sell, klaerung: []), .sell(sell.selling.channelTitle))
        XCTAssertEqual(Valuation.headline(for: try plain(channel: "keep"), klaerung: []), .keep)
    }

    func testExpertComesFirst() throws {
        var a = try plain(channel: "flea_market")
        a.appraisal.recommended = true
        guard case .askExpert? = Valuation.headline(for: a, klaerung: []) else { return XCTFail("erst der Fachmann") }
    }

    func testNoSellingAdviceWhileSomethingNeedsClarifying() throws {
        var a = try plain(channel: "keep")
        a.clarify = ["protected_species"]
        let open = Klaerung.fuer(a)
        XCTAssertFalse(open.isEmpty)
        XCTAssertNil(Valuation.headline(for: a, klaerung: open))
        XCTAssertNil(Valuation.headline(for: a, klaerung: []), "ohne genannten Verkaufsweg kein „behalten“")
    }
}
