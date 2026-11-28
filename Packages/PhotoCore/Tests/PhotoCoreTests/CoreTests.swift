import XCTest
@testable import PhotoCore

final class StreakTests: XCTestCase {
    let calendar = Calendar(identifier: .gregorian)

    func day(_ offset: Int, from now: Date) -> Date {
        calendar.date(byAdding: .day, value: offset, to: now)!
    }

    func testEmpty() {
        let result = Streaks.compute(dates: [], calendar: calendar)
        XCTAssertEqual(result.current, 0)
        XCTAssertEqual(result.best, 0)
    }

    func testCurrentIncludesYesterdayWhenTodayMissing() {
        let now = Date()
        let dates = [day(-1, from: now), day(-2, from: now), day(-3, from: now), day(-6, from: now)]
        let result = Streaks.compute(dates: dates, now: now, calendar: calendar)
        XCTAssertEqual(result.current, 3)
        XCTAssertEqual(result.best, 3)
    }

    func testBrokenStreak() {
        let now = Date()
        let dates = [day(-3, from: now), day(-4, from: now), day(-5, from: now), day(-6, from: now)]
        let result = Streaks.compute(dates: dates, now: now, calendar: calendar)
        XCTAssertEqual(result.current, 0)
        XCTAssertEqual(result.best, 4)
    }

    func testMultipleEntriesSameDay() {
        let now = Date()
        let result = Streaks.compute(dates: [now, now, day(-1, from: now)], now: now, calendar: calendar)
        XCTAssertEqual(result.current, 2)
    }
}

final class AgeGateTests: XCTestCase {
    func testAdult() {
        let year = Calendar.current.component(.year, from: .now)
        XCTAssertTrue(AgeGate.isOldEnough(birthYear: year - 30, minimumAge: 18))
        XCTAssertTrue(AgeGate.isOldEnough(birthYear: year - 18, minimumAge: 18))
        XCTAssertFalse(AgeGate.isOldEnough(birthYear: year - 17, minimumAge: 18))
    }
}

final class AnswersTests: XCTestCase {
    func testTypedAccess() {
        var answers = OnboardingAnswers()
        answers["weight"] = "72.5"
        answers["year"] = "1995"
        answers["allergies"] = "nuts,milk"
        XCTAssertEqual(answers.double("weight"), 72.5)
        XCTAssertEqual(answers.int("year"), 1995)
        XCTAssertEqual(answers.int("weight"), 72)
        XCTAssertEqual(answers.list("allergies"), ["nuts", "milk"])
        XCTAssertEqual(answers.list("missing"), [])
    }
}

final class AnalysisClientTests: XCTestCase {
    struct Sample: Decodable { let name: String }

    func testDemoModeReturnsSample() async throws {
        let client = AnalysisClient(appID: "x", proxy: ProxyConfig(baseURL: nil, sharedSecret: ""), demoResult: Data(#"{"name":"Demo"}"#.utf8))
        XCTAssertTrue(client.isDemo)
        let result = try await client.analyze(Sample.self, imageJPEG: Data())
        XCTAssertEqual(result.name, "Demo")
    }

    func testNotConfiguredWithoutDemo() async {
        let client = AnalysisClient(appID: "x", proxy: ProxyConfig(baseURL: nil, sharedSecret: ""))
        do {
            _ = try await client.analyze(Sample.self, imageJPEG: Data())
            XCTFail("expected error")
        } catch {
            XCTAssertEqual(error as? AnalysisError, .notConfigured)
        }
    }
}

final class PriceTests: XCTestCase {
    func testNormalizedOrdersAndClamps() {
        let estimate = PriceEstimate(low: 30, typical: -5, high: 12, currency: "eur").normalized
        XCTAssertEqual(estimate.low, 0)
        XCTAssertEqual(estimate.typical, 12)
        XCTAssertEqual(estimate.high, 30)
        XCTAssertEqual(estimate.currency, "EUR")
        XCTAssertTrue(PriceEstimate(low: 0, typical: 0, high: 0).isZero)
    }

    func testStrategyAndListingPrice() {
        let estimate = PriceEstimate(low: 18, typical: 25, high: 34)
        XCTAssertEqual(estimate.price(for: .quick), 18)
        XCTAssertEqual(estimate.price(for: .patient), 34)
        // 25 € + 10 % Verhandlungsspielraum = 27,5 → auf 5er gerundet
        XCTAssertEqual(estimate.listingPrice(for: .fair), 30)
    }

    func testFriendlyRounding() {
        XCTAssertEqual(Money.roundedToFriendly(7.4), 7)
        XCTAssertEqual(Money.roundedToFriendly(43), 45)
        XCTAssertEqual(Money.roundedToFriendly(234), 230)
        XCTAssertEqual(Money.roundedToFriendly(1234), 1250)
        XCTAssertEqual(Money.roundedToFriendly(-3), 0)
    }

    func testQuoteDecodesFromProxyFormat() throws {
        let json = #"{"marketplace":"vinted","low":10,"typical":14,"high":20,"sell_days":6,"note":"x"}"#
        let quote = try JSONDecoder().decode(MarketQuote.self, from: Data(json.utf8))
        XCTAssertEqual(quote.sellDays, 6)
        XCTAssertEqual(quote.estimate(currency: "EUR").typical, 14)
    }

    func testMoneyFormatting() {
        let german = Locale(identifier: "de_DE")
        XCTAssertEqual(Money.format(24, currency: "EUR", locale: german).replacingOccurrences(of: "\u{00A0}", with: " "), "24 €")
        XCTAssertEqual(Money.range(PriceEstimate(low: 18, typical: 25, high: 30), locale: german).replacingOccurrences(of: "\u{00A0}", with: " "), "18–30 €")
    }
}

final class MarketplaceTests: XCTestCase {
    func testSearchLinks() {
        XCTAssertEqual(Marketplaces.vinted.searchURL(for: "Levi's 501 Jeans")?.absoluteString,
                       "https://www.vinted.de/catalog?search_text=Levi%27s%20501%20Jeans")
        XCTAssertEqual(Marketplaces.kleinanzeigen.searchURL(for: "Levi's 501 Jeans")?.absoluteString,
                       "https://www.kleinanzeigen.de/s-levi-s-501-jeans/k0")
        XCTAssertNil(Marketplaces.ebay.searchURL(for: "   "))
        XCTAssertNotNil(Marketplaces.ebay.searchURL(for: "Größe M & mehr"))
    }

    func testPayout() {
        XCTAssertEqual(Marketplaces.vinted.payout(price: 20), 20)
        XCTAssertEqual(Marketplaces.cardmarket.payout(price: 100), 95, accuracy: 0.001)
        XCTAssertEqual(Marketplaces.cardmarket.payout(price: 1, shippingPaidBySeller: 5), 0)
        XCTAssertNil(Marketplaces.find("gibtsnicht"))
        XCTAssertEqual(Marketplaces.find("Vinted")?.id, "vinted")
    }
}

final class AnalysisErrorTests: XCTestCase {
    func testEveryErrorHasText() {
        for error in [AnalysisError.notConfigured, .offline, .rateLimited, .server(retryable: true), .unreadable] {
            XCTAssertFalse((error.errorDescription ?? "").isEmpty)
        }
    }
}
