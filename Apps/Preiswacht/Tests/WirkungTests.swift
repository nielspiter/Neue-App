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

    func testTargetSteps() {
        XCTAssertEqual(PriceRules.stepTarget(150, up: true), 151)
        XCTAssertEqual(PriceRules.stepTarget(150, up: false), 149)
        XCTAssertEqual(PriceRules.stepTarget(279, up: false), 275)
        XCTAssertEqual(PriceRules.stepTarget(279, up: true), 280)
        XCTAssertEqual(PriceRules.stepTarget(0.5, up: false), 0.5)
    }

    // P8: Bezahlseite sagt, was wirklich gilt.
    func testPaywallMatchesBehaviour() {
        let rows = AppRecipe.paywall.benefits
        XCTAssertEqual(rows.first { $0.text == T("paywall.b.unlimited") }?.freeValue, "3")
        XCTAssertEqual(rows.first { $0.text == T("paywall.b.photos") }?.freeValue, "\(AppRecipe.config.freeScans)")
        XCTAssertNil(rows.first { $0.text == T("paywall.b.background") }?.freeValue)
        XCTAssertEqual(rows.first { $0.text == T("paywall.b.after") }?.freeValue, "✓")
    }
}
