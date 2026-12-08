import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0156: Sicherheitsstufe am Preis höchstens „mittel“, mit dem Grund, der die Stufe erklärt; Quelle unterscheidet
/// Tabelle und KI; „keine Mängel“ nicht bei „neu mit Etikett“.
final class WW0156PriceHonestyTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    func testNieRechtSicherAmPreis() throws {
        var analysis = try demo()
        analysis.brandConfidence = "high"
        analysis.note = ""
        analysis.price.low = 20; analysis.price.typical = 24; analysis.price.high = 28
        let (level, reason) = Selling.priceConfidence(of: analysis)
        XCTAssertNotEqual(level, .high)
        if Selling.confidence(of: analysis) == .high { XCTAssertEqual(reason, T("confidence.reason.rough")) }
    }

    func testGrundErklaertDieStufe() throws {
        var analysis = try demo()
        analysis.brandConfidence = "high"
        analysis.note = ""
        analysis.price.low = 10; analysis.price.typical = 25; analysis.price.high = 40
        XCTAssertEqual(Selling.priceConfidence(of: analysis).1, T("confidence.reason.wide"))
    }

    func testQuelleTabelleOderKI() {
        let now = Date(timeIntervalSince1970: 1_796_731_200)
        let utc = TimeZone(identifier: "UTC")!
        let table = PriceStep.sourceLine(date: now, ownSales: 0, fromTable: true, locale: Locale(identifier: "de_DE"), timeZone: utc)
        let model = PriceStep.sourceLine(date: now, ownSales: 0, fromTable: false, locale: Locale(identifier: "de_DE"), timeZone: utc)
        XCTAssertNotEqual(table, model)
        XCTAssertTrue(table.contains("29") && model.contains("29"), "Stand der Richtwerte genannt")
    }

    func testNeuMitEtikettOhneMaengelSatz() throws {
        var analysis = try demo()
        analysis.condition.flaws = []
        analysis.condition.grade = "new_with_tags"
        XCTAssertNil(FactPick.because(.condition, analysis: analysis, value: FactPick.gradeTitle("new_with_tags")))
    }
}
