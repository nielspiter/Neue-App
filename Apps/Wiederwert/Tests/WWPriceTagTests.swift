import XCTest
import PhotoCore
@testable import Wiederwert

/// Design-Abstimmung 14.12.2026, Platz 1 „Inserat: Etikett oben, Felder als Zeilen“ – Preis-Etikett unter den Fotos.
final class WWPriceTagTests: XCTestCase {
    private let estimate = PriceEstimate(low: 45, typical: 60, high: 70, currency: "EUR")

    func testNurMitNeuerOberflaecheEigenenSchriftenUndPreis() {
        XCTAssertNil(ResultHead.priceTag(surfaceOn: false, ownFonts: true, showPrice: true, usable: true, listingPrice: 60, estimate: estimate))
        XCTAssertNil(ResultHead.priceTag(surfaceOn: true, ownFonts: false, showPrice: true, usable: true, listingPrice: 60, estimate: estimate))
        XCTAssertNil(ResultHead.priceTag(surfaceOn: true, ownFonts: true, showPrice: false, usable: true, listingPrice: 60, estimate: estimate))
        XCTAssertNil(ResultHead.priceTag(surfaceOn: true, ownFonts: true, showPrice: true, usable: false, listingPrice: 60, estimate: estimate))
    }

    func testGewaehlterPreisSonstVorschlag() throws {
        let chosen = try XCTUnwrap(ResultHead.priceTag(surfaceOn: true, ownFonts: true, showPrice: true, usable: true, listingPrice: 55, estimate: estimate))
        XCTAssertEqual(chosen.price, 55)
        XCTAssertTrue(chosen.chosen)
        XCTAssertEqual(chosen.low, 45)
        XCTAssertEqual(chosen.high, 70)
        let suggested = try XCTUnwrap(ResultHead.priceTag(surfaceOn: true, ownFonts: true, showPrice: true, usable: true, listingPrice: nil, estimate: estimate))
        XCTAssertEqual(suggested.price, 60)
        XCTAssertFalse(suggested.chosen)
    }

    func testOhneSchaetzungKeinEtikett() {
        let zero = PriceEstimate(low: 0, typical: 0, high: 0, currency: "EUR")
        XCTAssertNil(ResultHead.priceTag(surfaceOn: true, ownFonts: true, showPrice: true, usable: true, listingPrice: nil, estimate: zero))
    }

    func testStempelNurBeiEchterVerbindung() {
        XCTAssertNotNil(MarketStateRow(boerse: .ebay, name: "eBay", chosen: true, state: .connected).stamp)
        XCTAssertNil(MarketStateRow(boerse: .ebay, name: "eBay", chosen: true, state: .connectable).stamp)
        XCTAssertNil(MarketStateRow(boerse: .kleinanzeigen, name: "Kleinanzeigen", chosen: true, state: .handOver).stamp)
    }
}
