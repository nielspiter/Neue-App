import XCTest
import PhotoCore
@testable import Kaufradar

final class KaufradarTests: XCTestCase {
    private func demo() throws -> BargainAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoOffer", withExtension: "json"))
        return try JSONDecoder().decode(BargainAnalysis.self, from: Data(contentsOf: url))
    }

    private let market = PriceEstimate(low: 95, typical: 115, high: 135, currency: "EUR")

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertTrue(analysis.seenPrice.isKnown)
        XCTAssertEqual(analysis.resale.count, 3)
        XCTAssertEqual(analysis.checks.count, 4)
    }

    func testUnusableWithoutItem() throws {
        var analysis = try demo()
        analysis.isItem = false
        XCTAssertFalse(analysis.isUsable)
    }

    func testVerdictZones() {
        XCTAssertEqual(Deal.verdict(asking: 80, market: market), .good)
        XCTAssertEqual(Deal.verdict(asking: 115, market: market), .good)
        XCTAssertEqual(Deal.verdict(asking: 120, market: market), .fair)
        XCTAssertEqual(Deal.verdict(asking: 160, market: market), .pricey)
        XCTAssertEqual(Deal.verdict(asking: 0, market: market), .unknown)
        // Unsichere Erkennung: nie "guter Preis".
        XCTAssertEqual(Deal.verdict(asking: 80, market: market, confidence: "low"), .uncertain)
        XCTAssertTrue(Deal.isBelowQuickSale(asking: 80, market: market))
    }

    func testScoreIsBounded() {
        XCTAssertEqual(Deal.score(asking: 115, market: market), 60)
        XCTAssertEqual(Deal.score(asking: 10, market: market), 100)
        XCTAssertEqual(Deal.score(asking: 1000, market: market), 0)
        XCTAssertGreaterThan(Deal.score(asking: 90, market: market), Deal.score(asking: 130, market: market))
    }

    func testOpeningOfferNeverAboveAskingOrMarket() {
        // 15 % unter 120 = 102, gerundet auf 100.
        XCTAssertEqual(Deal.openingOffer(asking: 120, market: market), 100)
        // Zu teuer: höchstens der übliche Marktwert.
        XCTAssertEqual(Deal.openingOffer(asking: 300, market: market), 110)
        XCTAssertEqual(Deal.roundDown(137), 130)
        // Schnäppchen: nie über dem verlangten Preis.
        XCTAssertEqual(Deal.openingOffer(asking: 60, market: market), 60)
    }

    func testWalkAwayDependsOnPurpose() throws {
        let analysis = try demo()
        let own = Deal.walkAway(asking: 120, analysis: analysis, purpose: .own)
        let resale = Deal.walkAway(asking: 120, analysis: analysis, purpose: .resale)
        XCTAssertEqual(own, 115)
        XCTAssertLessThan(resale, own)
        XCTAssertGreaterThanOrEqual(resale, Deal.openingOffer(asking: 120, market: analysis.market))
    }

    func testResaleOptionsBestFirst() throws {
        let analysis = try demo()
        let options = Deal.resaleOptions(analysis, buyPrice: 100)
        XCTAssertEqual(options.first?.quote.marketplace, "ebay")
        XCTAssertEqual(options.first?.profit, 20)
    }

    func testConditionShiftsRange() {
        let worse = Deal.adjusted(market, from: "good", to: "poor")
        let better = Deal.adjusted(market, from: "good", to: "new")
        XCTAssertLessThan(worse.typical, market.typical)
        XCTAssertGreaterThan(better.typical, market.typical)
        XCTAssertEqual(Deal.adjusted(market, from: "good", to: "good"), market)
    }

    func testFraudSignalsFromListingText() {
        let signals = Deal.fraudSignals(listingText: "Nur Vorkasse, Versand aus dem Ausland. Schreib mir auf WhatsApp", asking: 100, market: market)
        XCTAssertEqual(signals, [.prepayment, .abroad, .offPlatform])
        XCTAssertEqual(Deal.fraudSignals(listingText: "Abholung in Köln", asking: 40, market: market), [.tooCheap])
        XCTAssertTrue(Deal.fraudSignals(listingText: "", asking: 100, market: market).isEmpty)
    }

    func testNextStepNamesOffer() {
        XCTAssertTrue(Deal.nextStep(verdict: .fair, offer: 100, currency: "EUR").contains("100"))
        XCTAssertFalse(Deal.nextStep(verdict: .good, offer: 100, currency: "EUR").contains("100"))
    }

    func testSuspiciouslyCheap() {
        XCTAssertTrue(Deal.isSuspiciouslyCheap(asking: 40, market: market))
        XCTAssertFalse(Deal.isSuspiciouslyCheap(asking: 80, market: market))
        XCTAssertFalse(Deal.isSuspiciouslyCheap(asking: 0, market: market))
    }

    func testParsePrice() {
        XCTAssertEqual(Deal.parsePrice("45"), 45)
        XCTAssertEqual(Deal.parsePrice("45,50"), 45.5)
        XCTAssertEqual(Deal.parsePrice(" 12 € "), 12)
        XCTAssertNil(Deal.parsePrice("abc"))
        XCTAssertNil(Deal.parsePrice(""))
        XCTAssertEqual(Deal.fieldText(40), "40")
    }

    func testMessageMentionsOfferAndReason() {
        let text = Deal.message(tone: .friendly, verdict: .fair, title: "Lampe", offer: 30, currency: "EUR", points: ["Kratzer"])
        XCTAssertTrue(text.contains("Lampe"))
        XCTAssertTrue(text.contains("30"))
        XCTAssertTrue(text.contains("Kratzer"))
        let steal = Deal.message(tone: .direct, verdict: .good, title: "Lampe", offer: 30, currency: "EUR", points: [])
        XCTAssertFalse(steal.contains("30"))
    }

    @MainActor
    func testSummaryCountsSavingsAndFlips() throws {
        let analysis = try demo()
        let kept = Find(analysis: analysis, photo: nil, askingPrice: 120, offerPrice: 100)
        kept.status = .kept
        kept.paidPrice = 95
        let flipped = Find(analysis: analysis, photo: nil, askingPrice: 120, offerPrice: 100)
        flipped.status = .resold
        flipped.paidPrice = 100
        flipped.soldPrice = 130
        let open = Find(analysis: analysis, photo: nil, askingPrice: 120, offerPrice: 100)
        let summary = Deal.summary(of: [kept, flipped, open])
        XCTAssertEqual(summary.boughtCount, 2)
        XCTAssertEqual(summary.openCount, 1)
        XCTAssertEqual(summary.saved, 35)
        XCTAssertEqual(summary.flipProfit, 30)
        XCTAssertEqual(summary.flipCount, 1)
        XCTAssertEqual(Deal.nextUp([kept, flipped, open])?.status, .watching)
    }
}
