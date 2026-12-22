import XCTest
@testable import Wiederwert

/// Nachprüfung 22.12.2026 (N6): Beträge mit Tausenderpunkt und Verkäufe bei allen Börsen.
final class AmountAndSaleTests: XCTestCase {
    private let de = Locale(identifier: "de_DE"), en = Locale(identifier: "en_US"), pl = Locale(identifier: "pl_PL")

    private func item() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return ClosetItem(analysis: try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url)), photo: nil, strategy: .fair)
    }

    func testThousands() {
        for text in ["1.299", "1.299,00", "1299", "1 299", "1.299 €", "1'299", "1299,"] {
            XCTAssertEqual(Amount.parse(text, locale: de), 1299, text)
        }
        XCTAssertEqual(Amount.parse("1,299", locale: en), 1299)
        XCTAssertEqual(Amount.parse("1,299.50", locale: en), 1299.5)
        XCTAssertEqual(Amount.parse("1.299,50", locale: pl), 1299.5)
        XCTAssertEqual(Amount.parse("1.299.000", locale: de), 1_299_000)
        for text in ["12,50", "12.50"] { for locale in [de, en, pl] { XCTAssertEqual(Amount.parse(text, locale: locale), 12.5, text) } }
        XCTAssertEqual(Amount.parse("0", locale: de), 0)
    }

    func testAmbiguousIsRefused() {
        XCTAssertNil(Amount.parse("1.299", locale: en), "in Englisch trennt der Punkt die Cent")
        XCTAssertNil(Amount.parse("1,299", locale: de))
        for text in ["", "abc", "-3", "12.99.1", "0.299", "1.2999", "1,2,3", "12 a", ","] { XCTAssertNil(Amount.parse(text, locale: de), text) }
    }

    /// Dieselbe Zahl an allen Stellen: Preis, Einkaufspreis, Verkauf.
    func testSameReaderEverywhere() {
        XCTAssertEqual(Selling.parsePrice("1.299", locale: de), 1299)
        XCTAssertNil(SaleHonest.soldPriceProblem("1.299", locale: de))
        XCTAssertEqual(SaleHonest.soldPriceProblem("1.299", locale: en), .notNumber)
        XCTAssertEqual(SaleHonest.soldPriceProblem("100.000", locale: de), .tooLarge)
    }

    func testOnlyWillhabenOnlineCountsForWillhaben() throws {
        let item = try item()
        item.marketplace = "vinted"
        item.listedBoersen = [.willhaben]
        XCTAssertEqual(SoldElsewhere.suggested(for: item), .willhaben)
        item.soldPlatformRaw = SoldElsewhere.suggested(for: item).rawValue
        item.soldPrice = 1299
        item.stage = .sold
        let ledger = EarningsLedger.make([item])
        XCTAssertEqual(ledger.perBoerse.map(\.boerse), ["willhaben"])
        XCTAssertEqual(ledger.revenue, 1299)
        XCTAssertEqual(item.listing(on: .willhaben)?.status, .sold)
    }

    /// Doppelverkauf: Alle Börsen mit Anzeige stehen unter „Noch online auf“ und danach in der Löschbitte.
    func testStillOnlineKnowsEveryMarketplace() throws {
        let item = try item()
        item.listedBoersen = [.vinted, .willhaben, .ricardo, .tutti, .flinkanzeigen]
        XCTAssertEqual(Set(SoldElsewhere.prefill(of: item, soldOn: .vinted)), [.willhaben, .ricardo, .tutti, .flinkanzeigen])
        XCTAssertEqual(Set(SoldElsewhere.offered(for: item, chosen: [.ebay])), [.vinted, .willhaben, .ricardo, .tutti, .flinkanzeigen, .ebay])
        item.stage = .sold
        item.soldPlatformRaw = "vinted"
        item.onlinePlatformsRaw = SoldElsewhere.raw(SoldElsewhere.prefill(of: item, soldOn: .vinted))
        XCTAssertEqual(SoldElsewhere.openCount(of: item), 4)
        for id in SoldElsewhere.all { XCTAssertEqual(id.sellURL.scheme, "https"); XCTAssertNil(id.sellURL.query) }
        XCTAssertEqual(Set(SoldElsewhere.all), Set(Boerse.ID.allCases))
    }
}
