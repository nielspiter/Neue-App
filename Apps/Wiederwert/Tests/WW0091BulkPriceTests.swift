import XCTest
@testable import Wiederwert

/// WW-0091: Preise für mehrere Teile senken oder erhöhen; Ladenhüter mit Vorschlag. Fester Zeitpunkt, nie `Date()`;
/// Abstände in ganzen Tagen (20 Tage), damit die Zeitzone keine Rolle spielt.
final class WW0091BulkPriceTests: XCTestCase {
    /// 7.12.2026, 12:00 UTC.
    private let now = Date(timeIntervalSince1970: 1_796_644_800)

    private func item(price: Double, stage: SaleStage, listedDaysAgo: Int? = nil) throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        item.askingPrice = price
        item.stage = stage
        item.listedAt = listedDaysAgo.map { now.addingTimeInterval(-Double($0) * 86_400) }
        return item
    }

    func testNurUnverkaufteMitPreis() throws {
        let a = try item(price: 30, stage: .priced)
        let b = try item(price: 0, stage: .valued)
        let c = try item(price: 40, stage: .sold)
        let d = try item(price: 25, stage: .listed, listedDaysAgo: 2)
        XCTAssertEqual(BulkPrice.candidates([a, b, c, d]).map(\.id), [a.id, d.id])
    }

    func testProzentFreundlichGerundet() {
        XCTAssertEqual(BulkPrice.changed(30, percent: -10), 25, "27 → 25 (5er-Schritte ab 20)")
        XCTAssertEqual(BulkPrice.changed(15, percent: -10), 14, "unter 20 in 1er-Schritten")
        XCTAssertEqual(BulkPrice.changed(30, percent: 10), 35, "ab 20 in 5er-Schritten")
        XCTAssertEqual(BulkPrice.changed(1, percent: -15), 1, "nie unter 1")
        XCTAssertEqual(BulkPrice.changed(0, percent: 10), 0)
    }

    func testLadenhueterBekommenVorschlag() throws {
        let stale = try item(price: 40, stage: .listed, listedDaysAgo: 20)
        let fresh = try item(price: 40, stage: .listed, listedDaysAgo: 3)
        let suggestions = BulkPrice.suggestions([stale, fresh], now: now)
        XCTAssertEqual(Set(suggestions.keys), [stale.id])
        XCTAssertLessThan(try XCTUnwrap(suggestions[stale.id]), 40)
    }

    func testUebernehmenSetztPreisUndZaehltOnline() throws {
        let listed = try item(price: 40, stage: .listed, listedDaysAgo: 20)
        let priced = try item(price: 30, stage: .priced)
        let other = try item(price: 50, stage: .priced)
        let suggestions = BulkPrice.suggestions([listed, priced, other], now: now)
        let online = BulkPrice.apply(to: [listed, priced, other], selected: [listed.id, priced.id], percent: -10,
                                     suggestions: suggestions, useSuggestions: true)
        XCTAssertEqual(online, 1, "ein Teil ist schon online")
        XCTAssertEqual(listed.askingPrice, suggestions[listed.id], "Ladenhüter: Vorschlag")
        XCTAssertEqual(priced.askingPrice, 25, "sonst die Prozent-Änderung")
        XCTAssertEqual(priced.origin, .own)
        XCTAssertEqual(other.askingPrice, 50, "nicht gewählt: unverändert")
    }

    func testOhneVorschlagNurProzent() throws {
        let listed = try item(price: 40, stage: .listed, listedDaysAgo: 20)
        BulkPrice.apply(to: [listed], selected: [listed.id], percent: 10, suggestions: BulkPrice.suggestions([listed], now: now),
                        useSuggestions: false)
        XCTAssertEqual(listed.askingPrice, 45)
    }

    func testTexteZweisprachig() throws {
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)
            let bundle = try XCTUnwrap(Bundle(path: path), lang)
            for key in ["bulkPrice.title", "bulkPrice.lead", "bulkPrice.apply", "bulkPrice.done.online", "bulkPrice.suggest.note"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}
