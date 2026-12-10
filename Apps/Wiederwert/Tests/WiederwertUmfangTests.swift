import XCTest
import PhotoCore
@testable import Wiederwert

/// Paket WW-0032: Stapel, Suche und Einnahmen mit 500 erzeugten Teilen, ohne Oberfläche (reine Rechnung).
/// Geprüft wird zweierlei: Das Gemerkte liefert genau dasselbe wie die alten Regeln aus `Selling`, und wiederholter Zugriff
/// rechnet nichts neu (Zählung der Arbeitsschritte, unabhängig von der Uhr). Die Zeitgrenzen sind bewusst weit gesetzt
/// (Lehre vom 6.12.: der CI-Rechner schwankt); sie fangen nur grobe Rückfälle, die Zählung ist der eigentliche Beleg.
final class WiederwertUmfangTests: XCTestCase {
    private let count = 500
    /// Fester „Jetzt“-Zeitpunkt (Oktober: Herbst-Saison), damit nichts vom Tag des Laufs abhängt.
    private var now: Date { Calendar.current.date(from: DateComponents(year: 2026, month: 10, day: 15, hour: 12))! }

    // Zeitgrenzen in Sekunden, mit großem Abstand (mind. Faktor 5) zu den auf dem CI-Rechner gemessenen Werten (Lauf 6.12.):
    // 500 Teile erstmals ca. 0,4 s; ein Neuzeichnen ca. 0,008 s; eine Sucheingabe ca. 0,004 s; 500 Zeilen ca. 0,05 s;
    // Einnahmen erstmals unter 0,2 s; alles zusammen ca. 0,9 s. Die Zählung der Arbeitsschritte ist der eigentliche Beleg.
    private let limitCold = 3.0
    private let limitWarmEach = 0.1
    private let limitRows = 0.5
    private let limitTotal = 8.0

    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    /// 500 verschiedene Teile über alle Stände, Preisherkünfte, Plattformen und Arten. Neueste zuerst wie `@Query`.
    private func makeItems(_ n: Int? = nil) throws -> [ClosetItem] {
        let base = try demo()
        let kinds = ["Jacke", "Kleid", "Sneaker", "Tasche", "Pullover", "Mantel", "Shorts"]
        let origins: [PriceOrigin] = [.own, .orientation, .chosen, .none, .lastSale]
        let markets = ["vinted", "ebay", "kleinanzeigen", ""]
        let facts = ["", "kind,brand,size,material,condition", "kind,brand", "kind,size,material"]
        return (0..<(n ?? count)).map { i -> ClosetItem in
            var analysis = base
            analysis.item.title = "\(kinds[i % kinds.count]) Modell \(i)"
            analysis.item.category = kinds[i % kinds.count]
            analysis.item.brand = i % 3 == 0 ? "Marke\(i % 11)" : ""
            analysis.tagsAttached = i % 13 == 0
            let item = ClosetItem(analysis: analysis, photo: i % 5 == 0 ? Data([UInt8(i % 250)]) : nil, strategy: .fair)
            item.createdAt = now.addingTimeInterval(-Double(i) * 3600)
            item.stage = SaleStage.allCases[i % SaleStage.allCases.count]
            item.priceOrigin = origins[i % origins.count].rawValue
            item.askingPrice = i % 6 == 5 ? 0 : Double(10 + i % 40)
            item.marketplace = markets[i % markets.count]
            item.confirmedFactsRaw = facts[i % facts.count]
            if i % 2 == 0 { item.listingReadyAt = now.addingTimeInterval(-Double(i) * 1800) }
            if item.stage == .listed { item.listedAt = now.addingTimeInterval(-Double(15 + i % 20) * 86_400) }
            if item.stage.isSold {
                item.soldAt = now.addingTimeInterval(-Double(i % 400) * 86_400 / 4)
                item.soldPrice = Double(5 + i % 50)
            }
            return item
        }
    }

    private func ids(_ items: [ClosetItem]) -> [UUID] { items.map(\.id) }
    private func ids(_ sections: [StackSection]) -> [[UUID]] { sections.map { ids($0.items) } }

    private func measure(_ label: String, _ work: () -> Void) -> Double {
        let start = ContinuousClock.now
        work()
        let seconds = Double((ContinuousClock.now - start).components.seconds)
            + Double((ContinuousClock.now - start).components.attoseconds) / 1e18
        print("WW0032 Zeit \(label): \(String(format: "%.4f", seconds)) s")
        return seconds
    }

    // MARK: Gleiches Ergebnis wie die alten Regeln

    func testDigestMatchesOldRulesWith500Items() throws {
        let items = try makeItems()
        XCTAssertEqual(items.count, 500)
        for showPrice in [true, false] {
            let cache = StackDerivedCache()
            let digest = cache.refresh(items, showPrice: showPrice)
            XCTAssertEqual(ids(digest.sections()), ids(Selling.stackSections(items, showPrice: showPrice)), "Abschnitte, showPrice \(showPrice)")
            XCTAssertEqual(digest.sections().map(\.atPlatform), Selling.stackSections(items, showPrice: showPrice).map(\.atPlatform))
            XCTAssertEqual(digest.sections().map(\.status), Selling.stackSections(items, showPrice: showPrice).map(\.status))
            XCTAssertEqual(ids(digest.needing), ids(Selling.needingYou(items, showPrice: showPrice)), "brauchen dich")
            XCTAssertEqual(digest.atPlatform, items.filter { Selling.awaitsPlatform($0, showPrice: showPrice) }.count)
            for status in StackStatus.allCases {
                let all = items.filter { Selling.stackStatus(of: $0, showPrice: showPrice) == status }.count
                let expected = status == .ready ? all - digest.atPlatform : all
                XCTAssertEqual(digest.count(status), expected, "Zähler \(status)")
            }
            XCTAssertEqual(digest.confirmedSum, Selling.confirmedListingSum(items), accuracy: 0.0001)
            XCTAssertEqual(digest.openPriceCount, items.filter { !$0.stage.isSold && Selling.priceUnconfirmed($0) }.count)
            XCTAssertEqual(ids(digest.stale(now: now)), ids(items.filter { Selling.staleSuggestion(of: $0, now: now) != nil }))
            XCTAssertFalse(digest.needing.isEmpty)
        }
    }

    func testSeasonAndSearchMatchOldRules() throws {
        let items = try makeItems()
        let cache = StackDerivedCache()
        let digest = cache.refresh(items, showPrice: true)
        let old = try XCTUnwrap(Selling.seasonHint(items, on: now))
        let new = try XCTUnwrap(digest.season(on: now))
        XCTAssertEqual(new.season, old.season)
        XCTAssertEqual(ids(new.items), ids(old.items))

        for query in ["jacke", "KLEID", "marke3", "Modell 49", "  sneaker ", "zzz", "", "   "] {
            let trimmed = query.trimmingCharacters(in: .whitespaces)
            let expected = trimmed.isEmpty ? items : items.filter {
                Selling.safeTitle(of: $0).localizedCaseInsensitiveContains(trimmed) || Selling.safeBrand(of: $0).localizedCaseInsensitiveContains(trimmed)
            }
            XCTAssertEqual(ids(digest.filtered(query: query).map(\.item)), ids(expected), "Suche „\(query)“")
            XCTAssertEqual(ids(digest.sections(query: query)), ids(Selling.stackSections(expected)), "Abschnitte bei „\(query)“")
        }
        // Nur Saison-Teile (Antippen des Hinweises).
        let onlyIDs = Set(old.items.map(\.id))
        let expected = items.filter { onlyIDs.contains($0.id) }
        XCTAssertEqual(ids(digest.sections(onlyIDs: onlyIDs)), ids(Selling.stackSections(expected)))
    }

    /// WW-0036: Filter nach Stand. Jede Zahl stimmt mit den Teilen überein, die nach dem Antippen in der Liste stehen,
    /// und mit der alten Regel (`Selling.stackStatus`, `Selling.stackSections`). Die Zahlen kommen aus `StackDigest`.
    func testStageFilterMatchesDigestWith500Items() throws {
        let items = try makeItems()
        for showPrice in [true, false] {
            let cache = StackDerivedCache()
            let digest = cache.refresh(items, showPrice: showPrice)
            let counts = StackFilter.counts(in: digest)
            XCTAssertEqual(counts[.all], 500)
            XCTAssertEqual(StackFilter.allCases.filter { $0 != .all }.compactMap { counts[$0] }.reduce(0, +), 500, "jedes Teil in genau einem Stand")
            for filter in StackFilter.allCases {
                let shown = filter.apply(digest.sections()).flatMap(\.items)
                XCTAssertEqual(counts[filter], shown.count, "Zahl = gezeigte Teile, \(filter), showPrice \(showPrice)")
                let old = Selling.stackSections(items, showPrice: showPrice).filter { filter.status == nil || $0.status == filter.status }
                XCTAssertEqual(ids(filter.apply(digest.sections())), ids(old), "Reihenfolge wie die alte Regel, \(filter)")
                if let status = filter.status {
                    XCTAssertEqual(Set(ids(shown)), Set(ids(items.filter { Selling.stackStatus(of: $0, showPrice: showPrice) == status })))
                    XCTAssertGreaterThan(shown.count, 0, "Testdaten decken \(filter) ab")
                }
            }
            // „Übergeben“ umfasst beide Abschnitte (fertig und „bei der Plattform ergänzen“).
            XCTAssertEqual(counts[.ready], digest.count(.ready) + digest.atPlatform)
            // Mit Suche: Filter und Suche zusammen, nie mehr als ohne Suche.
            for filter in StackFilter.allCases {
                let searched = filter.apply(digest.sections(query: "jacke")).flatMap(\.items)
                XCTAssertLessThanOrEqual(searched.count, counts[filter] ?? 0)
                XCTAssertTrue(searched.allSatisfy { Selling.safeTitle(of: $0).localizedCaseInsensitiveContains("jacke") || Selling.safeBrand(of: $0).localizedCaseInsensitiveContains("jacke") })
            }
        }
    }

    /// WW-0036: Filter wechseln und Zahlen lesen bei jedem Neuzeichnen bleibt flott und rechnet kein Teil neu.
    func testStageFilterTime() throws {
        let items = try makeItems()
        let cache = StackDerivedCache()
        cache.refresh(items, showPrice: true)
        let filters = StackFilter.allCases
        let warm = measure("Filter nach Stand, 20 Neuzeichnen") {
            for round in 0..<20 {
                cache.refresh(items, showPrice: true)
                _ = StackFilter.counts(in: cache.current)
                _ = filters[round % filters.count].apply(cache.current.sections(query: round % 2 == 0 ? "" : "jacke"))
            }
        }
        XCTAssertLessThan(warm / 20, limitWarmEach)
        XCTAssertEqual(cache.derivations, 500, "Filtern rechnet kein Teil neu")
        XCTAssertEqual(cache.digestBuilds, 1)
    }

    func testRowContentMatchesOldRule() throws {
        let items = try makeItems()
        for showPrice in [true, false] {
            let cache = StackDerivedCache()
            cache.refresh(items, showPrice: showPrice)
            for item in items {
                XCTAssertEqual(cache.content(for: item, showPrice: showPrice), StackRowContent(item: item, showPrice: showPrice))
            }
        }
    }

    // MARK: Nichts doppelt gerechnet (Zählung statt Uhr)

    func testRepeatedAccessDoesNotRecompute() throws {
        let items = try makeItems()
        let cache = StackDerivedCache()
        cache.refresh(items, showPrice: true)
        XCTAssertEqual(cache.derivations, 500, "beim ersten Mal wird jedes Teil genau einmal gerechnet")
        XCTAssertEqual(cache.digestBuilds, 1)

        // Neuzeichnen ohne Änderung (z. B. jeder Buchstabe in der Suche): nichts wird neu gerechnet.
        for _ in 0..<10 { cache.refresh(items, showPrice: true) }
        XCTAssertEqual(cache.derivations, 500)
        XCTAssertEqual(cache.digestBuilds, 1, "auch der Überblick wird nicht neu gebaut")

        // Suche, Abschnitte, Zeilen: nur Lesen.
        for query in ["j", "ja", "jac", "jack", "jacke"] { _ = cache.current.sections(query: query) }
        for item in items { _ = cache.content(for: item, showPrice: true) }
        XCTAssertEqual(cache.derivations, 500)

        // Saison und Tabelle werden je Stand einmal gebaut.
        for _ in 0..<5 { _ = cache.season(on: now) }
        XCTAssertEqual(cache.seasonBuilds, 1)
        for _ in 0..<5 { _ = cache.csv() }
        XCTAssertEqual(cache.csvBuilds, 1)
        XCTAssertEqual(cache.csv(), Selling.csv(items))

        // Ein einziges Teil ändert sich: nur dieses wird neu gerechnet.
        items[3].stage = .done
        items[3].soldPrice = 12
        cache.refresh(items, showPrice: true)
        XCTAssertEqual(cache.derivations, 501)
        XCTAssertEqual(cache.digestBuilds, 2)
        _ = cache.season(on: now)
        _ = cache.csv()
        XCTAssertEqual(cache.seasonBuilds, 2)
        XCTAssertEqual(cache.csvBuilds, 2)
        XCTAssertEqual(ids(cache.current.sections()), ids(Selling.stackSections(items)), "nach der Änderung weiter gleich wie die alte Regel")

        // Ein Teil entfällt: nichts wird neu gerechnet, der Rest bleibt gemerkt.
        let fewer = Array(items.dropFirst(10))
        cache.refresh(fewer, showPrice: true)
        XCTAssertEqual(cache.derivations, 501)
        XCTAssertEqual(cache.current.rows.count, 490)

        // Preisanzeige umgeschaltet: alles ändert sich, also wird neu gerechnet (und stimmt).
        cache.refresh(fewer, showPrice: false)
        XCTAssertEqual(cache.derivations, 501 + 490)
        XCTAssertEqual(ids(cache.current.sections()), ids(Selling.stackSections(fewer, showPrice: false)))
    }

    // MARK: Einnahmen

    func testEarningsDigestMatchesOldRulesAndIsCached() throws {
        let items = try makeItems()
        let cache = EarningsDigestCache()
        let digest = cache.refresh(items, now: now)
        XCTAssertEqual(digest.summary, Selling.summary(of: items))
        XCTAssertEqual(digest.week, Selling.week(items, now: now))
        XCTAssertEqual(ids(digest.recent), ids(Array(items.filter { $0.soldPrice > 0 }
            .sorted { ($0.soldAt ?? .distantPast) > ($1.soldAt ?? .distantPast) }.prefix(5))))
        XCTAssertEqual(digest.recent.count, 5)
        XCTAssertEqual(digest.accuracy, Selling.orientationAccuracy(items))
        XCTAssertNotNil(digest.accuracy)
        XCTAssertEqual(digest.curve, Selling.cumulativeEarnings(items))
        XCTAssertGreaterThanOrEqual(digest.curve.count, 2)
        XCTAssertEqual(digest.months, Selling.monthly(items, now: now))
        XCTAssertEqual(digest.openSumText, Selling.sumText(items.filter { !$0.stage.isSold }.compactMap { Selling.stackPrice(of: $0) }))
        XCTAssertEqual(cache.builds, 1)

        for _ in 0..<10 { cache.refresh(items, now: now.addingTimeInterval(60)) }
        XCTAssertEqual(cache.builds, 1, "ohne Änderung wird nichts neu gerechnet")

        items[1].soldPrice = 99
        items[1].soldAt = now
        items[1].stage = .sold
        let changed = cache.refresh(items, now: now)
        XCTAssertEqual(cache.builds, 2)
        XCTAssertEqual(changed.summary, Selling.summary(of: items))

        cache.refresh(items, now: now.addingTimeInterval(2 * 3600))
        XCTAssertEqual(cache.builds, 3, "nach einer Stunde neu, wegen „diese Woche“")
    }

    // MARK: Zeit (weite Grenzen, je Schritt eigener Test, Gesamtgrenze getrennt)

    private let searchWords = ["j", "ja", "jac", "jack", "jacke", "k", "kl", "kle", "klei", "kleid", "m", "ma", "mar", "mark", "marke", "a", "b", "c", "d", "e"]

    func testTimeColdStart() throws {
        let items = try makeItems()
        let cache = StackDerivedCache()
        let cold = measure("Stapel kalt (500 Teile erstmals)") { cache.refresh(items, showPrice: true) }
        XCTAssertLessThan(cold, limitCold)
        XCTAssertEqual(cache.derivations, 500)
    }

    func testTimeRedrawWithoutChange() throws {
        let items = try makeItems()
        let cache = StackDerivedCache()
        cache.refresh(items, showPrice: true)
        let warm = measure("Stapel warm (20 Neuzeichnen)") { for _ in 0..<20 { cache.refresh(items, showPrice: true) } }
        XCTAssertLessThan(warm / 20, limitWarmEach)
        XCTAssertEqual(cache.derivations, 500)
    }

    func testTimeSearch() throws {
        let items = try makeItems()
        let cache = StackDerivedCache()
        cache.refresh(items, showPrice: true)
        let search = measure("Suche (20 Eingaben)") { for query in searchWords { _ = cache.current.sections(query: query) } }
        XCTAssertLessThan(search / 20, limitWarmEach)
        XCTAssertEqual(cache.derivations, 500)
    }

    func testTimeRows() throws {
        let items = try makeItems()
        let cache = StackDerivedCache()
        cache.refresh(items, showPrice: true)
        let rows = measure("Zeilen (500)") { for item in items { _ = cache.content(for: item, showPrice: true) } }
        XCTAssertLessThan(rows, limitRows)
        XCTAssertEqual(cache.derivations, 500)
    }

    func testTimeEarnings() throws {
        let items = try makeItems()
        let earnings = EarningsDigestCache()
        let cold = measure("Einnahmen kalt") { earnings.refresh(items, now: now) }
        XCTAssertLessThan(cold, limitCold)
        let warm = measure("Einnahmen warm (20)") { for _ in 0..<20 { earnings.refresh(items, now: now) } }
        XCTAssertLessThan(warm / 20, limitWarmEach)
        XCTAssertEqual(earnings.builds, 1)
    }

    /// Alles zusammen: eigene, getrennte Gesamtgrenze.
    func testTimeTotal() throws {
        let items = try makeItems()
        let cache = StackDerivedCache()
        let earnings = EarningsDigestCache()
        let total = measure("Gesamt") {
            cache.refresh(items, showPrice: true)
            for _ in 0..<20 { cache.refresh(items, showPrice: true) }
            for query in searchWords { _ = cache.current.sections(query: query) }
            for item in items { _ = cache.content(for: item, showPrice: true) }
            earnings.refresh(items, now: now)
            for _ in 0..<20 { earnings.refresh(items, now: now) }
        }
        XCTAssertLessThan(total, limitTotal, "Gesamtgrenze")
        XCTAssertEqual(cache.derivations, 500)
        XCTAssertEqual(earnings.builds, 1)
    }

    /// WW-0273 (Stufe A): Der Schalter ist freigegeben, die Ansicht nutzt ab Werk die Berechnungen der neuen Fassung.
    func testSwitchOnByDefaultAfterRelease() {
        XCTAssertTrue(NewSurface.released)
    }
}
