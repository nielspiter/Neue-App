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

    func testShippingCountsForTargetAndGap() {
        XCTAssertEqual(PriceRules.total(price: 100, shipping: 4.99) ?? 0, 104.99, accuracy: 0.001)
        XCTAssertEqual(PriceRules.total(price: 100, shipping: nil), 100)
        XCTAssertNil(PriceRules.total(price: nil, shipping: 5))
        let w = Watch(title: "Mixer", shop: "laden", price: 110, source: .manual, targetPrice: 100, shipping: 5.95)
        XCTAssertEqual(w.currentTotal ?? 0, 115.95, accuracy: 0.001)
        XCTAssertEqual(PriceRules.gap(current: w.currentTotal, target: w.targetPrice) ?? 0, 15.95, accuracy: 0.001)
        // 97 € + 5,95 € Versand liegt über 100 €: noch kein Treffer.
        XCTAssertNil(PriceRules.alert(for: w, newPrice: 97))
        XCTAssertEqual(PriceRules.alert(for: w, newPrice: 94), .reached(price: 99.95))
        // Vorschlag ohne eigenen Wunschpreis rechnet den Versand mit ein.
        XCTAssertEqual(Watch(title: "B", shop: "", price: 290, source: .manual, shipping: 10).targetPrice, 270)
    }

    func testShippingInputAndQuickTargets() {
        XCTAssertEqual(PriceRules.shippingValue("4,99"), 4.99)
        XCTAssertEqual(PriceRules.shippingValue("0"), 0)
        XCTAssertEqual(PriceRules.shippingValue("0,00"), 0)
        XCTAssertNil(PriceRules.shippingValue(""))
        // Seit Runde 16 heißt „frei“ ausdrücklich kostenlos; mit einer Bedingung bleibt es offen.
        XCTAssertEqual(PriceRules.shippingValue("frei"), 0)
        XCTAssertNil(PriceRules.shippingValue("frei ab 50 €"))
        XCTAssertEqual(PriceRules.target(from: 200, percentOff: 0.05), 190)
        XCTAssertEqual(PriceRules.target(from: 199.99, percentOff: 0.10), 179.99, accuracy: 0.001)
        XCTAssertEqual(PriceRules.target(from: 80, percentOff: 0.15), 68)
    }

    func testJSONLDShipping() {
        let html = """
        <script type="application/ld+json">{"@type":"Product","name":"Lampe","offers":{"@type":"Offer","price":"59.90","priceCurrency":"EUR",
        "shippingDetails":[{"@type":"OfferShippingDetails","shippingRate":{"@type":"MonetaryAmount","value":"4.95","currency":"EUR"}},
        {"@type":"OfferShippingDetails","shippingRate":{"@type":"MonetaryAmount","value":6.5,"currency":"EUR"}}]}}</script>
        """
        let f = PriceParser.extract(html: html)
        XCTAssertEqual(f?.price, 59.9)
        XCTAssertEqual(f?.shipping, 4.95)
        let free = #"<script type="application/ld+json">{"@type":"Product","offers":{"price":10,"shippingDetails":{"shippingRate":{"value":0}}}}</script>"#
        XCTAssertEqual(PriceParser.extract(html: free)?.shipping, 0)
        XCTAssertNil(PriceParser.extract(html: #"<span itemprop="price" content="12.49"></span>"#)?.shipping)
    }

    func testStatsAndDeviation() {
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let w = Watch(title: "TV", shop: "", price: 500, source: .web, now: start)
        w.add(price: 400, source: .web, at: start.addingTimeInterval(86400))
        w.add(price: 600, source: .web, at: start.addingTimeInterval(2 * 86400))
        w.add(price: 400, source: .web, at: start.addingTimeInterval(3 * 86400))
        w.add(price: 450, source: .web, at: start.addingTimeInterval(4 * 86400))
        let s = w.stats
        XCTAssertEqual(s?.average ?? 0, 470, accuracy: 0.001)
        XCTAssertEqual(s?.lowest, 400)
        XCTAssertEqual(s?.highest, 600)
        XCTAssertEqual(s?.count, 5)
        // Bei gleichem Tiefstpreis zählt der jüngste.
        XCTAssertEqual(s?.lowestDate, start.addingTimeInterval(3 * 86400))
        XCTAssertEqual(PriceRules.deviation(current: 423, average: 470) ?? 0, -0.1, accuracy: 0.001)
        XCTAssertNil(PriceRules.deviation(current: nil, average: 470))
        XCTAssertNil(PriceRules.stats([]))
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        XCTAssertEqual(PriceRules.daysSince(start, now: start.addingTimeInterval(3 * 86400), calendar: cal), 3)
        XCTAssertEqual(PriceRules.daysSince(start, now: start, calendar: cal), 0)
    }

    func testMarksSinceKeepsStartingStep() {
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let marks = [PriceMark(date: start, price: 100, source: .web),
                     PriceMark(date: start.addingTimeInterval(10 * 86400), price: 90, source: .web),
                     PriceMark(date: start.addingTimeInterval(40 * 86400), price: 80, source: .web)]
        let cut = start.addingTimeInterval(20 * 86400)
        let out = PriceRules.marks(marks, since: cut)
        XCTAssertEqual(out.map(\.price), [90, 80])
        XCTAssertEqual(out.first?.date, cut)
        XCTAssertEqual(PriceRules.marks(marks, since: nil).count, 3)
    }
}
