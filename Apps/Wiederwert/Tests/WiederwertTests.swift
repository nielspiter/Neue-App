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
}
