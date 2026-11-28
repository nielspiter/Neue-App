import XCTest
import PhotoCore
@testable import Wiederwert

final class WiederwertTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.markets.count, 3)
        XCTAssertEqual(analysis.condition.stars, 4)
        XCTAssertFalse(analysis.listing.title.isEmpty)
    }

    func testRecommendedMarketComesFirst() throws {
        var analysis = try demo()
        analysis.bestMarket = "kleinanzeigen"
        let ordered = Selling.orderedMarkets(analysis).map(\.marketplace)
        XCTAssertEqual(ordered, ["kleinanzeigen", "vinted", "ebay"])
    }

    func testEstimateFallsBackToGeneralPrice() throws {
        let analysis = try demo()
        XCTAssertEqual(Selling.estimate(for: analysis, marketplace: "kleinanzeigen").typical, 25)
        XCTAssertEqual(Selling.estimate(for: analysis, marketplace: "unbekannt").typical, 30)
    }

    func testUnusableWithoutPriceOrItem() throws {
        var analysis = try demo()
        analysis.isFashionItem = false
        XCTAssertFalse(analysis.isUsable)
    }

    func testCurrencySymbolAndLinks() {
        XCTAssertEqual(Selling.symbol(for: "EUR"), "€")
        XCTAssertEqual(Selling.symbol(for: "CHF"), "CHF")
        XCTAssertNotNil(Selling.sellURL(for: "vinted"))
        XCTAssertNil(Selling.sellURL(for: "unbekannt"))
    }

    func testVerdictThresholds() throws {
        var analysis = try demo()
        analysis.price = PriceEstimate(low: 20, typical: 30, high: 40)
        XCTAssertEqual(SellVerdict.judge(analysis), .worthIt)
        analysis.price = PriceEstimate(low: 5, typical: 8, high: 10)
        XCTAssertEqual(SellVerdict.judge(analysis), .bundle)
        analysis.price = PriceEstimate(low: 1, typical: 3, high: 4)
        XCTAssertEqual(SellVerdict.judge(analysis), .donate)
    }

    func testOftenFakedBrands() {
        XCTAssertTrue(Selling.isOftenFaked(brand: "Louis Vuitton"))
        XCTAssertTrue(Selling.isOftenFaked(brand: "", title: "Moncler Daunenjacke"))
        XCTAssertFalse(Selling.isOftenFaked(brand: "Esprit", title: "Esprit Pullover"))
    }

    func testConfidenceDropsWithoutBrand() throws {
        var analysis = try demo()
        analysis.brandConfidence = "high"
        analysis.note = ""
        analysis.item.brand = "Levi's"
        XCTAssertEqual(Selling.confidence(of: analysis), .high)
        analysis.item.brand = ""
        XCTAssertNotEqual(Selling.confidence(of: analysis), .high)
    }
}
