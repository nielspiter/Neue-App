import XCTest
import AVFoundation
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

/// Merkt sich, dass eine Seite neu zeichnen würde.
private final class Merker: @unchecked Sendable { var an = false }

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

    /// Preise als Stufen, je einen Tag auseinander; der letzte ist einen Tag alt.
    private func stufen(_ prices: [Double], now: Date) -> [StairGeometry.Step] {
        prices.enumerated().map { StairGeometry.Step(date: now.addingTimeInterval(TimeInterval($0.offset - prices.count) * 86_400), price: $0.element) }
    }

    /// Die Stehleuchte aus den Beispielen, Tage genau.
    private func leuchte(_ now: Date, heute: Double? = nil) -> [StairGeometry.Step] {
        let tage: [(Double, Double)] = [(36, 93.9), (28, 89.9), (17, 86.9), (9, 81.9), (2, 76.9)]
        var out = tage.map { StairGeometry.Step(date: now.addingTimeInterval(-$0.0 * 86_400), price: $0.1) }
        if let heute { out.append(StairGeometry.Step(date: now, price: heute)) }
        return out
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

    /// Die gewählte Ausführung (256 GB, 899 €) ist weg, nur 128 GB für 649 € bleibt: kein fremder Preis, kein Alarm, sondern die Frage.
    func testVanishedVariantNeverTakesAnotherPrice() async {
        let link = "https://s.example/p/handy"
        func seite(_ sku: String, _ preis: String) -> String {
            #"<script type="application/ld+json">{"@type":"ProductGroup","name":"Handy","hasVariant":[{"@type":"Product","name":"Handy \#(sku)","sku":"\#(sku)","offers":{"price":"\#(preis)","priceCurrency":"EUR"}}]}</script>"#
        }
        let w = Watch(title: "Handy", shop: "", urlString: link, price: 899, source: .web, targetPrice: 700)
        w.waehle("H-256", for: w.links[0].id)
        let center = FakeCenter()
        await WatchService.check(w, fetcher: fetcher([link: seite("H-128", "649.00")]), center: center)
        XCTAssertEqual(w.befund, "variants")
        XCTAssertEqual(w.current, 899)
        XCTAssertEqual(w.links[0].variantKey, "H-256")
        var n = await center.delivered.count
        XCTAssertEqual(n, 0)
        // Die übrige Ausführung steht zur Wahl, damit es weitergehen kann.
        let frage = PriceParser.extract(html: seite("H-128", "649.00"), url: URL(string: link), variantKey: "H-256")
        XCTAssertEqual(frage?.variants.map(\.key), ["H-128"])
        // Auch ein Preis ohne jede Angabe zur Ausführung gilt nicht von selbst.
        let meta = #"<meta property="product:price:amount" content="649.00"><meta property="product:price:currency" content="EUR">"#
        let ohne = PriceParser.extract(html: meta, url: URL(string: link), variantKey: "H-256")
        XCTAssertEqual(ohne?.variants.map(\.key), [""])
        XCTAssertEqual(ohne?.variants.first?.anzeige, "s.example")
        // Nur anders geschrieben: dieselbe Ausführung, der neue Schlüssel wird gemerkt.
        await WatchService.check(w, fetcher: fetcher([link: seite("h256", "879.00")]), center: center)
        XCTAssertEqual(w.befund, "")
        XCTAssertEqual(w.current, 879)
        XCTAssertEqual(w.links[0].variantKey, "h256")
        n = await center.delivered.count
        XCTAssertEqual(n, 0)
    }

    func testUnclearVariantNeverWritesAPrice() async {
        let w = Watch(title: "Schuh", shop: "", urlString: "https://s.example/p/schuh", price: 120, source: .manual, targetPrice: 100)
        let center = FakeCenter()
        await WatchService.check(w, fetcher: fetcher(["https://s.example/p/schuh": twoVariants]), center: center)
        XCTAssertEqual(w.marks.count, 1)
        XCTAssertEqual(w.befund, "variants")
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
        XCTAssertTrue(watches.allSatisfy { $0.befund.isEmpty && $0.lastCheck == old })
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

    /// FM3: Eine aus der Suche geteilte Seite wird ein weiterer Shop der gewählten Wache, keine neue Wache, auch ohne freien Gratis-Platz.
    func testPageFoundBySearchJoinsTheChosenWatch() async throws {
        let c = try container()
        let context = c.mainContext
        let f = fetcher(["https://a.example/p": page("200.00"), "https://b.example/x": page("150.00")])
        for i in 1...2 { context.insert(Watch(title: "Andere \(i)", shop: "", price: 10, source: .manual)) }
        let w = Watch(title: "Ware", shop: "a.example", urlString: "https://a.example/p", price: 200, source: .web, targetPrice: 160)
        context.insert(w)
        try context.save()
        let vorher = w.jetzigerStand
        let center = FakeCenter()
        let hinzu = await WatchService.adoptFound(["https://b.example/x", "https://a.example/p"], for: w, context: context, fetcher: f)
        XCTAssertEqual(hinzu, ["https://b.example/x"], "ein schon bekannter Shop kommt nicht doppelt")
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Watch>()), 3)
        XCTAssertEqual(w.links.count, 2)
        XCTAssertEqual(w.rankedLinks.first?.urlString, "https://b.example/x")
        XCTAssertEqual(w.current, 150)
        XCTAssertEqual(w.title, "Ware")
        XCTAssertNil(w.notifiedPrice, "150 liegt unter 160, gemeldet wird aber erst bei der nächsten üblichen Prüfung")
        // „Anderes Produkt“: Die Wache ist wieder wie vorher, der Link wartet bei voller Gratis-Liste auf einen Platz.
        w.zurueck(auf: vorher)
        XCTAssertEqual(w.jetzigerStand, vorher)
        let wartet = await WatchService.adoptShared(hinzu, context: context, hasAccess: false, fetcher: f, center: center)
        XCTAssertEqual(wartet, hinzu)
        _ = await WatchService.adoptShared(hinzu, context: context, hasAccess: true, fetcher: f, center: center)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Watch>()), 4)
        XCTAssertEqual(w.links.count, 1)
    }

    /// FM3: Shop B teilen, LimitBell öffnen, Shop C teilen: Beide gehören zur gesuchten Wache, bei voller Gratis-Liste.
    func testEveryPageSharedWithinTheHourJoinsTheWatch() async throws {
        let c = try container()
        let context = c.mainContext
        let suite = "test.suche.\(UUID().uuidString)"
        let store = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { store.removePersistentDomain(forName: suite) }
        let f = fetcher(["https://a.example/p": page("200.00"), "https://b.example/x": page("190.00"), "https://c.example/y": page("180.00")])
        for i in 1...2 { context.insert(Watch(title: "Andere \(i)", shop: "", price: 10, source: .manual)) }
        let w = Watch(title: "Ware", shop: "a.example", urlString: "https://a.example/p", price: 200, source: .web, targetPrice: 160)
        context.insert(w)
        try context.save()
        let now = Date()
        let ohne = await Nachbarsuche.nimm(["https://b.example/x"], context: context, fetcher: f, now: now, defaults: store)
        XCTAssertNil(ohne, "ohne Suche keine Zuordnung")
        Nachbarsuche.merke(w.uuid, now: now, defaults: store)
        let ersterFund = await Nachbarsuche.nimm(["https://b.example/x"], context: context, fetcher: f, now: now.addingTimeInterval(60), defaults: store)
        let erster = try XCTUnwrap(ersterFund)
        XCTAssertEqual(erster.links, ["https://b.example/x"])
        let zweiterFund = await Nachbarsuche.nimm(["https://c.example/y"], context: context, fetcher: f, now: now.addingTimeInterval(600), defaults: store)
        let zweiter = try XCTUnwrap(zweiterFund)
        XCTAssertEqual(zweiter.links, ["https://c.example/y"])
        XCTAssertEqual(w.links.count, 3)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Watch>()), 3)
        let nochmal = await Nachbarsuche.nimm(["https://c.example/y"], context: context, fetcher: f, now: now.addingTimeInterval(700), defaults: store)
        XCTAssertEqual(nochmal?.links, [], "schon bekannt: weder doppelt noch eine eigene Wache")
        let zuSpaet = await Nachbarsuche.nimm(["https://d.example/z"], context: context, fetcher: f, now: now.addingTimeInterval(3700), defaults: store)
        XCTAssertNil(zuSpaet)
        // „Anderes Produkt“ beim zweiten Fund nimmt nur diesen weg; beim ersten geht der zweite nicht verloren.
        XCTAssertEqual(zweiter.trenne(), ["https://c.example/y"])
        XCTAssertEqual(w.links.count, 2)
        XCTAssertTrue(w.addLink("https://c.example/y"))
        XCTAssertEqual(erster.trenne(), ["https://b.example/x", "https://c.example/y"])
        XCTAssertEqual(w.links.map(\.urlString), erster.vorher.links.map(\.urlString))
    }

    /// FM3: Der Such-Link trägt nur den Produktnamen, und die Suche gilt eine Stunde.
    func testSearchLinkCarriesOnlyTheNameAndExpires() throws {
        let w = Watch(title: " Leuchte A+ & Co ", shop: "a.example", price: 80, source: .manual)
        let url = try XCTUnwrap(Nachbarsuche.url(w))
        XCTAssertEqual(url.scheme, "https")
        let teile = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
        XCTAssertEqual(teile.queryItems, [URLQueryItem(name: "q", value: "Leuchte A+ & Co")])
        XCTAssertTrue(url.absoluteString.contains("%2B"), url.absoluteString)
        XCTAssertNil(Nachbarsuche.url(Watch(title: "a.example", shop: "a.example", price: 80, source: .manual)), "nur der Shop als Name")
        XCTAssertNil(Nachbarsuche.url(Watch(title: "", shop: "", price: 80, source: .manual)))

        let suite = "test.suche.\(UUID().uuidString)"
        let store = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { store.removePersistentDomain(forName: suite) }
        let now = Date()
        XCTAssertNil(Nachbarsuche.ziel(now: now, defaults: store))
        Nachbarsuche.merke(w.uuid, now: now, defaults: store)
        XCTAssertEqual(Nachbarsuche.ziel(now: now.addingTimeInterval(3500), defaults: store), w.uuid)
        XCTAssertNil(Nachbarsuche.ziel(now: now.addingTimeInterval(3700), defaults: store), "später legt ein geteilter Link eine eigene Wache an")
        Nachbarsuche.vergiss(defaults: store)
        XCTAssertNil(Nachbarsuche.ziel(now: now, defaults: store))
    }

    // D1/D2: Treppe ohne Lücke, Wunschpreis-Stufen.
    func testStairLineHasNoGaps() {
        let now = Date(), steps = stufen([349, 329, 319, 299, 284], now: now)
        let p = StairLine.corners(steps, target: 279, in: CGSize(width: 100, height: 32), now: now)
        XCTAssertEqual(p.count, 10)
        for (a, b) in zip(p, p.dropFirst()) { XCTAssertTrue(a.x == b.x || a.y == b.y, "schräges Stück") }
        XCTAssertTrue(zip(p, p.dropFirst()).allSatisfy { $0.0.x <= $0.1.x })
        let y = StairLine.targetY(stufen([349, 284], now: now), target: 279, in: CGSize(width: 100, height: 32)) ?? 0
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
        XCTAssertEqual(w.befund, "from")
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

    /// Ohne Preis gespeichert, Wunschpreis in Euro: Nennt der Shop später Zloty, wird gefragt statt still umgestellt.
    func testTargetWithoutPriceKeepsItsCurrency() async {
        let w = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", currency: "EUR", price: nil, source: .manual, targetPrice: 100)
        let center = FakeCenter()
        await WatchService.check(w, fetcher: fetcher(["https://a.example/p": zloty("90.00")]), center: center)
        XCTAssertEqual(w.currency, "EUR")
        XCTAssertNil(w.current)
        XCTAssertEqual(w.suggestedCurrency, "PLN")
        XCTAssertEqual(PriceRules.status(w), .currency("PLN"))
        var n = await center.delivered.count
        XCTAssertEqual(n, 0)
        await WatchService.setCurrency("PLN", for: w, center: center)
        XCTAssertEqual(w.current, 90)
        XCTAssertNil(w.suggestedCurrency)
        n = await center.delivered.count
        XCTAssertEqual(n, 1)
        // Ohne Wunschpreis gibt es nichts umzudeuten: Dann gilt weiter gleich die Währung des Shops.
        let ohne = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", currency: "EUR", price: nil, source: .web)
        await WatchService.check(ohne, fetcher: fetcher(["https://a.example/p": zloty("90.00")]), center: center)
        XCTAssertEqual(ohne.currency, "PLN")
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
        XCTAssertEqual(w.befund, "from")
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
        let size = CGSize(width: 100, height: 32), now = Date()
        XCTAssertGreaterThanOrEqual(Massstab.abstand, 11)
        for last in [279.01, 284, 340] {
            let steps = stufen([349, last], now: now)
            let end = StairLine.corners(steps, target: 279, in: size, now: now).last?.y ?? 0
            XCTAssertGreaterThanOrEqual((StairLine.targetY(steps, target: 279, in: size) ?? 0) - end, Massstab.abstand - 0.001)
        }
        let da = stufen([349, 279], now: now)
        XCTAssertEqual(StairLine.corners(da, target: 279, in: size, now: now).last?.y ?? 0,
                       StairLine.targetY(da, target: 279, in: size) ?? 1, accuracy: 0.001)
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
        XCTAssertEqual(ScaleStairs.rise(125, target: 100), 28)
        // Mehr als 25 % darüber: Die Treppe bekommt ihren eigenen Maßstab, nichts wird oben abgeschnitten.
        let now = Date()
        for (preis, ziel) in [(150.0, 100.0), (1500, 1000)] {
            let steps = stufen([preis, preis * 0.9], now: now)
            let p = ScaleStairs.corners(steps, target: ziel, now: now, end: 116, hit: false)
            XCTAssertEqual(ScaleStairs.scale(steps, target: ziel), 0.5, accuracy: 0.0001)
            XCTAssertEqual(p.first?.y ?? 0, 2, accuracy: 0.001)
            XCTAssertEqual((p.last?.y ?? 0) - 2, 23 * 0.3, accuracy: 0.001)
        }
        XCTAssertEqual(ScaleStairs.scale(stufen([110], now: now), target: 100), ScaleStairs.full)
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
        // Drei Zeilen, nur was Plus ändert; die stärkste Leistung zuerst.
        XCTAssertEqual(rows.count, 3)
        XCTAssertEqual(rows.first?.text, T("paywall.b.background"))
        XCTAssertNil(rows.first?.freeValue)
        // Wie viel es gratis gibt, steht im Satz selbst und stimmt mit den Regeln überein.
        XCTAssertEqual(rows.map(\.freeValue), [nil, "3", "5"])
        XCTAssertEqual([PriceRules.freeWatches, AppRecipe.config.freeScans], [3, 5])
        XCTAssertEqual(rows[1].text, T("paywall.b.unlimited", 3))
        XCTAssertEqual(rows[2].text, T("paywall.b.photos", 5))
        XCTAssertTrue(rows[1].text.contains("3") && rows[2].text.contains("5"))
        // Dass iOS den Zeitpunkt bestimmt, steht im Satz unter dem Titel.
        XCTAssertEqual(AppRecipe.paywall.subheadline, T("paywall.sub"))
        XCTAssertTrue(T("paywall.sub").contains("iOS"))
    }

    // O3: Der Betrag, den man zurückholen kann, liegt an jedem Tag ganz im Bild.
    func testClaimAmountStaysInThePicture() {
        for width in [280.0, 335, 353, 390] as [CGFloat] {
            let plot = width - 2 * BoughtLayout.edge
            for today in 0...14 {
                let m = BoughtLayout(width: width, height: 330, share: CGFloat(today) / 14)
                let where_ = "Breite \(width), heute \(today)"
                // Die Klammer liegt immer ganz im Bild und berührt den Punkt nicht.
                XCTAssertLessThanOrEqual(m.bracketRight + 1.5, width, where_)
                XCTAssertGreaterThanOrEqual(m.bracket - 1.5 - (m.today + 4.5), 10, where_)
                XCTAssertEqual(m.today, m.x(CGFloat(today) / 14), accuracy: 0.001, where_)
                XCTAssertLessThanOrEqual(m.today, m.axisEnd + 0.001, where_)
                XCTAssertGreaterThan(plot, 0, where_)
            }
        }
        // Runde 7 (D2): Der Betrag steht immer als Text über dem Bild, Tag 6 und Tag 10 haben denselben Aufbau.
        let frueh = BoughtLayout(width: 353, height: 270, share: 6.0 / 14), spaet = BoughtLayout(width: 353, height: 270, share: 10.0 / 14)
        XCTAssertEqual([frueh.low, frueh.axis, frueh.axisEnd, frueh.x(0)], [spaet.low, spaet.axis, spaet.axisEnd, spaet.x(0)])
        // Am letzten Tag endet die Achse 30 früher.
        XCTAssertEqual(BoughtLayout(width: 353, height: 330, share: 1).axisEnd, 353 - 7 - 30)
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
        XCTAssertEqual(StringGeometry.sag(1), 40, accuracy: 0.001)
        let now = Date()
        let g = StringGeometry(steps: leuchte(now, heute: 75), target: 75, size: CGSize(width: 393, height: 172))
        // Auch wenn die Feder kurz ein Zehntel überschwingt.
        for i in 0...22 { XCTAssertLessThan(g.line + StringGeometry.sag(CGFloat(i) / 20) + StringGeometry.thick / 2, 172) }
        // Sechs Preise, fünf Stufen: Auch die letzte Messung vor dem Treffer wird gezeichnet.
        XCTAssertEqual(g.stairs.count, 10)
        XCTAssertEqual(Set(g.stairs.map { ($0.y * 10).rounded() }).count, 5)
        XCTAssertEqual(g.hitX, 20 + 353 * 0.74, accuracy: 0.01)
        XCTAssertEqual(g.stairs.last?.x ?? 0, g.hitX, accuracy: 0.01)
        XCTAssertTrue(g.stairs.allSatisfy { $0.y >= 0 && $0.y < g.line })
        // Der Punkt liegt in der Mulde auf: 40 tief, halbe Strichstärke 2, halber Punkt 8.
        XCTAssertEqual(g.dotY(fall: 1, ring: 1) - g.dotY(fall: 1, ring: 0), 40, accuracy: 0.001)
        XCTAssertEqual(g.dotY(fall: 1, ring: 1) - g.line, 30, accuracy: 0.001)
        // Die Mulde endet auch auf dem schmalsten iPhone vor dem Bildrand.
        XCTAssertLessThan(20 + 280 * 0.74 + StringGeometry.reach / 2, 320)
        // Schon beim ersten Preis erreicht: keine erfundene Treppe.
        XCTAssertTrue(StringGeometry(steps: stufen([70], now: now), target: 75, size: CGSize(width: 393, height: 170)).stairs.isEmpty)
    }

    /// Auch beim Treffer steht der Wunschpreis an der gelben Linie: darunter, links der Mulde und ganz im Bild.
    func testReachedLineNamesTheTarget() {
        let now = Date()
        for breite in [CGFloat(320), 375, 393, 420] {
            for hoehe in [CGFloat(88), 98, 104] {
                let size = CGSize(width: breite, height: hoehe + StringGeometry.below)
                let g = StringGeometry(steps: leuchte(now, heute: 75), target: 75, size: size)
                let frei = g.breiteUnterDerLinie(ab: 20)
                XCTAssertLessThanOrEqual(20 + frei, g.hitX - StringGeometry.reach / 2)
                XCTAssertGreaterThan(g.unterDerLinie, g.line + StringGeometry.thick / 2)
                XCTAssertLessThanOrEqual(g.unterDerLinie + Stil.bild.most.line, size.height)
                for betrag in ["75 €", "1.249,90 €"] {
                    let wort = T("empty.yours") + " " + betrag
                    guard breite >= 375 else { continue }
                    // Übliche Schrift passt ganz, die größte wird höchstens halb so klein.
                    XCTAssertGreaterThanOrEqual(frei, Typo.width(wort, Stil.bild.normal.size, .semibold), "\(breite) \(wort)")
                    XCTAssertGreaterThanOrEqual(frei, Typo.width(wort, Stil.bild.most.size, .semibold) * 0.5, "\(breite) \(wort)")
                }
            }
        }
    }

    // Die Liste nennt den Vergleichspreis und sagt, wenn Versand darin steckt.
    func testRowPriceSaysWhenShippingIsIncluded() {
        let w = Watch(title: "Ware", shop: "x", price: 72, source: .manual, targetPrice: 60, shipping: 4.9)
        XCTAssertEqual(w.priceText, 76.9.money("EUR"))
        XCTAssertEqual(w.shippingText, T("price.withShipping", 4.9.money("EUR")))
        XCTAssertEqual(w.spokenPrice, 76.9.money("EUR") + " " + T("price.withShipping", 4.9.money("EUR")))
        w.shipping = 0
        XCTAssertNil(w.shippingText)
        XCTAssertEqual(w.spokenPrice, 72.0.money("EUR"))
    }

    // Die Zeit steht einmal oben, solange sie für alle Shops gilt.
    func testCheckedTimeIsSharedOnlyWhenEqual() {
        let now = Date()
        let w = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", price: 120, source: .manual)
        w.addLink("https://b.example/p")
        w.links[0].checkedAt = now
        // Dieselbe Prüfung, ein paar Sekunden auseinander.
        w.links[1].checkedAt = now.addingTimeInterval(-8)
        XCTAssertTrue(Pruefstand.gemeinsam(w))
        w.links[1].checkedAt = now.addingTimeInterval(-7200)
        XCTAssertFalse(Pruefstand.gemeinsam(w))
        // Ein Shop mit Fehler sagt seinen Fehler selbst und zählt hier nicht.
        w.links[1].error = "network"
        XCTAssertTrue(Pruefstand.gemeinsam(w))
    }

    // Bezahlseite: Der Monatsbetrag kommt aus dem Jahrespreis.
    func testMonthlyAmountIsCalculated() {
        let config = AppRecipe.config.subscriptions
        let jahr = Tarif.muster(config).first
        XCTAssertEqual(jahr?.proMonat, (config.sampleYearlyPrice / 12).formatted(.currency(code: "EUR").locale(AppLang.locale)))
        XCTAssertNil(Tarif.muster(config).last?.proMonat)
    }

    // MARK: Runde 6

    /// Eine Zeichenregel für alle Treppen: dieselben Stufen an derselben Stelle der Breite.
    func testAllStairsShareTheTimeAxis() {
        let now = Date(), steps = leuchte(now)
        func falls(_ p: [CGPoint]) -> [CGFloat] { zip(p, p.dropFirst()).filter { $0.0.x == $0.1.x && $0.0.y != $0.1.y }.map(\.0.x) }
        let start = falls(StairLine.corners(steps, target: 75, in: CGSize(width: 347, height: 128), now: now))
        for (a, b) in zip(start, [77.1, 183.1, 260.3, 327.7]) { XCTAssertEqual(a, b, accuracy: 0.1) }
        XCTAssertEqual(start.count, 4)
        let detail = falls(StairGeometry(steps: steps, target: 75, size: CGSize(width: 220, height: 141), now: now).corners)
        let row = falls(ScaleStairs.corners(steps, target: 75, now: now, end: 116, hit: false))
        let hit = StringGeometry(steps: leuchte(now, heute: 75), target: 75, size: CGSize(width: 393, height: 172))
        let hitFalls = stride(from: 2, to: hit.stairs.count, by: 2).map { (hit.stairs[$0].x - 20) / (hit.hitX - 20) }
        for i in 0..<4 {
            XCTAssertEqual(detail[i] / 220, start[i] / 347, accuracy: 0.003)
            XCTAssertEqual(row[i] / 116, start[i] / 347, accuracy: 0.003)
            XCTAssertEqual(hitFalls[i], start[i] / 347, accuracy: 0.003)
        }
    }

    /// Im Detail: höchster Preis bei 26, Wunschpreis bei 136; sechs Euro tiefer sind 34,9 pt.
    func testDetailScaleIsTrue() {
        let now = Date()
        let g = StairGeometry(steps: leuchte(now), target: 75, size: CGSize(width: 220, height: 141), now: now)
        XCTAssertEqual(g.y(93.9), 26, accuracy: 0.001)
        XCTAssertEqual(g.y(75), 136, accuracy: 0.001)
        XCTAssertEqual(g.y(69) - g.y(75), 34.9, accuracy: 0.1)
        XCTAssertEqual(g.price(atY: g.y(75) + 34.9), 69, accuracy: 0.001)
        XCTAssertGreaterThanOrEqual(g.y(75) - (g.corners.last?.y ?? 999), 11 - 0.001)
        // Fast am Ziel lässt sich die Linie trotzdem noch deutlich bewegen.
        let eng = StairGeometry(steps: stufen([500], now: now), target: 499, size: CGSize(width: 220, height: 141), now: now)
        XCTAssertLessThan(eng.price(atY: 10_000), 490)
    }

    func testGapSentenceNamesBothAmounts() {
        let satz = GapLine.sentence(gap: 1.9, target: 75, currency: "EUR")
        XCTAssertTrue(satz.contains(1.9.money("EUR")), satz)
        XCTAssertTrue(satz.contains(75.0.money("EUR")), satz)
        XCTAssertTrue(GapLine.sentence(gap: 5, target: 279, currency: "EUR").contains(279.0.money("EUR")))
        // Eine Schreibweise überall: glatt ohne Nachkommastellen, sonst mit zweien.
        XCTAssertEqual(75.0.money("EUR"), 75.0.formatted(.currency(code: "EUR").precision(.fractionLength(0)).locale(AppLang.locale)))
        XCTAssertEqual(99.9.money("EUR"), 99.9.formatted(.currency(code: "EUR").precision(.fractionLength(2)).locale(AppLang.locale)))
        XCTAssertEqual(284.0.editable, "284")
        XCTAssertEqual(PriceParser.number(4.9.editable), 4.9)
        // Der Griff ist immer breiter als seine Zahl.
        XCTAssertGreaterThan(Griff.breite("1.255 €"), Griff.breite("75 €"))
        // Er zittert beim Ziehen nicht: gleiche Stellenzahl, gleiche Breite.
        XCTAssertEqual(Griff.breite("71 €"), Griff.breite("68 €"))
    }

    /// Löschen, Rückgängig, und die letzte Messung bleibt.
    func testDeletedMarkComesBackToItsPlace() {
        let now = Date()
        let w = Watch(title: "Leuchte", shop: "", price: 89, source: .manual, now: now.addingTimeInterval(-36 * 86_400))
        for (d, p) in [(28.0, 85.0), (17.0, 82.0), (9.0, 77.0)] { w.add(price: p, source: .web, at: now.addingTimeInterval(-d * 86_400)) }
        let vorher = w.sortedMarks
        let weg = w.removeMark(vorher[2].id)
        XCTAssertEqual(weg, vorher[2])
        XCTAssertEqual(w.sortedMarks.map(\.price), [89, 85, 77])
        if let weg {
            w.restoreMark(weg)
            w.restoreMark(weg)
        }
        XCTAssertEqual(w.sortedMarks, vorher)
        for m in vorher { _ = w.removeMark(m.id) }
        XCTAssertEqual(w.marks.count, 1)
        XCTAssertNil(w.removeMark(w.marks[0].id))
    }

    /// „Zum Shop“ öffnet den günstigsten lieferbaren Shop.
    func testShopButtonSkipsSoldOutAndForeignShops() {
        let w = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", price: 120, source: .manual)
        w.addLink("https://b.example/p")
        w.addLink("https://c.example/p")
        XCTAssertEqual(w.shopURL?.host(), "a.example", "noch nichts gelesen: der eingetragene Link")
        w.links[0].price = 90
        w.links[0].inStock = false
        w.links[1].price = 95
        w.links[1].currency = "CHF"
        w.links[2].price = 99
        XCTAssertEqual(w.shopURL?.host(), "c.example")
        XCTAssertNil(Watch(title: "Ware", shop: "Laden", price: 5, source: .manual).shopURL)
    }

    /// Tag auf der Bezahlseite und Tag der geplanten Mitteilung sind derselbe: zwei Tage vor dem Ende.
    func testTrialReminderDayMatchesTheNotification() throws {
        let jahr = try XCTUnwrap(Tarif.muster(AppRecipe.config.subscriptions).first)
        XCTAssertEqual(jahr.erinnerungsTag, 5)
        let kauf = Date()
        let mitteilung = try XCTUnwrap(jahr.erinnerung(ab: kauf))
        XCTAssertEqual(Calendar.current.dateComponents([.day], from: kauf, to: mitteilung).day, 5)
        XCTAssertGreaterThan(jahr.ersteAbbuchung(ab: kauf).timeIntervalSince(mitteilung), 86_400, "vor der Kündigungsgrenze von 24 Stunden")
        XCTAssertNil(Tarif.muster(AppRecipe.config.subscriptions).last?.erinnerungsTag)
        // Der Text nennt den Weg zum Kündigen.
        XCTAssertTrue(T("pay.notification").contains(T("tab.me")))
        XCTAssertTrue(T("pay.notification").contains(T("ich.manage")))
    }

    /// Nach Mitternacht, beim Zurückkommen und in einer anderen Zeitzone stellt sich die Uhr, und die Seiten zeichnen neu.
    func testClockRedrawsAfterMidnightAndTimeZoneChange() async throws {
        let zentrale = NotificationCenter()
        let cal = Calendar.current
        let abends = try XCTUnwrap(cal.date(bySettingHour: 23, minute: 50, second: 0, of: Date()))
        var stand = abends
        let uhr = Tagesuhr(zentrale: zentrale) { stand }
        let w = Watch.purchase(title: "Sauger", shop: "", link: "", paid: 399, currency: "EUR", date: abends.addingTimeInterval(-13 * 86_400), days: 14)
        let frist = try XCTUnwrap(w.deadline)
        let vorher = Claim.daysText(frist, now: uhr.jetzt)
        XCTAssertEqual(vorher, T("bought.left.one"))
        for name in Tagesuhr.anlaesse {
            stand = abends
            uhr.stelle()
            let gezeichnet = Merker()
            withObservationTracking { _ = uhr.jetzt } onChange: { gezeichnet.an = true }
            stand = abends.addingTimeInterval(20 * 60)
            zentrale.post(name: name, object: nil)
            for _ in 0..<50 where uhr.jetzt != stand { try await Task.sleep(for: .milliseconds(10)) }
            XCTAssertTrue(gezeichnet.an, name.rawValue)
            XCTAssertEqual(uhr.jetzt, stand, name.rawValue)
            XCTAssertEqual(Claim.daysText(frist, now: uhr.jetzt), T("bought.lastDay"), name.rawValue)
        }
        XCTAssertEqual(Claim.remaining(w, now: uhr.jetzt), T("bought.lastDay"))
        XCTAssertTrue(Claim.expired(w, now: uhr.jetzt.addingTimeInterval(86_400)))
    }

    /// Die Frist liegt mittags: Von Berlin nach New York oder Tokio bleibt es derselbe Tag.
    func testDeadlineKeepsItsDayWhenTravelling() throws {
        var berlin = Calendar(identifier: .gregorian)
        berlin.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        for hour in [0, 9, 23] {
            let kauf = try XCTUnwrap(berlin.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: hour, minute: 30)))
            let frist = try XCTUnwrap(Watch.deadline(from: kauf, days: 14, calendar: berlin))
            for zone in ["Europe/Berlin", "America/New_York", "Asia/Tokyo", "America/Los_Angeles"] {
                var dort = Calendar(identifier: .gregorian)
                dort.timeZone = try XCTUnwrap(TimeZone(identifier: zone))
                XCTAssertEqual(dort.component(.day, from: frist), 31, "\(zone), gekauft \(hour) Uhr")
            }
        }
    }

    /// Jeder Treffer bewegt sich nur einmal; ein neuer, tieferer Preis ist ein neuer Treffer.
    func testHitPlaysOncePerHit() throws {
        let suite = "test.hits.\(UUID().uuidString)"
        let store = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { store.removePersistentDomain(forName: suite) }
        let id = UUID()
        XCTAssertTrue(PlayedHits.first(PlayedHits.key(id, price: 75), defaults: store))
        XCTAssertFalse(PlayedHits.first(PlayedHits.key(id, price: 75), defaults: store))
        XCTAssertTrue(PlayedHits.first(PlayedHits.key(id, price: 70), defaults: store))
    }

    /// Runde 7 (D2): Die Resttage stehen an jedem Tag der Frist groß unter dem Namen, danach nicht mehr; vorgelesen wird alles in einem Satz.
    func testRemainingDaysStandOnEveryPurchase() throws {
        let now = Date()
        let w = Watch.purchase(title: "Sauger", shop: "", link: "", paid: 399, currency: "EUR", date: now, days: 14)
        w.add(price: 369, source: .web, at: now.addingTimeInterval(3600))
        for (tag, text) in [(0, T("bought.left", 14)), (6, T("bought.left", 8)), (10, T("bought.left", 4)), (13, T("bought.left.one")), (14, T("bought.lastDay"))] {
            let dann = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: tag, to: now))
            XCTAssertEqual(Claim.remaining(w, now: dann), text, "Tag \(tag)")
        }
        XCTAssertNil(Claim.remaining(w, now: try XCTUnwrap(Calendar.current.date(byAdding: .day, value: 15, to: now))))
        let satz = Claim.spoken(w, now: now)
        for teil in ["Sauger", 399.0.money("EUR"), 369.0.money("EUR"), T("bought.claimable", 30.0.money("EUR")), T("bought.left", 14)] {
            XCTAssertTrue(satz.contains(teil), satz)
        }
    }

    /// Beispiele: Die Leuchte behält beim Treffer alle Messungen, heute kommt eine dazu.
    func testDemoHitKeepsEveryMeasurement() throws {
        for key in ["seedDemo", "shotHit"] { UserDefaults.standard.set(true, forKey: key) }
        defer { for key in ["seedDemo", "shotHit"] { UserDefaults.standard.removeObject(forKey: key) } }
        let c = try container()
        ShotDemo.seedIfNeeded(c.mainContext)
        let lamp = try XCTUnwrap(try c.mainContext.fetch(FetchDescriptor<Watch>()).filter { !$0.isPurchased }.sorted(by: PriceRules.closestFirst).first)
        for (a, b) in zip(lamp.steps.map(\.price), [93.9, 89.9, 86.9, 81.9, 76.9, 75]) { XCTAssertEqual(a, b, accuracy: 0.001) }
        XCTAssertEqual(lamp.steps.count, 6)
        XCTAssertEqual(PriceRules.status(lamp), .reached)
    }

    /// „08:02“, nicht „08:2“.
    func testMeasurementTimeHasTwoDigitMinutes() throws {
        let t = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 6, hour: 8, minute: 2)))
        XCTAssertTrue(t.markTime(t).contains(":02") || t.markTime(t).contains(".02"), t.markTime(t))
        XCTAssertTrue(t.spokenTime.contains("02"), t.spokenTime)
    }

    // MARK: Runde 7

    /// O5: „Gekauft“ öffnet nie mit einem Euro-Betrag neben „CHF“.
    func testPurchaseOpensWithThePriceOfItsCurrency() {
        let w = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", currency: "EUR", price: 99, source: .manual, targetPrice: 80)
        XCTAssertEqual(w.paidAtOpening, 99.0.editable, "Shop ohne Währungsangabe: der bekannte Preis")
        w.links[0].currency = "CHF"
        XCTAssertEqual(w.paidAtOpening, "", "Franken-Shop ohne gelesenen Preis: leer")
        w.links[0].price = 120
        XCTAssertEqual(w.paidAtOpening, 120.0.editable)
        w.links[0].currency = "EUR"
        XCTAssertEqual(w.paidAtOpening, 99.0.editable, "gleiche Währung: der zuletzt bekannte Preis")
        XCTAssertEqual(Watch(title: "Ware", shop: "Laden", price: 50, source: .manual).paidAtOpening, 50.0.editable)
    }

    /// O4: Wechselt der Nutzer den Shop, folgt der Vorschlag; ein getippter Preis bleibt.
    func testTypedPriceSurvivesAShopChange() {
        XCTAssertEqual(BoughtSheet.price(typed: "99,00", suggested: "99,00", next: "110,00"), "110,00")
        XCTAssertEqual(BoughtSheet.price(typed: "89,50", suggested: "99,00", next: "110,00"), "89,50")
    }

    /// O8: Kauftag und Frist gelten am Ort des Kaufs, auch am anderen Ende der Welt.
    func testDeadlineDayStaysTheOneOfThePurchase() throws {
        func ort(_ name: String) throws -> Calendar {
            var c = Calendar(identifier: .gregorian)
            c.timeZone = try XCTUnwrap(TimeZone(identifier: name))
            return c
        }
        for (hier, dort) in [("America/Los_Angeles", "Asia/Tokyo"), ("Europe/Berlin", "Pacific/Auckland"), ("Pacific/Auckland", "America/Los_Angeles"),
                             ("Europe/Berlin", "America/New_York")] {
            let kaufort = try ort(hier), reise = try ort(dort)
            for hour in [1, 12, 23] {
                let kauf = try XCTUnwrap(kaufort.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: hour, minute: 30)))
                let w = Watch(title: "Ware", shop: "x", price: 100, source: .manual, now: kauf)
                w.purchasedAt = kauf
                w.purchasePrice = 100
                w.deadline = Watch.deadline(from: kauf, days: 14, calendar: kaufort)
                w.purchaseZone = hier
                let was = "\(hier) → \(dort), \(hour) Uhr"
                let frist = try XCTUnwrap(w.deadlineDay(reise))
                XCTAssertEqual([reise.component(.year, from: frist), reise.component(.month, from: frist), reise.component(.day, from: frist)], [2026, 12, 31], was)
                XCTAssertEqual(reise.component(.day, from: w.purchaseDay(kauf, calendar: reise)), 17, was)
                // Am 31. zählt sie dort noch, am 1. nicht mehr.
                let letzter = try XCTUnwrap(reise.date(from: DateComponents(year: 2026, month: 12, day: 31, hour: 22)))
                XCTAssertNotNil(PriceRules.alert(for: w, newPrice: 80, now: letzter, calendar: reise), was)
                XCTAssertNil(PriceRules.alert(for: w, newPrice: 80, now: letzter.addingTimeInterval(3 * 3600), calendar: reise), was)
            }
        }
        // Neue Käufe merken sich den Ort; alte ohne das Feld rechnen wie bisher.
        let neu = Watch.purchase(title: "Ware", shop: "", link: "", paid: 10, currency: "EUR", date: Date(), days: 14)
        XCTAssertEqual(neu.purchaseZone, TimeZone.current.identifier)
        let gekauft = Watch(title: "Ware", shop: "x", price: 100, source: .manual)
        WatchService.buy(gekauft, paid: 90, date: Date(), days: 14, link: nil)
        XCTAssertEqual(gekauft.purchaseZone, TimeZone.current.identifier)
        neu.purchaseZone = nil
        XCTAssertEqual(neu.deadlineDay(), neu.deadline)
        neu.purchaseZone = "Unfug/Nirgends"
        XCTAssertEqual(neu.deadlineDay(), neu.deadline)
    }

    /// O8: Daten der vorigen Fassung (ohne das neue Feld) öffnen sich ohne Verlust.
    func testOldPurchasesStayReadable() throws {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent("alt-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: ordner, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: ordner) }
        let datei = ordner.appendingPathComponent("wachen.store")
        let frist = Date(timeIntervalSinceReferenceDate: 820_000_000)
        try autoreleasepool {
            let c = try ModelContainer(for: AlteFassung.Watch.self, configurations: ModelConfiguration(url: datei))
            let alt = AlteFassung.Watch()
            alt.title = "Sauger"
            alt.marks = [PriceMark(date: frist, price: 369, source: .web)]
            alt.purchasePrice = 399
            alt.purchasedAt = frist.addingTimeInterval(-14 * 86_400)
            alt.deadline = frist
            c.mainContext.insert(alt)
            try c.mainContext.save()
        }
        let c = try ModelContainer(for: Watch.self, configurations: ModelConfiguration(url: datei))
        let w = try XCTUnwrap(try c.mainContext.fetch(FetchDescriptor<Watch>()).first)
        XCTAssertEqual(w.title, "Sauger")
        XCTAssertEqual(w.current, 369)
        XCTAssertEqual(w.deadline, frist)
        XCTAssertNil(w.purchaseZone)
        XCTAssertEqual(w.deadlineDay(), frist)
        XCTAssertEqual(Claim.saving(w), 30)
    }

    /// O9: Ändert sich zwischen Löschen und Rückgängig etwas anderes, kommt die Messung nicht mehr zurück.
    func testUndoOnlyFitsTheStateItCameFrom() throws {
        func wache() -> Watch {
            let w = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", price: 120, source: .manual, targetPrice: 80, now: Date().addingTimeInterval(-9000))
            w.add(price: 100, source: .web, at: Date().addingTimeInterval(-600))
            return w
        }
        // Nichts passiert: zurück an ihre Stelle.
        var w = wache()
        var weg = try XCTUnwrap(w.take(w.sortedMarks[1].id))
        XCTAssertTrue(w.undo(weg))
        XCTAssertEqual(w.sortedMarks.map(\.price), [120, 100])
        XCTAssertFalse(w.undo(weg), "nur einmal")
        // Neue Währung mit neuer Treppe: kein Euro-Preis zwischen den Franken.
        w = wache()
        weg = try XCTUnwrap(w.take(w.sortedMarks[0].id))
        w.restart(in: "CHF")
        w.add(price: 95, source: .web)
        XCTAssertFalse(w.canUndo(weg))
        XCTAssertFalse(w.undo(weg))
        XCTAssertEqual(w.marks.map(\.price), [95])
        // Dazwischen geprüft: derselbe Preis steht nicht zweimal da.
        w = wache()
        weg = try XCTUnwrap(w.take(w.sortedMarks[1].id))
        w.links[0].price = 100
        w.links[0].readAt = Date()
        WatchService.settle(w)
        XCTAssertFalse(w.undo(weg))
        XCTAssertEqual(w.sortedMarks.map(\.price), [120, 100])
        // Dazwischen gekauft.
        w = wache()
        weg = try XCTUnwrap(w.take(w.sortedMarks[1].id))
        WatchService.buy(w, paid: 100, date: Date(), days: 14, link: w.links[0].id)
        XCTAssertFalse(w.canUndo(weg))
    }

    /// D1: Der Knopf nennt den Laden, zu dem er führt, und das ist der oberste, fett gesetzte.
    func testShopButtonNamesTheShopItOpens() {
        let w = Watch(title: "Ware", shop: "a.example", urlString: "https://a.example/p", price: 120, source: .manual)
        w.addLink("https://b.example/p")
        w.links[0].price = 90
        w.links[1].price = 80
        XCTAssertEqual(w.shopName, "b.example")
        XCTAssertEqual(w.shopURL?.host(), "b.example")
        XCTAssertEqual(w.rankedLinks.first?.displayShop, w.shopName)
        XCTAssertTrue(w.shopButton.contains("b.example"))
        w.links[1].inStock = false
        XCTAssertEqual(w.shopName, "a.example")
        XCTAssertEqual(w.shopURL?.host(), "a.example")
        XCTAssertEqual(Watch(title: "Ware", shop: "", price: 5, source: .manual).shopButton, T("hit.shop"))
    }

    /// D3: „Einfügen“ nimmt Links und Text an, sonst nichts, und reicht sie weiter.
    func testPasteButtonDeliversTheLink() throws {
        let host = PasteBar.Host()
        XCTAssertFalse(host.canPaste([NSItemProvider(object: UIImage())]))
        let kopiert: [NSItemProvider] = [NSItemProvider(object: "Schau mal: https://a.example/p" as NSString),
                                         NSItemProvider(object: try XCTUnwrap(NSURL(string: "https://a.example/p")))]
        for item in kopiert {
            XCTAssertTrue(host.canPaste([item]))
            let da = expectation(description: "Link kommt an")
            var text = ""
            host.onText = {
                text = $0
                da.fulfill()
            }
            host.paste(itemProviders: [item])
            wait(for: [da], timeout: 5)
            XCTAssertEqual(PriceRules.normalizedURL(text)?.absoluteString, "https://a.example/p")
        }
    }

    /// Lässt sich das Eingefügte nicht laden, kommt es leer an, und das Blatt sagt „Kein Link gefunden“.
    func testUnreadablePasteIsNotSilent() {
        let host = PasteBar.Host()
        let kaputt = NSItemProvider()
        kaputt.registerDataRepresentation(forTypeIdentifier: "public.utf8-plain-text", visibility: .all) { fertig in
            fertig(nil, CocoaError(.fileReadUnknown))
            return nil
        }
        XCTAssertTrue(host.canPaste([kaputt]))
        let da = expectation(description: "Meldung möglich")
        host.onText = {
            XCTAssertNil(PriceRules.normalizedURL($0))
            da.fulfill()
        }
        host.paste(itemProviders: [kaputt])
        wait(for: [da], timeout: 5)
    }

    /// Nur eine verweigerte Kamera hält auf; beim ersten Mal fragt iOS.
    func testBlockedCameraIsToldBeforeItOpens() {
        XCTAssertTrue(CameraPicker.gesperrt(.denied))
        XCTAssertTrue(CameraPicker.gesperrt(.restricted))
        XCTAssertFalse(CameraPicker.gesperrt(.notDetermined))
        XCTAssertFalse(CameraPicker.gesperrt(.authorized))
    }

    /// D5: Die Begrüßung schwingt einmal; ihr Endbild ist dieselbe Mulde wie beim Treffer.
    func testWelcomeRingsOnceAndEndsInTheDent() throws {
        let suite = "test.welcome.\(UUID().uuidString)"
        let store = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { store.removePersistentDomain(forName: suite) }
        XCTAssertFalse(PlayedHits.known(PlayedHits.welcome, defaults: store))
        XCTAssertTrue(PlayedHits.first(PlayedHits.welcome, defaults: store))
        XCTAssertTrue(PlayedHits.known(PlayedHits.welcome, defaults: store))
        XCTAssertFalse(PlayedHits.first(PlayedHits.welcome, defaults: store))
        let steps = Beispieltreppe.stufen(Date(timeIntervalSinceReferenceDate: 0), bisZiel: true)
        let g = StringGeometry(steps: steps, target: Beispieltreppe.ziel, size: CGSize(width: 393, height: 326), start: 0)
        XCTAssertEqual(g.line, 278, accuracy: 0.001)
        XCTAssertEqual(g.stairs.first?.x ?? -1, 0, accuracy: 0.001, "von der linken Kante")
        XCTAssertEqual(g.dotY(fall: 1, ring: 1) - g.line, 30, accuracy: 0.001, "dieselbe Tiefe wie beim Treffer")
        // Die Saite schwingt über, aber nie in das, was 24 pt darunter steht.
        let ueber = 1 + exp(-Double.pi * RingingStairs.damping / (1 - RingingStairs.damping * RingingStairs.damping).squareRoot())
        XCTAssertLessThan(StringGeometry.sag(CGFloat(ueber)) + StringGeometry.thick / 2, StringGeometry.below + 12)
    }

    // MARK: Runde 8

    /// O10: Zustimmung und Datenblatt sagen in jeder Sprache denselben Satz, und nirgends steht mehr, der KI-Dienst speichere nicht.
    func testPhotoSentenceIsTheSameEverywhere() throws {
        let satz = [
            "de": ("Wir speichern das Foto nicht.", "kann es kurz zur Missbrauchsabwehr vorhalten."),
            "en": ("We do not store the photo.", "may keep it for a short time to prevent abuse."),
            "fr": ("Nous ne conservons pas la photo.", "peut la garder brièvement pour prévenir les abus."),
            "es": ("Nosotros no guardamos la foto.", "puede conservarla brevemente para prevenir abusos."),
            "it": ("Noi non conserviamo la foto.", "può tenerla per breve tempo per prevenire gli abusi."),
            "pt": ("Nós não guardamos a foto.", "pode mantê-la por pouco tempo para prevenir abusos."),
            "nl": ("Wij bewaren de foto niet.", "kan hem korte tijd bewaren om misbruik te voorkomen."),
            "pl": ("My nie przechowujemy zdjęcia.", "może je krótko zachować, aby zapobiegać nadużyciom.")
        ]
        let falsch = ["dort nicht gespeichert", "speichert das Foto nicht", "not stored", "does not store", "y est pas conserv", "ne conserve pas", "no se guarda",
                      "IA no guarda", "non viene conservata", "non conserva la foto", "não fica lá", "não guarda a foto", "niet bewaard", "bewaart de foto niet",
                      "nie jest tam", "nie przechowuje zdj"]
        XCTAssertEqual(Set(satz.keys), Set(AppLang.codes))
        for (sprache, teile) in satz {
            let ordner = try XCTUnwrap(Bundle.main.path(forResource: sprache, ofType: "lproj"))
            let texte = try XCTUnwrap(NSDictionary(contentsOfFile: ordner + "/Localizable.strings") as? [String: String], sprache)
            for key in ["consent.body.stored", "sheet.out.1"] {
                let text = try XCTUnwrap(texte[key], sprache)
                XCTAssertTrue(text.contains(teile.0 + " ") && text.contains(teile.1), "\(sprache) \(key): \(text)")
            }
            for (key, text) in texte { for alt in falsch { XCTAssertFalse(text.contains(alt), "\(sprache) \(key): \(text)") } }
        }
    }

    /// O11: Foto und zufällige Kennung sind angegeben, beide nicht verknüpft und ohne Tracking, dazu der Grund für Datei-Zeitstempel.
    func testPrivacyManifestNamesWhatIsSent() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let liste = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: Any])
        XCTAssertEqual(liste["NSPrivacyTracking"] as? Bool, false)
        let daten = try XCTUnwrap(liste["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        XCTAssertEqual(Set(daten.compactMap { $0["NSPrivacyCollectedDataType"] as? String }),
                       ["NSPrivacyCollectedDataTypePhotosorVideos", "NSPrivacyCollectedDataTypeDeviceID"])
        for d in daten {
            XCTAssertEqual(d["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
            XCTAssertEqual(d["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
            XCTAssertEqual(d["NSPrivacyCollectedDataTypePurposes"] as? [String], ["NSPrivacyCollectedDataTypePurposeAppFunctionality"])
        }
        let zugriffe = try XCTUnwrap(liste["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let zeit = zugriffe.first { $0["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryFileTimestamp" }
        XCTAssertEqual(zeit?["NSPrivacyAccessedAPITypeReasons"] as? [String], ["C617.1"])
    }

    /// O12: Nach „Alle Daten löschen“ steht kein Schlüssel der App mehr da, außer dem, der mit Absicht bleibt.
    func testDeleteAllLeavesNoKeyBehind() throws {
        let suite = "test.alles.\(UUID().uuidString)"
        let store = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { store.removePersistentDomain(forName: suite) }
        for key in Prefs.erased + Prefs.kept { store.set("x", forKey: key) }
        let c = try container()
        ProfileView.erase(c.mainContext, defaults: store)
        XCTAssertEqual(Set((store.persistentDomain(forName: suite) ?? [:]).keys), Set(Prefs.kept))
        // Was die laufende App wirklich abgelegt hat, muss in einer der beiden Listen stehen. „preis.shared“ liegt in der App-Gruppe.
        let bekannt = Set(Prefs.erased + Prefs.kept)
        let eigene = (UserDefaults.standard.persistentDomain(forName: Bundle.main.bundleIdentifier ?? "") ?? [:]).keys
            .filter { $0.hasPrefix("preis.") || $0.hasPrefix("core.") || $0.hasPrefix("app.") }
        XCTAssertEqual(eigene.filter { !bekannt.contains($0) }, [])
        // Und die zwischengespeicherten Shop-Seiten samt Cookies.
        let cache = URLCache(memoryCapacity: 1_000_000, diskCapacity: 0), seite = URLRequest(url: URL(string: "https://a.example/p")!)
        let antwort = try XCTUnwrap(HTTPURLResponse(url: seite.url!, statusCode: 200, httpVersion: nil, headerFields: nil))
        cache.storeCachedResponse(CachedURLResponse(response: antwort, data: Data("x".utf8)), for: seite)
        ProfileView.forgetShopPages(cache: cache)
        XCTAssertNil(cache.cachedResponse(for: seite))
        XCTAssertEqual(HTTPCookieStorage.shared.cookies?.count ?? 0, 0)
    }

    /// O13: Ein zweiter Link lässt nichts von der ersten Seite stehen, außer der Nutzer hat es selbst geschrieben.
    func testSecondLinkTakesNothingFromTheFirstPage() {
        let seite = PageFill(url: "https://a.example/p", title: "Kopfhörer", shop: "a.example", price: 99.0.editable, shipping: 4.9.editable)
        XCTAssertEqual(seite.cleared(seite), PageFill(), "unverändert: alles leer")
        var eigene = seite
        eigene.title = "Geschenk für Anna"
        eigene.shipping = 0.0.editable
        XCTAssertEqual(seite.cleared(eigene), PageFill(title: "Geschenk für Anna", shipping: 0.0.editable))
        XCTAssertEqual(PageFill().cleared(eigene), PageFill(title: eigene.title, shop: eigene.shop, price: eigene.price, shipping: eigene.shipping),
                       "vor der ersten Seite geschrieben: bleibt")
        // „Shop-Seite“ heißt ein Preis nur, wenn er unverändert von genau dieser Adresse kommt.
        XCTAssertTrue(seite.isPagePrice(99.0.editable, link: "https://a.example/p"))
        XCTAssertFalse(seite.isPagePrice(99.0.editable, link: "https://b.example/p"))
        XCTAssertFalse(seite.isPagePrice(89.0.editable, link: "https://a.example/p"))
        XCTAssertFalse(PageFill(url: "https://b.example/p").isPagePrice("", link: "https://b.example/p"), "Seite ohne lesbaren Preis")
    }

    /// O14, V4: Drei Ziffern nach dem einzigen Trennzeichen sind in jeder Region Tausender, außer davor kann keiner stehen.
    func testThreeDigitsAreThousands() {
        let faelle: [(String, Double)] = [("0,587", 0.587), ("0.587", 0.587), (".587", 0.587), ("1299,000", 1299), ("1.299.000", 1_299_000), ("1.299,00 €", 1299),
                                          ("1,299.00", 1299), ("19,99", 19.99), ("19.9", 19.9), ("1,799", 1799), ("1.799", 1799), ("1.299 €", 1299), ("CHF 1’299", 1299),
                                          ("12,999", 12_999), ("1,29", 1.29), ("1.2", 1.2)]
        for (text, soll) in faelle {
            XCTAssertEqual(PriceParser.number(text), soll, text)
        }
        XCTAssertEqual(PriceParser.machineNumber("1,299"), 1299)
        XCTAssertEqual(PriceParser.machineNumber("0,587"), 0.587)
    }

    /// D2: Unter der Leiste steht das Ende der Frist, umbrochen wird nur vor dem Datum; danach steht nichts mehr da.
    func testReturnDateIsNamedInWords() throws {
        let now = Date()
        let w = Watch.purchase(title: "Sauger", shop: "", link: "", paid: 399, currency: "EUR", date: now, days: 14)
        let tag = try XCTUnwrap(w.deadlineDay()).shortDay.replacingOccurrences(of: " ", with: "\u{00A0}")
        let text = try XCTUnwrap(Claim.returnUntil(w, now: now))
        XCTAssertEqual(text, T("bought.returnUntil", tag))
        XCTAssertTrue(text.hasSuffix(tag))
        XCTAssertNil(Claim.returnUntil(w, now: now.addingTimeInterval(16 * 86_400)))
    }

    /// D3: Laden und Versand sind zwei Teile; fehlt einer, bleibt kein loser Punkt.
    func testPlaceLineHasNoLooseDot() {
        let laden = Watch(title: "Ware", shop: "Laden", price: 50, source: .photo, targetPrice: 60)
        XCTAssertEqual(TrefferOrt.teile(laden), [T("hit.at", "Laden")])
        laden.shipping = 4.9
        XCTAssertEqual(TrefferOrt.teile(laden), [T("hit.at", "Laden"), T("price.withShipping", 4.9.money("EUR"))])
        // Führt ein Knopf zum Shop, nennt er ihn schon.
        let online = Watch(title: "Ware", shop: "a.example", urlString: "https://a.example/p", price: 50, source: .web, targetPrice: 60)
        XCTAssertEqual(TrefferOrt.teile(online), [])
    }

    // MARK: Runde 9

    /// Alle Treppen: Stufen im selben Verhältnis wie die Beträge, auch wenn die Treppe wegen eines kleinen Rests gestaucht wird.
    func testOneScaleForEveryStep() {
        let preise = [93.9, 89.9, 86.9, 81.9, 76.9]
        for (oben, linie) in [(2.0, 61.0), (26, 106), (14, 84), (2, 172)] as [(CGFloat, CGFloat)] {
            let m = Massstab(preise, ziel: 75, oben: oben, linie: linie)
            XCTAssertEqual(m.y(93.9), oben, accuracy: 0.001)
            XCTAssertEqual(m.y(75), linie)
            XCTAssertGreaterThanOrEqual(linie - m.y(76.9), Massstab.abstand - 0.001)
            for (a, b) in zip(preise, preise.dropFirst()) { XCTAssertEqual((m.y(b) - m.y(a)) / CGFloat(a - b), m.k, accuracy: 0.001) }
        }
        let klein = Massstab(preise, ziel: 75, oben: 2, linie: 61)
        for (i, soll) in [11.3, 8.5, 14.1, 14.1].enumerated() { XCTAssertEqual(klein.y(preise[i + 1]) - klein.y(preise[i]), CGFloat(soll), accuracy: 0.1) }
        // Nur ein Preis: oben. Alles erreicht: auf der Linie.
        XCTAssertEqual(Massstab([284], ziel: 279, oben: 14, linie: 84).y(284), 14)
        XCTAssertEqual(Massstab([70, 60], ziel: 75, oben: 14, linie: 84).y(70), 84)
    }

    private func gelesen(_ url: String = "https://a.example/p", vor sekunden: TimeInterval, _ now: Date, fehler: String = "") -> Watch {
        let w = Watch(title: "Ware", shop: "", urlString: url, price: 120, source: .manual, targetPrice: 100)
        w.links[0].readAt = now.addingTimeInterval(-sekunden)
        w.links[0].checkedAt = now.addingTimeInterval(fehler.isEmpty ? -sekunden : 0)
        w.links[0].error = fehler
        w.lastCheck = w.links[0].readAt
        return w
    }

    /// Die Prüfzeile sagt genau, was der Code tut: gratis nur beim Öffnen, mit Plus auch im Hintergrund, ohne Link nie.
    func testCheckLineFollowsTheRules() throws {
        let now = try XCTUnwrap(Calendar.current.date(bySettingHour: 18, minute: 30, second: 0, of: Date()))
        let w = gelesen(vor: 600, now), um = T("check.last", now.addingTimeInterval(-600).stempel(now))
        func zeile(_ list: [Watch], plus: Bool, hintergrund: Bool = true, laeuft: Bool = false) -> Pruefstand {
            Pruefstand.zeile(list, plus: plus, hintergrund: hintergrund, laeuft: laeuft, now: now)
        }
        XCTAssertEqual(zeile([w], plus: false), Pruefstand(wann: T("check.open"), zuletzt: um, bietetPlus: true))
        XCTAssertEqual(zeile([w], plus: true), Pruefstand(wann: T("check.background"), zuletzt: um))
        XCTAssertEqual(zeile([w], plus: true, hintergrund: false), Pruefstand(wann: T("check.open"), zuletzt: um), "Hintergrundaktualisierung in iOS aus")
        XCTAssertEqual(zeile([w], plus: true, laeuft: true), Pruefstand(wann: T("detail.checking")))
        let laden = Watch(title: "Laden", shop: "Laden", price: 10, source: .photo)
        XCTAssertEqual(zeile([laden], plus: false), Pruefstand(wann: T("check.noLink")))
        // Noch nie geprüft: keine Zeit, auch nicht die des Öffnens.
        let neu = Watch(title: "Neu", shop: "", urlString: "https://a.example/n", price: 10, source: .manual)
        XCTAssertNil(zeile([neu], plus: false).zuletzt)
        // Es zählt die jüngste echte Prüfung der gezeigten Wachen; daneben steht, was ohne Link ist, nicht im Weg.
        XCTAssertEqual(zeile([gelesen(vor: 90_000, now), laden, w], plus: true).zuletzt, um)
    }

    /// Ein gescheiterter Versuch ist keine Prüfung und wird so genannt.
    func testFailedCheckIsNeverShownAsChecked() async throws {
        let now = Date()
        for fehler in ["network", "blocked", "noPrice"] {
            let w = gelesen(vor: 7200, now, fehler: fehler)
            let zeile = Pruefstand.zeile([w], plus: false, hintergrund: true, laeuft: false, now: now)
            XCTAssertEqual(zeile.zuletzt, T("check.failed", now.stempel(now)), fehler)
            // Geht wenigstens eine Seite, gilt deren Zeit; die andere sagt es in ihrer Zeile.
            let gut = gelesen("https://b.example/p", vor: 60, now)
            XCTAssertEqual(Pruefstand.zeile([w, gut], plus: false, hintergrund: true, laeuft: false, now: now).zuletzt,
                           T("check.last", now.addingTimeInterval(-60).stempel(now)))
            XCTAssertNotNil(StatusText.problem(w) ?? StatusText.note(w), fehler)
        }
        // Durch den echten Ablauf: gelesen, dann ohne Netz, dann gesperrt.
        let w = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", price: 120, source: .manual, targetPrice: 100)
        await WatchService.check(w, fetcher: fetcher(["https://a.example/p": page("110.00")]), center: FakeCenter())
        let echt = try XCTUnwrap(Pruefstand.gelesen(w))
        await WatchService.check(w, fetcher: fetcher([:]), center: FakeCenter())
        XCTAssertEqual(Pruefstand.gelesen(w), echt)
        XCTAssertNotNil(Pruefstand.gescheitert([w]))
        XCTAssertEqual(PriceRules.status(w), .left(10), "ohne Netz bleibt der bekannte Abstand stehen")
        await WatchService.check(w, fetcher: fetcher(["https://a.example/p": "<html></html>"]), center: FakeCenter())
        XCTAssertEqual(Pruefstand.gelesen(w), echt)
        XCTAssertEqual(PriceRules.status(w), .hint("noPrice"))
        await WatchService.check(w, fetcher: fetcher(["https://a.example/p": page("110.00")]), center: FakeCenter())
        XCTAssertNil(Pruefstand.gescheitert([w]))
    }

    /// Was die Texte versprechen, steht so im Ablauf: höchstens stündlich, ohne Link nie, im Hintergrund nur mit Plus.
    func testChecksHappenOnlyWhenTheTextsSaySo() async {
        let traffic = Traffic(), html = page("90.00")
        let f = PriceFetcher { request in
            await traffic.start(request.url!.absoluteString)
            await traffic.end()
            return (Data(html.utf8), HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!)
        }
        let laden = Watch(title: "Laden", shop: "Laden", price: 120, source: .photo, targetPrice: 100)
        let w = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", price: 120, source: .manual, targetPrice: 100)
        for _ in 0..<3 { await WatchService.refreshAll([laden, w], fetcher: f, center: FakeCenter()) }
        var n = await traffic.order.count
        XCTAssertEqual(n, 1, "die Ladenwache nie, die andere höchstens einmal in der Stunde")
        XCTAssertNil(laden.lastCheck)
        w.lastCheck = Date().addingTimeInterval(-PriceRules.minInterval)
        await WatchService.refreshAll([w], fetcher: f, center: FakeCenter())
        n = await traffic.order.count
        XCTAssertEqual(n, 2)
        let vorher = UserDefaults.standard.object(forKey: Prefs.backgroundKey)
        defer { UserDefaults.standard.set(vorher, forKey: Prefs.backgroundKey) }
        UserDefaults.standard.set(false, forKey: Prefs.backgroundKey)
        XCTAssertFalse(BackgroundCheck.schedule(), "ohne Plus keine Hintergrundprüfung")
    }

    /// Kein Text verspricht mehr als der Ablauf: Wo das Prüfen erklärt wird, stehen Öffnen und Plus dabei, die alten Zusagen sind weg.
    func testTextsPromiseOnlyWhatHappens() throws {
        let alt = ["melden wir uns", "meldet sich", "wacht weiter", "Nachkauf-Wache", "keeps watching", "we’ll let you know", "Ziel erreicht"]
        for sprache in AppLang.codes {
            let ordner = try XCTUnwrap(Bundle.main.path(forResource: sprache, ofType: "lproj"))
            let texte = try XCTUnwrap(NSDictionary(contentsOfFile: ordner + "/Localizable.strings") as? [String: String], sprache)
            for key in ["q.welcome.line", "bought.empty", "bought.hint"] {
                let text = try XCTUnwrap(texte[key])
                XCTAssertTrue(text.contains("Plus") && text.contains("LimitBell"), "\(sprache) \(key): \(text)")
            }
            for key in ["settings.alarms.plus"] { XCTAssertTrue(try XCTUnwrap(texte[key]).contains("Plus"), sprache) }
            XCTAssertTrue(try XCTUnwrap(texte["paywall.sub"]).contains("iOS"), sprache)
            // Bezahlseite: Grenzen der Gratis-Fassung, Kündigungsfrist, Betrag und Zeitraum fehlen in keiner Sprache.
            for key in ["paywall.b.unlimited", "paywall.b.photos"] { XCTAssertTrue(try XCTUnwrap(texte[key]).contains("%d"), "\(sprache) \(key)") }
            XCTAssertTrue(try XCTUnwrap(texte["pay.renews"]).contains("24"), sprache)
            for key in ["pay.line", "pay.line.trial"] { XCTAssertTrue(try XCTUnwrap(texte[key]).contains("%2$@"), "\(sprache) \(key)") }
            for (key, text) in texte { for a in alt { XCTAssertFalse(text.contains(a), "\(sprache) \(key): \(text)") } }
        }
    }

    /// Der Titel zählt nur, was auch geprüft wird, und nennt dazu die ganze Liste, sobald etwas ungeprüft ist.
    func testListTitleCountsOnlyLinkedWatches() {
        let laden = Watch(title: "Laden", shop: "Laden", price: 120, source: .photo, targetPrice: 100)
        func mitLink(_ n: Int) -> [Watch] { (0..<n).map { Watch(title: "W\($0)", shop: "", urlString: "https://a.example/\($0)", price: 120, source: .manual, targetPrice: 100) } }
        XCTAssertEqual(WatchListView.titel([laden]), T("list.title.none"))
        XCTAssertEqual(WatchListView.titel(mitLink(1)), T("list.title.one"))
        XCTAssertEqual(WatchListView.titel(mitLink(4)), T("list.title.many", 4))
        XCTAssertEqual(WatchListView.titel(mitLink(1) + [laden]), T("list.title.some", 1, 2))
        XCTAssertEqual(WatchListView.titel(mitLink(4) + [laden]), T("list.title.some", 4, 5))
        laden.targetPrice = 120
        XCTAssertEqual(WatchListView.titel([laden]), T("hit.title"))
        XCTAssertEqual(StatusText.note(laden), T("check.noLink"))
    }

    /// O16: iOS lädt nur verschlüsselt, also wird jede Adresse zu https, auch schon gespeicherte.
    func testLinksWithoutHttpsAreLoadedEncrypted() async {
        for text in ["shop.de/p/1", "http://shop.de/p/1", "https://shop.de/p/1", "http://shop.de:80/p/1"] {
            XCTAssertEqual(PriceRules.normalizedURL(text)?.absoluteString, "https://shop.de/p/1", text)
        }
        XCTAssertEqual(PriceRules.normalizedURL("laden.example/p/1?farbe=rot")?.absoluteString, "https://laden.example/p/1?farbe=rot")
        for text in ["kein link", "19.99", "Ware", "1.299"] { XCTAssertNil(PriceRules.normalizedURL(text), text) }
        let w = Watch(title: "Ware", shop: "", urlString: "http://a.example/p", price: 120, source: .manual, targetPrice: 100)
        let ok = await WatchService.check(w, fetcher: fetcher(["https://a.example/p": page("90.00")]), center: FakeCenter())
        XCTAssertTrue(ok)
        XCTAssertEqual(w.current, 90)
    }

    /// Im Feld steht die Adresse ohne Anfang; geholt und gesichert wird dieselbe wie vorher.
    func testShownAddressLeadsToTheSamePage() throws {
        for text in ["https://shop-a.example/p/1", "https://www.shop.de/p/1?a=b", "https://shop.de/p/x%20y"] {
            let url = try XCTUnwrap(URL(string: text))
            XCTAssertEqual(PriceRules.normalizedURL(AddWatchView.kurz(url))?.absoluteString, text)
        }
        XCTAssertEqual(AddWatchView.kurz(try XCTUnwrap(URL(string: "https://shop.de/p/1"))), "shop.de/p/1")
    }

    /// O18: Eine gewählte Ausführung ersetzt nur einen leeren oder von der Seite geholten Namen.
    func testVariantKeepsTheOwnName() {
        let seite = PageFill(url: "https://a.example/p", title: "Handy")
        XCTAssertEqual(seite.named("Handy", variant: "Handy 128 GB"), "Handy 128 GB")
        XCTAssertEqual(seite.named("  ", variant: "Handy 128 GB"), "Handy 128 GB")
        XCTAssertEqual(seite.named("Geschenk für Anna", variant: "Handy 128 GB"), "Geschenk für Anna")
        XCTAssertEqual(seite.named("Handy", variant: ""), "Handy")
    }

    /// O19: Auch die Teilen-Erweiterung nennt ihren Zugriff auf die App-Gruppe.
    func testShareExtensionHasItsPrivacyManifest() throws {
        let ordner = try XCTUnwrap(Bundle.main.builtInPlugInsURL).appendingPathComponent("PreiswachtTeilen.appex")
        let liste = try XCTUnwrap(NSDictionary(contentsOf: ordner.appendingPathComponent("PrivacyInfo.xcprivacy")) as? [String: Any])
        XCTAssertEqual(liste["NSPrivacyTracking"] as? Bool, false)
        XCTAssertEqual((liste["NSPrivacyCollectedDataTypes"] as? [Any])?.count, 0)
        let zugriffe = try XCTUnwrap(liste["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        XCTAssertEqual(zugriffe.compactMap { $0["NSPrivacyAccessedAPIType"] as? String }, ["NSPrivacyAccessedAPICategoryUserDefaults"])
        XCTAssertEqual(zugriffe.first?["NSPrivacyAccessedAPITypeReasons"] as? [String], ["1C8F.1"])
    }

    /// Oben steht der Kauf, bei dem Geld zurückzuholen ist; Titel und Betrag sagen, was los ist.
    func testPurchasesAreOrderedAndNamed() throws {
        let now = Date()
        func kauf(_ name: String, tage: Int, heute: Double?, link: Bool = true) -> Watch {
            let start = Calendar.current.date(byAdding: .day, value: -tage, to: now) ?? now
            let w = Watch.purchase(title: name, shop: "", link: link ? "https://a.example/\(name)" : "", paid: 100, currency: "EUR", date: start, days: 14)
            if let heute {
                w.add(price: heute, source: .web, at: now)
                if link { w.links[0].readAt = now }
            }
            return w
        }
        let frueh = kauf("frueh", tage: 2, heute: 90), spaet = kauf("spaet", tage: 10, heute: 80), gleich = kauf("gleich", tage: 12, heute: 100)
        let vorbei = kauf("vorbei", tage: 20, heute: 50), laden = kauf("laden", tage: 1, heute: nil, link: false), teurer = kauf("teurer", tage: 3, heute: 110)
        XCTAssertEqual(Claim.sortiert([vorbei, gleich, frueh, laden, spaet], now: now).map(\.title), ["spaet", "frueh", "gleich", "laden", "vorbei"])
        XCTAssertEqual([spaet, gleich, vorbei, laden].map { Claim.titel($0, now: now) },
                       [T("bought.title.cheaper"), T("bought.title.same"), T("bought.expired") + ".", T("bought.title.unknown")])
        XCTAssertEqual(Claim.betrag(spaet, now: now), T("bought.claimable", 20.0.money("EUR")))
        XCTAssertEqual(Claim.betrag(gleich, now: now), T("bought.nowShort", 100.0.money("EUR")))
        XCTAssertEqual(Claim.betrag(teurer, now: now), T("bought.nowShort", 110.0.money("EUR")))
        for w in [vorbei, laden] { XCTAssertEqual(Claim.betrag(w, now: now), T("bought.paidShort", 100.0.money("EUR"))) }
        XCTAssertTrue(Claim.zeigtVerlauf(gleich, now: now))
        XCTAssertFalse(Claim.zeigtVerlauf(spaet, now: now))
    }

    /// Lange Namen werden an einer Wortgrenze gekürzt und passen samt Pfeil in zwei Zeilen.
    func testLongNamesEndAtAWord() {
        let name = "Kabellose Kopfhörer mit Geräuschunterdrückung und Ladeschale in Mitternachtsblau"
        let kurz = Kuerzer.passend(name, breite: 240, size: 17)
        XCTAssertTrue(kurz.hasSuffix(" …"), kurz)
        XCTAssertTrue(name.hasPrefix(kurz.dropLast(2)), kurz)
        XCTAssertTrue(name.split(separator: " ").contains { kurz.dropLast(2).hasSuffix($0) }, kurz)
        XCTAssertEqual(Kuerzer.passend("Stehleuchte", breite: 240, size: 17), "Stehleuchte")
    }

    /// Zweizeilige Titel: beide Zeilen etwa gleich lang, nichts geht verloren; passt er in eine, bleibt er so.
    func testTitlesBreakEvenly() {
        let titel = "Was soll billiger werden?", eine = Typo.width(titel, 38, .semibold)
        XCTAssertEqual(Umbruch.gleichmaessig(titel, breite: eine + 1, size: 38), titel)
        let zwei = Umbruch.gleichmaessig(titel, breite: eine * 0.8, size: 38)
        XCTAssertEqual(zwei, "Was soll\nbilliger werden?")
        XCTAssertEqual(Umbruch.gleichmaessig(titel, breite: eine * 0.3, size: 38), titel, "passt auch in zwei Zeilen nicht")
    }

    /// „9:41“ heute, sonst der Tag; der Verlauf nennt Tag und Uhrzeit, der Tag wird überall gleich geschrieben.
    func testDatesHaveOneForm() throws {
        let cal = Calendar.current
        let jetzt = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 24, hour: 9, minute: 41)))
        let gestern = jetzt.addingTimeInterval(-86_400)
        XCTAssertFalse(jetzt.stempel(jetzt).hasPrefix("0"))
        XCTAssertTrue(jetzt.stempel(jetzt).contains("41"))
        XCTAssertEqual(gestern.stempel(jetzt), gestern.tag)
        XCTAssertTrue(gestern.markTime(jetzt).hasPrefix(gestern.tag + ", "))
        XCTAssertTrue(gestern.addingTimeInterval(-340 * 86_400).markTime(jetzt).contains("2026"))
        XCTAssertFalse(jetzt.shortDay.contains(","))
    }

    // MARK: Runde 10

    /// S1: Nach einem geholten Link ohne lesbaren Preis lässt sich im Reiter Foto fotografieren; in den anderen nur nach einem Foto.
    func testPhotoIsOfferedAfterALinkWasFetched() {
        XCTAssertEqual(AddWatchView.fotoTitel(.photo, hadPhoto: false), "add.camera")
        XCTAssertEqual(AddWatchView.fotoTitel(.photo, hadPhoto: true), "add.camera.again")
        XCTAssertEqual(AddWatchView.fotoTitel(.hand, hadPhoto: true), "add.camera.again")
        XCTAssertNil(AddWatchView.fotoTitel(.link, hadPhoto: false))
        // Der Link steht vorn: Nur mit ihm prüft die App.
        XCTAssertEqual(AddWatchView.Way.allCases, [.link, .photo, .hand])
    }

    /// Ohne Link heißt der volle Knopf nie „Wache anlegen“; eine andere Adresse wird erst geholt.
    func testFormAsksForTheLinkBeforeItWatches() {
        func knopf(_ link: String, geholt: String = "", entwurf: Bool = true) -> AddWatchView.Abschluss { .von(link: link, geholt: geholt, hatEntwurf: entwurf) }
        for leer in ["", "   ", "kein link"] {
            XCTAssertEqual(knopf(leer), .linkFehlt)
            XCTAssertEqual(knopf(leer, geholt: "https://a.example/p"), .linkFehlt, "Link wieder gelöscht")
        }
        XCTAssertEqual(knopf("a.example/p"), .anlegen, "nach einem Foto eingefügt")
        XCTAssertEqual(knopf("a.example/p", geholt: "https://a.example/p"), .anlegen)
        XCTAssertEqual(knopf("b.example/p", geholt: "https://a.example/p"), .holen)
        XCTAssertEqual(knopf("b.example/p", geholt: "https://a.example/p", entwurf: false), .anlegen)
        // Die geholte Seite nannte keinen Preis: Der Knopf verspricht keine Prüfung. Eine andere Seite wird trotzdem erst geholt.
        XCTAssertEqual(AddWatchView.Abschluss.von(link: "a.example/p", geholt: "https://a.example/p", hatEntwurf: true, lesbar: false), .merken)
        XCTAssertEqual(AddWatchView.Abschluss.von(link: "b.example/p", geholt: "https://a.example/p", hatEntwurf: true, lesbar: false), .holen)
    }

    /// Titel, Zeile und Ausweg folgen dem echten Ablauf: gesperrt, ohne Preis, „ab“-Preis, Ausführungen, ohne Netz, wieder lesbar.
    func testOnlyCheckedPricesCountAsWatched() async {
        let gut = Watch(title: "Gut", shop: "", urlString: "https://b.example/p", price: 50, source: .manual, targetPrice: 40)
        let w = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", price: 120, source: .manual, targetPrice: 100)
        XCTAssertEqual(WatchListView.titel([gut, w]), T("list.title.many", 2))
        let ab = #"<script type="application/ld+json">{"@type":"Product","name":"Schuh","offers":{"@type":"AggregateOffer","lowPrice":"79.00","highPrice":"129.00","priceCurrency":"EUR"}}</script>"#
        for (seite, erwartet) in [("<html></html>", Stoerung.keinPreis), (ab, .abPreis), (twoVariants, .ausfuehrung)] {
            await WatchService.check(w, fetcher: fetcher(["https://a.example/p": seite]), center: FakeCenter())
            XCTAssertEqual(Pruefstand.stoerung(w), erwartet)
            XCTAssertEqual(WatchListView.titel([gut, w]), T("list.title.some", 1, 2))
            XCTAssertNil(StatusText.meldung(w), "den Grund sagt schon die Zeile mit dem Ausweg")
            XCTAssertFalse(erwartet.grund.isEmpty || erwartet.tat.isEmpty)
        }
        let gesperrt = PriceFetcher { request in
            (Data(), HTTPURLResponse(url: request.url!, statusCode: 403, httpVersion: nil, headerFields: nil)!)
        }
        await WatchService.check(w, fetcher: gesperrt, center: FakeCenter())
        XCTAssertEqual(Pruefstand.stoerung(w), .gesperrt)
        XCTAssertEqual(WatchListView.titel([w]), T("list.title.some", 0, 1))
        // Ohne Netz hat die App nichts Neues erfahren: Der Shop gilt weiter als gesperrt, bis die Seite wieder gelesen wurde.
        await WatchService.check(w, fetcher: fetcher([:]), center: FakeCenter())
        XCTAssertEqual(Pruefstand.stoerung(w), .gesperrt)
        XCTAssertEqual(WatchListView.titel([gut, w]), T("list.title.some", 1, 2))
        await WatchService.check(w, fetcher: fetcher(["https://a.example/p": page("110.00")]), center: FakeCenter())
        XCTAssertNil(Pruefstand.stoerung(w))
        XCTAssertEqual(WatchListView.titel([gut, w]), T("list.title.many", 2))
        // Ein Shop in fremder Währung wird gelesen, aber nicht mit dem Wunschpreis verglichen.
        XCTAssertTrue(Pruefstand.prueftSelbst(w))
        w.links[0].currency = "CHF"
        XCTAssertEqual(w.suggestedCurrency, "CHF")
        XCTAssertFalse(Pruefstand.prueftSelbst(w))
    }

    /// „Link einfügen“ in der Zeile einer gemerkten Ware: Danach prüft die App sie selbst.
    func testAddingALinkTurnsAMemoIntoAWatch() async {
        let laden = Watch(title: "Laufschuhe", shop: "Laden", price: 120, source: .photo, targetPrice: 100)
        XCTAssertEqual(Pruefstand.stoerung(laden), .link)
        XCTAssertEqual(WatchListView.titel([laden]), T("list.title.none"))
        XCTAssertFalse(laden.addLink("kein link"))
        XCTAssertEqual(Pruefstand.stoerung(laden), .link)
        XCTAssertTrue(laden.addLink("a.example/p"))
        await WatchService.check(laden, fetcher: fetcher(["https://a.example/p": page("110.00")]), center: FakeCenter())
        XCTAssertEqual(laden.current, 110)
        XCTAssertNil(Pruefstand.stoerung(laden))
        XCTAssertEqual(WatchListView.titel([laden]), T("list.title.one"))
    }

    /// S3: Ohne Preis seit dem Kauf behauptet der Titel nicht „Noch nicht billiger.“; nach einer Prüfung schon.
    func testPurchaseTitleSaysOnlyWhatIsKnown() async {
        let w = Watch.purchase(title: "Ware", shop: "", link: "https://a.example/p", paid: 100, currency: "EUR", date: Date().addingTimeInterval(-86_400), days: 14)
        XCTAssertEqual(Claim.titel(w, now: Date()), T("bought.title.unknown"))
        await WatchService.check(w, fetcher: fetcher([:]), center: FakeCenter())
        XCTAssertEqual(Claim.titel(w, now: Date()), T("bought.title.unknown"), "gescheitert ist nicht geprüft")
        await WatchService.check(w, fetcher: fetcher(["https://a.example/p": page("100.00")]), center: FakeCenter())
        XCTAssertEqual(Claim.titel(w, now: Date()), T("bought.title.same"))
        await WatchService.check(w, fetcher: fetcher(["https://a.example/p": page("80.00")]), center: FakeCenter())
        XCTAssertEqual(Claim.titel(w, now: Date()), T("bought.title.cheaper"))
    }

    /// S4: Vor dem Kauf zählt der Versand mit, danach zeigt jede Stelle dieselbe Messung ohne ihn.
    func testPurchaseShowsPricesWithoutShipping() {
        let w = Watch(title: "Ware", shop: "", urlString: "https://a.example/p", price: 70.1, source: .web, targetPrice: 75, shipping: 4.9)
        XCTAssertEqual(w.aufschlag, 4.9)
        XCTAssertEqual((w.current ?? 0) + w.aufschlag, w.currentTotal ?? 0, accuracy: 0.001)
        WatchService.buy(w, paid: 70.1, date: Date(), days: 14, link: w.links[0].id)
        XCTAssertEqual(w.aufschlag, 0)
        XCTAssertEqual(Claim.betrag(w, now: Date()), T("bought.nowShort", ((w.current ?? 0) + w.aufschlag).money("EUR")))
    }

    /// S5: Der Hinweis steht nur da, wenn wirklich eine Erinnerung ausfiele. Die Zeit ist dieselbe wie die der geplanten Mitteilung.
    func testMissingReminderIsNamed() async throws {
        let now = Date()
        func kauf(_ tage: Int) -> Watch { Watch.purchase(title: "Ware", shop: "", link: "", paid: 10, currency: "EUR", date: now, days: tage) }
        let lang = kauf(14), kurz = kauf(1)
        XCTAssertTrue(Claim.erinnerungFaelltAus([kurz, lang], mitteilungenAus: true, now: now))
        XCTAssertFalse(Claim.erinnerungFaelltAus([kurz, lang], mitteilungenAus: false, now: now))
        XCTAssertFalse(Claim.erinnerungFaelltAus([kurz], mitteilungenAus: true, now: now), "zwei Tage vorher ist schon vorbei")
        let center = FakeCenter()
        await WatchService.planDeadlines([kurz, lang], center: center, now: now)
        let geplant = await center.planned, soll = try XCTUnwrap(WatchService.erinnerung(lang, now: now))
        XCTAssertEqual(Array(geplant.values), [soll])
        lang.archived = true
        XCTAssertFalse(Claim.erinnerungFaelltAus([lang], mitteilungenAus: true, now: now))
    }

    /// S7: In der Liste kurz, auf der Seite der Wache der ganze Name; ein sehr langer kleiner, damit der Preis oben bleibt.
    func testWatchPageShowsTheWholeName() {
        let name = "Smartphone Modell Zwölf mit Hülle und Ladegerät in Mitternachtsblau, 256 GB"
        XCTAssertFalse(Kuerzer.passend(name, breite: 240, size: 17).hasSuffix("256 GB"))
        XCTAssertEqual(Titel.stil(name, zeilen: nil), .text)
        XCTAssertEqual(Titel.stil("Stehleuchte", zeilen: nil), .titel)
        XCTAssertEqual(Titel.stil(name, zeilen: 2), .titel, "Überschriften der App bleiben groß")
        XCTAssertTrue(Umbruch.gleichmaessig(name, breite: 240, size: 17).replacingOccurrences(of: "\n", with: " ") == name)
    }

    /// Größte Schrift: Passt das längste Wort des Titels nicht neben „Abbrechen“, wird es nicht abgeschnitten, sondern bekommt die ganze Zeile.
    func testSheetTitleIsNeverCutOff() {
        let wort = Typo.width("Ausführung?", 38, .semibold), knopf: CGFloat = 170
        XCTAssertFalse(BlattKopf.passt("Welche Ausführung?", platz: wort + knopf, size: 38, abbrechen: knopf))
        XCTAssertTrue(BlattKopf.passt("Welche Ausführung?", platz: wort + knopf + 7, size: 38, abbrechen: knopf))
        XCTAssertTrue(BlattKopf.passt("Kauf eintragen", platz: 337, size: 28, abbrechen: 90))
    }

    /// Beim Treffer steht, was seit der ersten Messung gespart ist, beide Preise mit Versand.
    func testHitNamesTheSaving() {
        let start = Date().addingTimeInterval(-36 * 86_400)
        let w = Watch(title: "Leuchte", shop: "", price: 89, source: .manual, targetPrice: 75, shipping: 4.9, now: start)
        XCTAssertNil(w.wenigerAlsAmAnfang)
        w.add(price: 70.1, source: .web)
        XCTAssertEqual(w.wenigerAlsAmAnfang, T("hit.less", 18.9.money("EUR"), start.tag))
        w.add(price: 95, source: .web, at: Date().addingTimeInterval(1))
        XCTAssertNil(w.wenigerAlsAmAnfang)
    }

    // MARK: Runde 12

    /// Die Schreibmarke ist so hoch wie die Ziffern, steht 4 pt hinter der letzten und hält Abstand zur Beschriftung und zur Währung.
    @MainActor func testCaretMatchesTheDigits() {
        for (size, zeile) in [(CGFloat(64), CGFloat(72)), (88, 96)] {
            let null = Typo.uiFont(size, .light).capHeight
            XCTAssertEqual(Ziffern.hoch * size, null, accuracy: 0.03 * size, "Ziffernhöhe der Schrift")
            for text in ["", "7", "72", "1", "284,00", "12.499"] {
                let feld = ZiffernEingabe.Feld(frame: CGRect(x: 0, y: 0, width: 353, height: Ziffern.zeile(size)))
                feld.text = text
                feld.setze(size)
                let marke = feld.caretRect(for: feld.endOfDocument), was = "\(text) \(size)"
                XCTAssertEqual(marke.height, Ziffern.hoch * size, accuracy: 0.01, was)
                // Die Zeile ist höher als ihr Platz und steht mittig darin: Von dessen Oberkante, wo die Beschriftung endet, bleiben 8 pt.
                let ueberstand = (Ziffern.zeile(size) - zeile) / 2
                XCTAssertGreaterThanOrEqual(marke.minY - ueberstand, 8, was)
                XCTAssertLessThanOrEqual(marke.maxY, Ziffern.zeile(size) - ueberstand, was)
                let links = marke.minX + (text.isEmpty ? 0 : Ziffern.anfang(text, size)), ende = Ziffern.ende(text, size)
                if text.isEmpty { XCTAssertEqual(links, 0) } else { XCTAssertEqual(links - ende, Ziffern.abstand, accuracy: 0.01, was) }
                XCTAssertGreaterThan(ende + Ziffern.zurWaehrung - links - marke.width, 8, was)
                XCTAssertFalse(text.isEmpty && marke.maxX > feld.placeholderRect(forBounds: feld.bounds).minX, was)
            }
        }
    }

    /// Kauf ohne Link: Der Link ist der nächste Schritt, bis er da ist, Geld zurückzuholen ist oder die Frist um ist. In der Kopfleiste
    /// steht neben einem Betrag zum Zurückholen immer, dass er zurückkommt.
    func testPurchaseWithoutLinkAsksForIt() async {
        let now = Date()
        func kauf() -> Watch { Watch.purchase(title: "Schuhe", shop: "Laden", link: "", paid: 100, currency: "EUR", date: now.addingTimeInterval(-86_400), days: 14) }
        let w = kauf()
        XCTAssertTrue(Claim.brauchtLink(w, now: now))
        XCTAssertFalse(Claim.zeigtVerlauf(w, now: now), "der bezahlte Preis steht schon groß da")
        XCTAssertNil(Claim.kopfWert(w, now: now))
        XCTAssertTrue(w.addLink("a.example/p"))
        XCTAssertFalse(Claim.brauchtLink(w, now: now))
        await WatchService.check(w, fetcher: fetcher(["https://a.example/p": page("70.00")]), center: FakeCenter())
        XCTAssertEqual(Claim.kopfWert(w, now: now), T("bought.headerBack", 30.0.money("EUR")))
        let hand = kauf()
        hand.add(price: 90, source: .manual)
        XCTAssertFalse(Claim.brauchtLink(hand, now: now), "erst das Geld")
        XCTAssertFalse(Claim.brauchtLink(kauf(), now: now.addingTimeInterval(20 * 86_400)))
        XCTAssertNil(Claim.kopfWert(hand, now: now.addingTimeInterval(20 * 86_400)))
    }

    /// Gelöscht, während die App noch auf geteilte Links wartete: Die Wache wird nicht mehr geladen und nicht beschrieben.
    func testDeletedWatchIsNotChecked() async throws {
        let c = try container(), context = c.mainContext, traffic = Traffic()
        let w = Watch(title: "Ware", shop: "a.example", urlString: "https://a.example/p", price: 200, source: .web)
        context.insert(w)
        try context.save()
        context.delete(w)
        try context.save()
        let zaehlt = PriceFetcher { request in
            await traffic.start(request.url!.absoluteString)
            throw URLError(.notConnectedToInternet)
        }
        let found = await WatchService.checkAll([w], force: true, fetcher: zaehlt, center: FakeCenter())
        await WatchService.planDeadlines([w], center: FakeCenter())
        let geladen = await traffic.order
        XCTAssertEqual(found, 0)
        XCTAssertEqual(geladen, [])
    }

    /// Ein abgelegter Kauf ist unsichtbar: Derselbe Link, noch einmal geteilt, wird eine neue Wache, statt spurlos zu verschwinden.
    func testSharedLinkOfAFiledPurchaseBecomesAWatch() async throws {
        let c = try container(), context = c.mainContext
        let alt = Watch(title: "Ware", shop: "a.example", urlString: "https://a.example/p", price: 200, source: .web)
        alt.purchasedAt = Date()
        alt.archived = true
        context.insert(alt)
        try context.save()
        let f = fetcher(["https://a.example/p": page("150.00")])
        let left = await WatchService.adoptShared(["https://a.example/p"], context: context, hasAccess: false, fetcher: f, center: FakeCenter())
        XCTAssertEqual(left, [])
        let offen = try context.fetch(FetchDescriptor<Watch>()).filter { !$0.archived }
        XCTAssertEqual(offen.count, 1)
        XCTAssertEqual(offen.first?.current, 150)
    }

    /// Umlaute von Seiten in ISO-8859-1, ob der Shop die Kodierung im Kopf der Antwort oder in der Seite nennt.
    func testUmlautsFromOldEncodings() async throws {
        let html = page("200.00").replacingOccurrences(of: "Ware", with: "Kühlschrank")
        let url = URL(string: "https://a.example/p")!
        func laden(_ text: String, _ kopf: String) -> PriceFetcher {
            let data = text.data(using: .isoLatin1)!
            return PriceFetcher { _ in
                (data, HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: ["Content-Type": kopf])!)
            }
        }
        let kopf = try await laden(html, "text/html; charset=iso-8859-1").fetch(url)
        XCTAssertEqual(kopf.title, "Kühlschrank")
        let meta = try await laden("<meta charset=\"iso-8859-1\">" + html, "text/html").fetch(url)
        XCTAssertEqual(meta.title, "Kühlschrank")
    }
}

/// Der Speicher, wie ihn die Fassung vor Runde 7 angelegt hat: ohne die Zeitzone des Kaufs.
enum AlteFassung {
    @Model
    final class Watch {
        var uuid: UUID = UUID()
        var title: String = ""
        var shop: String = ""
        var urlString: String = ""
        var currency: String = "EUR"
        var targetPrice: Double?
        var shipping: Double?
        var shippingFromShop: Bool = false
        var links: [ShopLink] = []
        var createdAt: Date = Date()
        var marks: [PriceMark] = []
        var lastCheck: Date?
        var lastError: String = ""
        var notifiedPrice: Double?
        var purchasedAt: Date?
        var purchasePrice: Double?
        var deadline: Date?
        var archived: Bool = false

        init() {}
    }
}
