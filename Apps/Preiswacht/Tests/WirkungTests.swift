import XCTest
import SwiftData
@testable import Preiswacht

/// Zählt mit, was zugestellt und geplant wurde, statt echte Mitteilungen zu schicken.
private actor FakeCenter: AlertCenter {
    var allowed = true
    /// So oft schlägt die Zustellung fehl, bevor sie klappt.
    var failures = 0
    private(set) var delivered: [String] = []
    private(set) var planned: [String: Date] = [:]

    init(allowed: Bool = true, failures: Int = 0) {
        self.allowed = allowed
        self.failures = failures
    }

    func isAuthorized() async -> Bool { allowed }
    func deliver(id: String, title: String, body: String) async -> Bool {
        if failures > 0 { failures -= 1; return false }
        delivered.append(id)
        return true
    }
    func schedule(id: String, at date: Date, title: String, body: String) async { planned[id] = date }
    func removePending(prefix: String) async { planned = planned.filter { !$0.key.hasPrefix(prefix) } }
}

/// Zählt gleichzeitige Abrufe und merkt sich die Reihenfolge.
private actor Traffic {
    private(set) var order: [String] = []
    private(set) var peak = 0
    private var running = 0
    func start(_ url: String) { order.append(url); running += 1; peak = max(peak, running) }
    func end() { running -= 1 }
}

@MainActor
final class WirkungTests: XCTestCase {
    private func page(_ price: String, stock: String = "InStock") -> String {
        #"<script type="application/ld+json">{"@type":"Product","name":"Ware","offers":{"@type":"Offer","price":"\#(price)","priceCurrency":"EUR","availability":"https://schema.org/\#(stock)"}}</script>"#
    }

    private func fetcher(_ pages: [String: String]) -> PriceFetcher {
        PriceFetcher { request in
            let url = request.url!
            guard let html = pages[url.absoluteString] else { throw URLError(.notConnectedToInternet) }
            return (Data(html.utf8), HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!)
        }
    }

    private func container() throws -> ModelContainer {
        try ModelContainer(for: Watch.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    override func setUp() async throws { UserDefaults.standard.removeObject(forKey: Prefs.alarmsKey) }

    // P1: Alarm kommt sofort, genau einmal je Treffer, und wird nach einem Fehlschlag wiederholt.
    func testAlarmIsDeliveredFiveTimesInARow() async {
        let center = FakeCenter()
        for i in 0..<5 {
            let w = Watch(title: "Ware \(i)", shop: "a.example", price: 120, source: .manual, targetPrice: 100)
            await WatchService.notifyIfNeeded(w, price: 90, center: center)
            XCTAssertEqual(w.notifiedPrice, 90)
        }
        let n = await center.delivered.count
        XCTAssertEqual(n, 5)
    }

    func testFailedDeliveryIsRetriedAndCountsOnlyAfterSuccess() async {
        let center = FakeCenter(failures: 1)
        let w = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", price: 120, source: .manual, targetPrice: 100)
        let f = fetcher(["https://a.example/p": page("90.00")])
        await WatchService.check(w, fetcher: f, center: center)
        XCTAssertNil(w.notifiedPrice)
        await WatchService.check(w, fetcher: f, center: center)
        await WatchService.check(w, fetcher: f, center: center)
        let n = await center.delivered.count
        XCTAssertEqual(n, 1)
        XCTAssertEqual(w.notifiedPrice, 90)
    }

    func testAlarmFiresAgainAfterPriceWentUp() async {
        let center = FakeCenter()
        let w = Watch(title: "Ware", shop: "", price: 120, source: .manual, targetPrice: 100)
        await WatchService.notifyIfNeeded(w, price: 95, center: center)
        await WatchService.notifyIfNeeded(w, price: 130, center: center)
        await WatchService.notifyIfNeeded(w, price: 95, center: center)
        let n = await center.delivered.count
        XCTAssertEqual(n, 2)
    }

    func testNoPermissionKeepsHitOpen() async {
        let w = Watch(title: "Ware", shop: "", price: 120, source: .manual, targetPrice: 100)
        await WatchService.notifyIfNeeded(w, price: 90, center: FakeCenter(allowed: false))
        XCTAssertNil(w.notifiedPrice)
    }

    // P4: richtige Ausführung, Lieferbarkeit.
    private let twoVariants = """
    <script type="application/ld+json">{"@type":"ProductGroup","name":"Schuh","hasVariant":[
    {"@type":"Product","name":"Schuh rot","sku":"R-1001","offers":{"price":"79.00","priceCurrency":"EUR","url":"/p/schuh?farbe=rot","availability":"https://schema.org/OutOfStock"}},
    {"@type":"Product","name":"Schuh blau","sku":"B-2002","offers":{"price":"99.00","priceCurrency":"EUR","url":"/p/schuh?farbe=blau","availability":"https://schema.org/InStock"}}]}</script>
    """

    func testVariantFollowsLink() {
        let red = PriceParser.extract(html: twoVariants, url: URL(string: "https://s.example/p/schuh?farbe=rot&utm_source=x"))
        XCTAssertEqual(red?.price, 79)
        XCTAssertEqual(red?.inStock, false)
        let blue = PriceParser.extract(html: twoVariants, url: URL(string: "https://s.example/p/schuh?farbe=blau"))
        XCTAssertEqual(blue?.price, 99)
        XCTAssertEqual(blue?.needsChoice, false)
    }

    func testUnclearVariantAsksAndRemembersChoice() {
        let url = URL(string: "https://s.example/p/schuh")!
        let open = PriceParser.extract(html: twoVariants, url: url)
        XCTAssertEqual(open?.variants.map(\.price), [79, 99])
        let chosen = PriceParser.extract(html: twoVariants, url: url, variantKey: "B-2002")
        XCTAssertEqual(chosen?.price, 99)
        XCTAssertEqual(chosen?.needsChoice, false)
    }

    func testUnclearVariantNeverWritesAPrice() async {
        let w = Watch(title: "Schuh", shop: "", urlString: "https://s.example/p/schuh", price: 120, source: .manual, targetPrice: 100)
        let center = FakeCenter()
        await WatchService.check(w, fetcher: fetcher(["https://s.example/p/schuh": twoVariants]), center: center)
        XCTAssertEqual(w.marks.count, 1)
        XCTAssertEqual(w.lastError, "variants")
        let n = await center.delivered.count
        XCTAssertEqual(n, 0)
    }

    func testSoldOutPriceDoesNotRing() async {
        let w = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", price: 120, source: .manual, targetPrice: 100)
        let center = FakeCenter()
        await WatchService.check(w, fetcher: fetcher(["https://a.example/p": page("80.00", stock: "OutOfStock")]), center: center)
        XCTAssertTrue(w.isSoldOut)
        var n = await center.delivered.count
        XCTAssertEqual(n, 0)
        await WatchService.check(w, fetcher: fetcher(["https://a.example/p": page("80.00")]), center: center)
        n = await center.delivered.count
        XCTAssertEqual(n, 1)
    }

    func testSameWareFromSeveralSellersTakesCheapestAvailable() {
        let html = """
        <script type="application/ld+json">{"@type":"Product","name":"TV","sku":"TV-55","offers":{"@type":"AggregateOffer","lowPrice":"400","highPrice":"520","offers":[
        {"price":"400","seller":{"name":"A"},"url":"https://a.example","availability":"OutOfStock"},
        {"price":"450","seller":{"name":"B"},"url":"https://b.example","availability":"InStock"},
        {"price":"520","seller":{"name":"C"},"url":"https://c.example"}]}}</script>
        """
        let f = PriceParser.extract(html: html, url: URL(string: "https://v.example/tv"))
        XCTAssertEqual(f?.price, 450)
        XCTAssertEqual(f?.needsChoice, false)
    }

    // P5: 20 Wachen, älteste zuerst, höchstens drei gleichzeitig; Abbruch ist kein Netzfehler.
    func testTwentyWatchesOldestFirstThreeAtATime() async {
        let now = Date()
        let watches = (0..<20).map { i -> Watch in
            let w = Watch(title: "W\(i)", shop: "", urlString: "https://a.example/\(i)", price: 10, source: .manual, targetPrice: 1)
            w.lastCheck = now.addingTimeInterval(TimeInterval(-7200 - i * 60))
            return w
        }
        let traffic = Traffic()
        let html = page("9.00")
        let f = PriceFetcher { request in
            let url = request.url!
            await traffic.start(url.absoluteString)
            try await Task.sleep(nanoseconds: 5_000_000)
            await traffic.end()
            return (Data(html.utf8), HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!)
        }
        var saves = 0
        let n = await WatchService.checkAll(watches, fetcher: f, center: FakeCenter()) { saves += 1 }
        XCTAssertEqual(n, 20)
        XCTAssertEqual(saves, 20)
        let order = await traffic.order, peak = await traffic.peak
        XCTAssertEqual(Set(order.prefix(3)), ["https://a.example/19", "https://a.example/18", "https://a.example/17"])
        XCTAssertLessThanOrEqual(peak, 3)
        XCTAssertGreaterThan(peak, 1)
    }

    func testCancelledCheckIsNotAnError() async {
        let old = Date().addingTimeInterval(-9000)
        let watches = (0..<20).map { i -> Watch in
            let w = Watch(title: "W\(i)", shop: "", urlString: "https://a.example/\(i)", price: 10, source: .manual)
            w.lastCheck = old
            return w
        }
        let f = PriceFetcher { _ in
            try await Task.sleep(nanoseconds: 5_000_000_000)
            throw URLError(.timedOut)
        }
        let run = Task { await WatchService.checkAll(watches, fetcher: f, center: FakeCenter()) }
        try? await Task.sleep(nanoseconds: 100_000_000)
        run.cancel()
        let n = await run.value
        XCTAssertEqual(n, 0)
        XCTAssertTrue(watches.allSatisfy { $0.lastError.isEmpty && $0.lastCheck == old })
    }

    // P6: Fristen werden beim Speichern geplant und beim Löschen zurückgenommen.
    func testDeadlinePlannedOnSaveAndRemovedOnDelete() async throws {
        let c = try container()
        let context = c.mainContext
        let center = FakeCenter()
        let w = Watch(title: "Sauger", shop: "x", price: 400, source: .manual)
        w.purchasedAt = Date()
        w.purchasePrice = 400
        w.deadline = Calendar.current.date(byAdding: .day, value: 14, to: Date())
        context.insert(w)
        try context.save()
        await WatchService.replanDeadlines(context, center: center)
        var planned = await center.planned
        XCTAssertEqual(planned.count, 1)
        XCTAssertEqual(Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Date()),
                                                       to: Calendar.current.startOfDay(for: planned.values.first ?? Date())).day, 12)
        context.delete(w)
        try context.save()
        await WatchService.replanDeadlines(context, center: center)
        planned = await center.planned
        XCTAssertTrue(planned.isEmpty)
    }

    // P7: zwei Shops, günstigster oben; geteilter Link wird zur Wache.
    func testTwoShopsCheapestWins() async {
        let w = Watch(title: "Ware", shop: "a.example", urlString: "https://a.example/p", price: 120, source: .manual, targetPrice: 100)
        XCTAssertTrue(w.addLink("https://b.example/p"))
        XCTAssertFalse(w.addLink("https://b.example/p"))
        let center = FakeCenter()
        await WatchService.check(w, fetcher: fetcher(["https://a.example/p": page("110.00"), "https://b.example/p": page("95.00")]), center: center)
        XCTAssertEqual(w.current, 95)
        XCTAssertEqual(w.displayShop, "b.example")
        XCTAssertEqual(w.rankedLinks.first?.displayShop, "b.example")
        XCTAssertEqual(w.url?.host(), "b.example")
        let n = await center.delivered.count
        XCTAssertEqual(n, 1)
        w.removeLink(w.rankedLinks[0].id)
        XCTAssertEqual(w.displayShop, "a.example")
    }

    func testSharedLinkBecomesWatchWithinFreeLimit() async throws {
        let c = try container()
        let context = c.mainContext
        let suite = "test.share.\(UUID().uuidString)"
        let box = ShareInbox(defaults: UserDefaults(suiteName: suite))
        defer { UserDefaults.standard.removePersistentDomain(forName: suite) }
        XCTAssertTrue(box.add("Schau mal: https://a.example/p"))
        XCTAssertTrue(box.add("https://a.example/p"))
        XCTAssertFalse(box.add("ohne Link"))
        let links = box.drain()
        XCTAssertEqual(links, ["https://a.example/p"])
        XCTAssertTrue(box.drain().isEmpty)
        let f = fetcher(["https://a.example/p": page("200.00")])
        let left = await WatchService.adoptShared(links, context: context, hasAccess: false, fetcher: f, center: FakeCenter())
        XCTAssertTrue(left.isEmpty)
        let all = try context.fetch(FetchDescriptor<Watch>())
        XCTAssertEqual(all.count, 1)
        XCTAssertEqual(all.first?.title, "Ware")
        XCTAssertEqual(all.first?.current, 200)
        XCTAssertEqual(all.first?.targetPrice, 180)
        // Drei Plätze sind gratis: der vierte Link wartet.
        let more = ["https://a.example/2", "https://a.example/3", "https://a.example/4"]
        let waiting = await WatchService.adoptShared(more, context: context, hasAccess: false, fetcher: f, center: FakeCenter())
        XCTAssertEqual(waiting, ["https://a.example/4"])
    }

    // D1/D2: Treppe ohne Lücke, Wunschpreis-Stufen.
    func testStairLineHasNoGaps() {
        let p = StairLine.corners([349, 329, 319, 299, 284], target: 279, in: CGSize(width: 100, height: 32))
        for (a, b) in zip(p, p.dropFirst()) { XCTAssertTrue(a.x == b.x || a.y == b.y, "schräges Stück") }
        XCTAssertTrue(zip(p, p.dropFirst()).allSatisfy { $0.0.x <= $0.1.x })
        let y = StairLine.targetY([349, 284], target: 279, in: CGSize(width: 100, height: 32)) ?? 0
        XCTAssertGreaterThan(y, p.last?.y ?? 99)
    }

    // D2: Ziehen an der Goldlinie ändert den Wunschpreis in ganzen Euro und bleibt im Bild.
    func testDraggingTheGoldLineChangesThePrice() {
        let now = Date()
        let steps = [349.0, 319, 284].enumerated().map { StairGeometry.Step(date: now.addingTimeInterval(TimeInterval($0.offset - 3) * 86_400), price: $0.element) }
        let g = StairGeometry(steps: steps, target: 279, size: CGSize(width: 240, height: 170), now: now)
        XCTAssertEqual(g.price(atY: g.y(279)), 279, accuracy: 0.001)
        let tiefer = g.price(atY: g.y(279) + 20)
        XCTAssertLessThan(tiefer, 279)
        XCTAssertEqual(tiefer, tiefer.rounded(), accuracy: 0.0001)
        XCTAssertGreaterThan(g.price(atY: g.y(279) - 20), 279)
        XCTAssertGreaterThanOrEqual(g.price(atY: 10_000), g.floor.rounded(.down))
        XCTAssertLessThan(g.price(atY: 10_000), 279 - 20, "Tiefer als der jetzige Wunschpreis muss gehen")
        // Unter der tiefsten Linie bleiben höchstens 5 pt, das Datum folgt nach weiteren 8.
        XCTAssertLessThanOrEqual(170 - g.y(279), 12)
        XCTAssertLessThanOrEqual(g.price(atY: -10_000), g.high.rounded(.up))
        // Die Treppe hat keine schrägen Stücke und endet heute.
        for (a, b) in zip(g.corners, g.corners.dropFirst()) { XCTAssertTrue(a.x == b.x || a.y == b.y) }
        XCTAssertEqual(g.corners.last?.x ?? 0, 240, accuracy: 0.001)
        XCTAssertEqual(StairGeometry.step(12), 0.1)
    }

    // D1: Oben steht der kleinste Abstand, gerechnet mit Versand.
    func testListIsOrderedByRealGap() {
        let kopfhoerer = Watch(title: "K", shop: "", price: 284, source: .manual, targetPrice: 279)
        let leuchte = Watch(title: "L", shop: "", price: 72, source: .manual, targetPrice: 75, shipping: 4.9)
        let erreicht = Watch(title: "E", shop: "", price: 40, source: .manual, targetPrice: 50)
        let ohne = Watch(title: "O", shop: "", price: nil, source: .web)
        XCTAssertEqual([ohne, kopfhoerer, leuchte, erreicht].sorted(by: PriceRules.closestFirst).map(\.title), ["E", "L", "K", "O"])
        XCTAssertEqual((leuchte.currentTotal ?? 0) - (leuchte.targetPrice ?? 0), PriceRules.gap(current: leuchte.currentTotal, target: 75) ?? -1, accuracy: 0.001)
    }

    // N1: „ab 79 €“ ist kein Preis.
    func testFromPriceNeverRings() async {
        let html = #"<script type="application/ld+json">{"@type":"Product","name":"Schuh","offers":{"@type":"AggregateOffer","lowPrice":"79.00","highPrice":"129.00","priceCurrency":"EUR"}}</script>"#
        let w = Watch(title: "Schuh", shop: "", urlString: "https://a.example/p", price: 120, source: .manual, targetPrice: 100)
        let center = FakeCenter()
        let gelesen = await WatchService.check(w, fetcher: fetcher(["https://a.example/p": html]), center: center)
        XCTAssertFalse(gelesen)
        XCTAssertEqual(w.marks.count, 1)
        XCTAssertEqual(w.links.first?.error, "from")
        XCTAssertEqual(w.lastError, "from")
        XCTAssertNotEqual(PriceRules.errorText("from"), PriceRules.errorText("network"))
        let n = await center.delivered.count
        XCTAssertEqual(n, 0)
    }

    // N2: Ohne Netz geöffnet, danach mit Netz: sofort wieder prüfen.
    func testOfflineOpenDoesNotBlockTheNextCheck() async {
        let w = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", price: 120, source: .manual, targetPrice: 100)
        await WatchService.checkAll([w], fetcher: fetcher([:]), center: FakeCenter())
        XCTAssertEqual(w.links.first?.error, "network")
        XCTAssertNil(w.lastCheck)
        let n = await WatchService.checkAll([w], fetcher: fetcher(["https://a.example/p": page("90.00")]), center: FakeCenter())
        XCTAssertEqual(n, 1)
        XCTAssertEqual(w.current, 90)
    }

    func testTwoRefreshesLoadEachPageOnce() async {
        let w = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", price: 120, source: .manual, targetPrice: 100)
        let traffic = Traffic(), center = FakeCenter()
        let html = page("90.00")
        let f = PriceFetcher { request in
            await traffic.start(request.url!.absoluteString)
            try await Task.sleep(nanoseconds: 50_000_000)
            await traffic.end()
            return (Data(html.utf8), HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!)
        }
        async let a = WatchService.refreshAll([w], fetcher: f, center: center)
        async let b = WatchService.refreshAll([w], fetcher: f, center: center)
        let summe = await a + b
        XCTAssertEqual(summe, 1)
        let loads = await traffic.order.count, rings = await center.delivered.count
        XCTAssertEqual(loads, 1)
        XCTAssertEqual(rings, 1)
    }

    // N3: Franken und Euro sind keine vergleichbaren Zahlen.
    func testOtherCurrencyIsShownButNeverCompared() async {
        let w = Watch(title: "Ware", shop: "a.example", urlString: "https://a.example/p", price: 120, source: .manual, targetPrice: 100)
        w.addLink("https://b.example/p")
        let chf = page("95.00").replacingOccurrences(of: "EUR", with: "CHF")
        let center = FakeCenter()
        await WatchService.check(w, fetcher: fetcher(["https://a.example/p": page("101.00"), "https://b.example/p": chf]), center: center)
        XCTAssertEqual(w.currency, "EUR")
        XCTAssertEqual(w.current, 101)
        XCTAssertEqual(w.rankedLinks.first?.displayShop, "a.example")
        XCTAssertEqual(w.links.first { $0.displayShop == "b.example" }?.currency, "CHF")
        var n = await center.delivered.count
        XCTAssertEqual(n, 0)
        await WatchService.check(w, fetcher: fetcher(["https://a.example/p": page("99.00"), "https://b.example/p": chf]), center: center)
        n = await center.delivered.count
        XCTAssertEqual(n, 1)
    }

    // N5: Shop-Daten mit drei Nachkommastellen.
    func testMachinePricesKeepTheDecimalPoint() {
        XCTAssertEqual(PriceParser.extract(html: page("1299.000"))?.price, 1299)
        XCTAssertEqual(PriceParser.extract(html: page("49.990"))?.price ?? 0, 49.99, accuracy: 0.0001)
        XCTAssertEqual(PriceParser.extract(html: page("1.299,00"))?.price, 1299)
        // Beim Eintippen bleibt der Punkt vor drei Ziffern ein Tausenderpunkt.
        XCTAssertEqual(PriceParser.number("1.299"), 1299)
    }

    // N6: Der letzte Fristtag zählt bis Mitternacht.
    func testLastDayOfTheDeadlineStillCounts() throws {
        let cal = Calendar.current
        let morgens = try XCTUnwrap(cal.date(bySettingHour: 9, minute: 0, second: 0, of: Date()))
        let abends = try XCTUnwrap(cal.date(bySettingHour: 20, minute: 0, second: 0, of: Date()))
        let w = Watch(title: "Sauger", shop: "x", price: 400, source: .web)
        w.purchasedAt = morgens.addingTimeInterval(-14 * 86_400)
        w.purchasePrice = 400
        w.deadline = morgens
        XCTAssertEqual(PriceRules.alert(for: w, newPrice: 360, now: abends), .droppedAfterPurchase(price: 360, saving: 40))
        XCTAssertNil(PriceRules.alert(for: w, newPrice: 360, now: abends.addingTimeInterval(86_400)))
    }

    // Beispieldaten: Für jede Wache gilt Preis minus Ziel = gezeigter Abstand, und oben steht der kleinste.
    func testDemoNumbersAddUp() throws {
        UserDefaults.standard.set(true, forKey: "seedDemo")
        defer { UserDefaults.standard.removeObject(forKey: "seedDemo") }
        let c = try container()
        ShotDemo.seedIfNeeded(c.mainContext)
        let offen = try c.mainContext.fetch(FetchDescriptor<Watch>()).filter { !$0.isPurchased }.sorted(by: PriceRules.closestFirst)
        XCTAssertEqual(offen.count, 4)
        let abstaende = offen.map { ($0.currentTotal ?? 0) - ($0.targetPrice ?? 0) }
        XCTAssertEqual(abstaende, abstaende.sorted())
        XCTAssertEqual(abstaende.first ?? 0, 1.9, accuracy: 0.001)
        XCTAssertTrue(offen.allSatisfy { w in w.links.isEmpty || w.rankedLinks.first?.price == w.current })
    }

    // M1: Kauf außerhalb des Euro meldet und zeigt die richtige Währung.
    private func zloty(_ price: String) -> String { page(price).replacingOccurrences(of: "EUR", with: "PLN") }

    func testPurchaseInZlotyRingsOnceInZloty() async {
        let w = Watch.purchase(title: "Sauger", shop: "", link: "https://a.example/p", paid: 399, currency: "PLN", date: Date(), days: 14)
        let center = FakeCenter(), f = fetcher(["https://a.example/p": zloty("349.00")])
        await WatchService.check(w, fetcher: f, center: center)
        await WatchService.check(w, fetcher: f, center: center)
        let n = await center.delivered.count
        XCTAssertEqual(n, 1)
        XCTAssertEqual(w.currency, "PLN")
        XCTAssertEqual(w.current, 349)
        XCTAssertEqual(Claim.saving(w), 50)
        XCTAssertFalse(w.canChangeCurrency)
    }

    /// Falsch als Euro eingetragen: nichts still umdeuten, aber fragen; nach dem Umstellen kommt die Meldung sofort.
    func testWrongCurrencyIsAskedAndThenRings() async {
        let w = Watch.purchase(title: "Sauger", shop: "", link: "https://a.example/p", paid: 399, currency: "EUR", date: Date(), days: 14)
        let center = FakeCenter()
        await WatchService.check(w, fetcher: fetcher(["https://a.example/p": zloty("349.00")]), center: center)
        XCTAssertEqual(w.currency, "EUR")
        XCTAssertEqual(w.current, 399)
        XCTAssertEqual(w.suggestedCurrency, "PLN")
        var n = await center.delivered.count
        XCTAssertEqual(n, 0)
        await WatchService.setCurrency("PLN", for: w, center: center)
        n = await center.delivered.count
        XCTAssertEqual(n, 1)
        XCTAssertEqual(w.current, 349)
        XCTAssertNil(w.suggestedCurrency)
    }

    func testCurrencyQuestionOnlyWhenItIsClear() async {
        // Shop ohne Währungsangabe: keine Frage. Zwei verschiedene fremde Währungen: auch keine.
        let ohne = Watch(title: "A", shop: "", urlString: "https://a.example/p", price: 120, source: .manual, targetPrice: 100)
        await WatchService.check(ohne, fetcher: fetcher(["https://a.example/p": page("90.00").replacingOccurrences(of: "EUR", with: "")]), center: FakeCenter())
        XCTAssertNil(ohne.suggestedCurrency)
        XCTAssertEqual(ohne.current, 90)
        let zwei = Watch(title: "B", shop: "", urlString: "https://a.example/p", price: 120, source: .manual, targetPrice: 100)
        zwei.addLink("https://b.example/p")
        let chf = page("95.00").replacingOccurrences(of: "EUR", with: "CHF")
        await WatchService.check(zwei, fetcher: fetcher(["https://a.example/p": zloty("90.00"), "https://b.example/p": chf]), center: FakeCenter())
        XCTAssertNil(zwei.suggestedCurrency)
        XCTAssertEqual(zwei.current, 120)
        // Eigener Versand in Euro wird nicht auf einen Franken-Preis gerechnet.
        zwei.shipping = 5
        XCTAssertEqual(zwei.links.first { $0.currency == "CHF" }.flatMap(zwei.linkTotal), 95)
    }

    func testCurrencyCodes() {
        XCTAssertEqual(Currencies.code(" pln "), "PLN")
        XCTAssertEqual(Currencies.code("zł"), "PLN")
        XCTAssertEqual(Currencies.code("€"), "EUR")
        for unklar in ["$", "kr", "", "Euro", "12€"] { XCTAssertNil(Currencies.code(unklar), unklar) }
        XCTAssertNil(Currencies.code(nil))
        XCTAssertEqual(Currencies.choices(including: "JPY").first, "JPY")
        XCTAssertEqual(Currencies.choices(including: "EUR").filter { $0 == "EUR" }.count, 1)
    }

    /// Geteilter Link mit „ab“-Preis in Zloty: Der von Hand eingetragene Preis steht danach in Zloty.
    func testSharedFromPriceKeepsItsCurrency() async throws {
        let c = try container()
        let html = #"<script type="application/ld+json">{"@type":"Product","name":"Schuh","offers":{"@type":"AggregateOffer","lowPrice":"79.00","highPrice":"129.00","priceCurrency":"PLN"}}</script>"#
        _ = await WatchService.adoptShared(["https://a.example/p"], context: c.mainContext, hasAccess: false,
                                           fetcher: fetcher(["https://a.example/p": html]), center: FakeCenter())
        let w = try XCTUnwrap(try c.mainContext.fetch(FetchDescriptor<Watch>()).first)
        XCTAssertEqual(PriceRules.status(w), .hint("from"))
        w.add(price: 99, source: .manual)
        XCTAssertEqual(w.currency, "PLN")
        XCTAssertTrue(w.canChangeCurrency)
    }

    // M2: Der eigene Preis steht da, also zählt der Abstand.
    func testFromPageWithOwnPriceShowsTheGap() async {
        let html = #"<script type="application/ld+json">{"@type":"Product","name":"Schuh","offers":{"@type":"AggregateOffer","lowPrice":"79.00","highPrice":"129.00","priceCurrency":"EUR"}}</script>"#
        let w = Watch(title: "Schuh", shop: "", urlString: "https://a.example/p", price: 120, source: .manual, targetPrice: 100)
        await WatchService.check(w, fetcher: fetcher(["https://a.example/p": html]), center: FakeCenter())
        XCTAssertEqual(w.lastError, "from")
        XCTAssertEqual(PriceRules.status(w), .left(20))
        w.targetPrice = 120
        XCTAssertEqual(PriceRules.status(w), .reached)
        XCTAssertEqual(PriceRules.gap(current: 70.1 + 4.9, target: 75), 0)
        XCTAssertEqual(PriceRules.gap(current: 75.01, target: 75) ?? 0, 0.01, accuracy: 0.0001)
    }

    // M3: Löschen nimmt auch die Einstellungen mit.
    func testDeleteAllClearsWatchesAndSettings() throws {
        let c = try container()
        c.mainContext.insert(Watch(title: "A", shop: "", price: 10, source: .manual))
        try c.mainContext.save()
        let suite = "test.reset.\(UUID().uuidString)"
        let store = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { store.removePersistentDomain(forName: suite) }
        store.set("pl", forKey: AppLang.key)
        store.set(2, forKey: Prefs.appearanceKey)
        store.set(false, forKey: Prefs.alarmsKey)
        store.set(["https://a.example"], forKey: Prefs.waitingLinksKey)
        ProfileView.erase(c.mainContext, defaults: store)
        XCTAssertEqual(try c.mainContext.fetchCount(FetchDescriptor<Watch>()), 0)
        for key in [AppLang.key, Prefs.appearanceKey, Prefs.alarmsKey, Prefs.waitingLinksKey] { XCTAssertNil(store.object(forKey: key), key) }
    }

    // D3: Solange etwas fehlt, liegt der Punkt sichtbar über der Linie; am Ziel liegt er darauf.
    func testDotTouchesTheLineOnlyWhenReached() {
        let size = CGSize(width: 100, height: 32)
        for last in [279.01, 284, 340] {
            let end = StairLine.corners([349, last], target: 279, in: size).last?.y ?? 0
            XCTAssertGreaterThanOrEqual((StairLine.targetY([349, last], target: 279, in: size) ?? 0) - end, StairLine.clearance - 0.001)
        }
        XCTAssertEqual(StairLine.corners([349, 279], target: 279, in: size).last?.y ?? 0,
                       StairLine.targetY([349, 279], target: 279, in: size) ?? 1, accuracy: 0.001)
    }

    // O1: Euro-Shop raus, Schweizer Shop bleibt: fragen, neu beginnen, danach wieder melden.
    func testShopSwitchToOtherCurrencyAsksRestartsAndRings() async throws {
        let w = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", price: 120, source: .manual, targetPrice: 100)
        w.addLink("https://b.example/p")
        func chf(_ p: String) -> String { page(p).replacingOccurrences(of: "EUR", with: "CHF") }
        let center = FakeCenter()
        await WatchService.check(w, fetcher: fetcher(["https://a.example/p": page("110.00"), "https://b.example/p": chf("105.00")]), center: center)
        XCTAssertEqual(w.current, 110)
        XCTAssertNil(w.suggestedCurrency, "solange der Euro-Shop zählt, gibt es nichts zu fragen")
        // Wie im Menü der Shop-Zeile.
        w.removeLink(try XCTUnwrap(w.links.first { $0.displayShop == "a.example" }?.id))
        WatchService.settle(w)
        XCTAssertTrue(w.canChangeCurrency)
        XCTAssertEqual(w.suggestedCurrency, "CHF")
        XCTAssertEqual(PriceRules.status(w), .currency("CHF"), "die Liste darf nicht weiter „noch 10 €“ zeigen")
        await WatchService.setCurrency("CHF", for: w, center: center)
        XCTAssertEqual(w.currency, "CHF")
        XCTAssertEqual(w.marks.map(\.price), [105], "alte Euro-Punkte werden nicht zu Franken")
        XCTAssertEqual(w.targetPrice, 94, "neuer Vorschlag aus 105 CHF, nicht die alten 100 EUR")
        XCTAssertNil(w.suggestedCurrency)
        var n = await center.delivered.count
        XCTAssertEqual(n, 0)
        for price in ["93.00", "93.00"] {
            await WatchService.check(w, fetcher: fetcher(["https://b.example/p": chf(price)]), center: center)
        }
        n = await center.delivered.count
        XCTAssertEqual(n, 1)
    }

    func testNoRestartWhileOneShopStillCounts() async {
        let w = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", price: 120, source: .manual, targetPrice: 100)
        w.addLink("https://b.example/p")
        let chf = page("95.00").replacingOccurrences(of: "EUR", with: "CHF")
        await WatchService.check(w, fetcher: fetcher(["https://a.example/p": page("110.00"), "https://b.example/p": chf]), center: FakeCenter())
        await WatchService.setCurrency("CHF", for: w, center: FakeCenter())
        XCTAssertEqual(w.currency, "EUR")
        XCTAssertEqual(w.targetPrice, 100)
        XCTAssertEqual(w.marks.count, 2)
    }

    /// Im Franken-Shop gekauft, obwohl die Wache in Euro lief: Bezahlter und heutiger Preis stehen in derselben Währung.
    func testBuyingInAnotherCurrencyKeepsWatching() async throws {
        let w = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", price: 120, source: .manual, targetPrice: 100)
        w.addLink("https://b.example/p")
        func chf(_ p: String) -> String { page(p).replacingOccurrences(of: "EUR", with: "CHF") }
        let center = FakeCenter()
        await WatchService.check(w, fetcher: fetcher(["https://a.example/p": page("110.00"), "https://b.example/p": chf("95.00")]), center: center)
        WatchService.buy(w, paid: 95, date: Date(), days: 14, link: try XCTUnwrap(w.links.first { $0.currency == "CHF" }?.id))
        XCTAssertEqual(w.currency, "CHF")
        XCTAssertEqual(w.current, 95)
        XCTAssertNil(Claim.saving(w))
        await WatchService.check(w, fetcher: fetcher(["https://b.example/p": chf("80.00")]), center: center)
        XCTAssertEqual(Claim.saving(w), 15)
        let n = await center.delivered.count
        XCTAssertEqual(n, 1)
        // Gleiche Währung: Die Treppe bleibt, wie sie war.
        let gleich = Watch(title: "B", shop: "", urlString: "https://a.example/p", price: 120, source: .manual)
        WatchService.buy(gleich, paid: 110, date: Date(), days: 14, link: gleich.links.first?.id)
        XCTAssertEqual(gleich.marks.count, 1)
        XCTAssertEqual(gleich.purchasePrice, 110)
    }

    // D1: Die kleinen Treppen haben alle denselben Maßstab.
    func testListStairsShareOneScale() {
        XCTAssertEqual(ScaleStairs.rise(279, target: 279), 0)
        XCTAssertEqual(ScaleStairs.rise(250, target: 279), 0)
        let kopfhoerer = ScaleStairs.rise(284, target: 279), schuhe = ScaleStairs.rise(119.95, target: 99)
        XCTAssertGreaterThanOrEqual(kopfhoerer, ScaleStairs.least)
        XCTAssertGreaterThan(schuhe, kopfhoerer * 3)
        XCTAssertEqual(ScaleStairs.rise(150, target: 100), 28)
        XCTAssertEqual(ScaleStairs.rise(1500, target: 1000), 28)
    }

    // D5: nie Sekunden, nie Zukunft.
    func testCheckedTextHasNoSeconds() {
        let now = Date()
        for s in [-30.0, 0, 1, 59] { XCTAssertEqual(now.addingTimeInterval(-s).checkedText(now), T("status.checkedNow")) }
        let spaeter = now.addingTimeInterval(-300).checkedText(now)
        XCTAssertNotEqual(spaeter, T("status.checkedNow"))
        XCTAssertTrue(spaeter.contains("5"), spaeter)
    }

    // D6: Treppe und Frist liegen auf derselben Achse.
    func testBoughtStairsStartAtThePurchase() {
        let start = Date().addingTimeInterval(-6 * 86_400), end = start.addingTimeInterval(14 * 86_400)
        XCTAssertEqual(BoughtStairs.share(Date(), from: start, to: end), 6.0 / 14, accuracy: 0.001)
        XCTAssertEqual(BoughtStairs.share(end.addingTimeInterval(99_999), from: start, to: end), 1)
        let w = Watch(title: "Sauger", shop: "x", price: 420, source: .manual, now: start.addingTimeInterval(-9 * 86_400))
        w.purchasedAt = start
        w.purchasePrice = 399
        XCTAssertEqual(BoughtStairs.steps(w).map(\.price), [399, 420])
        w.add(price: 369, source: .web, at: start.addingTimeInterval(5 * 86_400))
        XCTAssertEqual(BoughtStairs.steps(w).map(\.price), [399, 369])
    }

    func testSavingsAreNeverMixedAcrossCurrencies() {
        func kauf(_ code: String, _ first: Double, _ paid: Double) -> Watch {
            let w = Watch(title: code, shop: "", currency: code, price: first, source: .manual)
            w.purchasedAt = Date()
            w.purchasePrice = paid
            return w
        }
        let s = ProfileView.saved([kauf("EUR", 100, 90), kauf("PLN", 400, 350), kauf("EUR", 50, 45), kauf("EUR", 10, 20)])
        XCTAssertEqual(s, [.init(currency: "PLN", amount: 50), .init(currency: "EUR", amount: 15)])
    }

    // P8: Bezahlseite sagt, was wirklich gilt.
    func testPaywallMatchesBehaviour() {
        let rows = AppRecipe.paywall.benefits
        XCTAssertEqual(rows.first { $0.text == T("paywall.b.unlimited") }?.freeValue, "3")
        XCTAssertEqual(rows.first { $0.text == T("paywall.b.photos") }?.freeValue, "\(AppRecipe.config.freeScans)")
        // Die stärkste Leistung zuerst, und ehrlich: Wann geprüft wird, bestimmt iOS.
        XCTAssertEqual(rows.first?.text, T("paywall.b.background") + "\n" + T("paywall.b.background.sub"))
        XCTAssertNil(rows.first?.freeValue)
        XCTAssertEqual(rows.first { $0.text == T("paywall.b.after") }?.freeValue, "✓")
    }

    // O3: Der Betrag, den man zurückholen kann, liegt an jedem Tag ganz im Bild.
    func testClaimAmountStaysInThePicture() {
        for width in [280.0, 335, 353, 390] as [CGFloat] {
            let edge: CGFloat = 7, plot = width - 2 * edge
            for today in 0...14 {
                for drop in 0...today {
                    let x = edge + CGFloat(today) / 14 * plot, step = edge + CGFloat(drop) / 14 * plot
                    let p = BoughtStairs.amountPlace(width: width, today: x, lastStep: step)
                    XCTAssertGreaterThanOrEqual(p.left, 0, "Breite \(width), heute \(today), gefallen \(drop)")
                    XCTAssertLessThanOrEqual(p.right, width, "Breite \(width), heute \(today), gefallen \(drop)")
                    XCTAssertGreaterThanOrEqual(p.width, 80, "Breite \(width), heute \(today), gefallen \(drop)")
                    // Nie über der Stufe selbst.
                    XCTAssertTrue(p.left >= step || p.right <= step)
                }
            }
        }
        // Der gemeldete Fall: 353 pt, heute Tag 10, Preis an Tag 1 gefallen.
        let p = BoughtStairs.amountPlace(width: 353, today: 7 + 10.0 / 14 * 339, lastStep: 7 + 1.0 / 14 * 339)
        XCTAssertFalse(p.bracket)
        XCTAssertFalse(p.trailing)
    }

    // O4: Der vorgeschlagene Kaufpreis folgt dem Shop, aber nie in falscher Währung.
    func testPaidSuggestionFollowsTheShop() throws {
        let w = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", price: 120, source: .manual, targetPrice: 100)
        w.addLink("https://b.example/p")
        w.addLink("https://c.example/p")
        w.links[0].price = 110
        w.links[1].currency = "CHF"
        w.links[1].checkedAt = Date()
        w.add(price: 99, source: .manual)
        // Beim Öffnen gilt der zuletzt bekannte Preis; erst ein Wechsel nimmt den Shop-Preis.
        XCTAssertEqual(w.current, 99)
        XCTAssertEqual(w.paidSuggestion(in: w.links[0]), 110.0.editable)
        XCTAssertEqual(w.paidSuggestion(in: w.links[1]), "", "99 € sind keine 99 Franken")
        XCTAssertEqual(w.paidSuggestion(in: w.links[2]), 99.0.editable)
        XCTAssertEqual(w.paidSuggestion(in: nil), 99.0.editable)
        // Auch ohne Eingabe wird aus Euro nie Franken.
        WatchService.buy(w, paid: nil, date: Date(), days: 14, link: w.links[1].id)
        XCTAssertEqual(w.currency, "CHF")
        XCTAssertNil(w.purchasePrice)
    }

    // Markenzeichen: Die Linie gibt beim Treffer nach, der Punkt liegt in der Mulde, alles bleibt im Bild.
    func testGoldStringKeepsItsDent() {
        XCTAssertEqual(StringGeometry.sag(0), 0, accuracy: 0.001)
        XCTAssertEqual(StringGeometry.sag(1), 14, accuracy: 0.001)
        let g = StringGeometry(prices: [93.9, 89.9, 86.9, 81.9, 75], target: 75, size: CGSize(width: 393, height: 170))
        for i in 0...20 { XCTAssertLessThan(g.line + StringGeometry.sag(CGFloat(i) / 20), 170) }
        XCTAssertEqual(g.stairs.count, 8)
        XCTAssertEqual(g.stairs.last?.x ?? 0, g.hitX, accuracy: 0.01)
        XCTAssertTrue(g.stairs.allSatisfy { $0.y >= 0 && $0.y < g.line })
        XCTAssertEqual(g.dotY(fall: 1, ring: 1) - g.dotY(fall: 1, ring: 0), 14, accuracy: 0.001)
        // Schon beim ersten Preis erreicht: keine erfundene Treppe.
        XCTAssertTrue(StringGeometry(prices: [70], target: 75, size: CGSize(width: 393, height: 170)).stairs.isEmpty)
    }

    // Die Liste nennt den Vergleichspreis und sagt, wenn Versand darin steckt.
    func testRowPriceSaysWhenShippingIsIncluded() {
        let w = Watch(title: "Ware", shop: "x", price: 72, source: .manual, targetPrice: 60, shipping: 4.9)
        XCTAssertEqual(WatchRow.priceText(w), T("list.inclShipping", 76.9.money("EUR")))
        w.shipping = 0
        XCTAssertEqual(WatchRow.priceText(w), 72.0.money("EUR"))
    }

    // „Gerade geprüft“ steht einmal, solange es für alle Shops gilt.
    func testCheckedTimeIsSharedOnlyWhenEqual() {
        let now = Date()
        let w = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", price: 120, source: .manual)
        w.addLink("https://b.example/p")
        w.links[0].checkedAt = now
        w.links[1].checkedAt = now
        XCTAssertEqual(WatchDetailView.sharedCheck(w, now: now), T("status.checkedNow"))
        w.links[1].checkedAt = now.addingTimeInterval(-7200)
        XCTAssertNil(WatchDetailView.sharedCheck(w, now: now))
        // Ein Shop mit Fehler sagt seinen Fehler selbst und zählt hier nicht.
        w.links[1].error = "network"
        XCTAssertEqual(WatchDetailView.sharedCheck(w, now: now), T("status.checkedNow"))
    }

    // Bezahlseite: Der Monatsbetrag kommt aus dem Jahrespreis.
    func testMonthlyAmountIsCalculated() {
        let config = AppRecipe.config.subscriptions
        let jahr = Tarif.muster(config).first
        XCTAssertEqual(jahr?.proMonat, (config.sampleYearlyPrice / 12).formatted(.currency(code: "EUR").locale(KassenStil.locale)))
        XCTAssertNil(Tarif.muster(config).last?.proMonat)
    }
}
