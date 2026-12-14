import XCTest
@testable import Preiswacht

final class PreiswachtTests: XCTestCase {
    func testNumberParsing() {
        XCTAssertEqual(PriceParser.number("1.299,00 €"), 1299.0)
        XCTAssertEqual(PriceParser.number("1,299.00"), 1299.0)
        XCTAssertEqual(PriceParser.number("19,99"), 19.99)
        XCTAssertEqual(PriceParser.number("19.99"), 19.99)
        XCTAssertEqual(PriceParser.number("1.299"), 1299.0)
        XCTAssertEqual(PriceParser.number("299"), 299.0)
        XCTAssertNil(PriceParser.number("gratis"))
    }

    func testJSONLDOffer() {
        let html = """
        <html><head><script type="application/ld+json">
        {"@context":"https://schema.org","@type":"Product","name":"Kaffeevollautomat X","offers":{"@type":"Offer","price":"449.00","priceCurrency":"EUR"}}
        </script></head></html>
        """
        let f = PriceParser.extract(html: html)
        XCTAssertEqual(f?.price, 449.0)
        XCTAssertEqual(f?.currency, "EUR")
        XCTAssertEqual(f?.title, "Kaffeevollautomat X")
    }

    func testJSONLDGraphAndOfferList() {
        let html = """
        <script type='application/ld+json'>{"@graph":[{"@type":"WebPage"},{"@type":["Product"],"name":"Rad",
        "offers":[{"price":899,"priceCurrency":"EUR"},{"price":849.5,"priceCurrency":"EUR"}]}]}</script>
        """
        XCTAssertEqual(PriceParser.extract(html: html)?.price, 849.5)
    }

    func testMetaFallback() {
        let html = #"<meta property="og:title" content="Kinderwagen"><meta property="product:price:amount" content="379,90"><meta property="product:price:currency" content="EUR">"#
        let f = PriceParser.extract(html: html)
        XCTAssertEqual(f?.price, 379.9)
        XCTAssertEqual(f?.title, "Kinderwagen")
    }

    func testItempropFallbackAndNone() {
        XCTAssertEqual(PriceParser.extract(html: #"<span itemprop="price" content="12.49">12,49 €</span>"#)?.price, 12.49)
        XCTAssertNil(PriceParser.extract(html: "<html><body>Kein Preis</body></html>"))
    }

    func testSuggestedTargetAndFill() {
        XCTAssertEqual(PriceRules.suggestedTarget(299), 269)
        XCTAssertEqual(PriceRules.suggestedTarget(9.99), 8.9, accuracy: 0.001)
        XCTAssertEqual(PriceRules.fill(current: 100, target: 100), 1)
        XCTAssertEqual(PriceRules.fill(current: 150, target: 100), 0)
        XCTAssertEqual(PriceRules.fill(current: 125, target: 100), 0.5, accuracy: 0.001)
        XCTAssertEqual(PriceRules.gap(current: 120, target: 100), 20)
        XCTAssertEqual(PriceRules.gap(current: 90, target: 100), 0)
    }

    func testAlertReachedOnlyOncePerPrice() {
        let w = Watch(title: "Kopfhörer", shop: "laden", price: 299, source: .manual, targetPrice: 270)
        XCTAssertNil(PriceRules.alert(for: w, newPrice: 280))
        XCTAssertEqual(PriceRules.alert(for: w, newPrice: 269), .reached(price: 269))
        w.notifiedPrice = 269
        XCTAssertNil(PriceRules.alert(for: w, newPrice: 269))
        XCTAssertEqual(PriceRules.alert(for: w, newPrice: 259), .reached(price: 259))
    }

    func testAlertAfterPurchaseRespectsDeadline() {
        let now = Date()
        let w = Watch(title: "Sauger", shop: "x", price: 400, source: .web, now: now)
        w.purchasedAt = now
        w.purchasePrice = 400
        w.deadline = now.addingTimeInterval(14 * 86400)
        XCTAssertEqual(PriceRules.alert(for: w, newPrice: 360, now: now), .droppedAfterPurchase(price: 360, saving: 40))
        XCTAssertNil(PriceRules.alert(for: w, newPrice: 360, now: now.addingTimeInterval(15 * 86400)))
        XCTAssertNil(PriceRules.alert(for: w, newPrice: 410, now: now))
    }

    func testFreeLimitAndURL() {
        XCTAssertTrue(PriceRules.canAdd(activeCount: 2, hasAccess: false))
        XCTAssertFalse(PriceRules.canAdd(activeCount: 3, hasAccess: false))
        XCTAssertTrue(PriceRules.canAdd(activeCount: 30, hasAccess: true))
        XCTAssertEqual(PriceRules.normalizedURL("Schau mal: https://www.example.de/p/123 super")?.host(), "www.example.de")
        XCTAssertNil(PriceRules.normalizedURL("kein link"))
        XCTAssertEqual(PriceRules.shortHost("www.example.de"), "example.de")
    }

    func testTrendAndDue() {
        let w = Watch(title: "A", shop: "", price: 100, source: .web)
        w.add(price: 90, source: .web, at: Date().addingTimeInterval(10))
        XCTAssertEqual(w.trend, .down)
        XCTAssertEqual(w.lowest, 90)
        XCTAssertTrue(PriceRules.isDue(lastCheck: nil))
        XCTAssertFalse(PriceRules.isDue(lastCheck: Date()))
    }

    func testTagReadingTitle() {
        let r = TagReading(is_offer: true, product: "WH-1000XM5", brand: "Sony", shop: "", price: 299, currency: "EUR",
                           old_price: 0, url: "", confidence: "high", note: "")
        XCTAssertEqual(r.title, "Sony WH-1000XM5")
    }
}
