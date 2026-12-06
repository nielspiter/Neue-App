import XCTest
@testable import Wiederwert

/// DA-Z2-0005: Preise mit Tausenderpunkt und Hashtags, die schon ein "#" tragen.
final class Z2PriceAndTagFixTests: XCTestCase {
    func testPriceWithThousandsSeparator() {
        XCTAssertEqual(Selling.parsePrice("1.250,00"), 1250)
        XCTAssertEqual(Selling.parsePrice("1.250"), 1250)
        XCTAssertEqual(Selling.parsePrice("1,250.00"), 1250)
        XCTAssertEqual(Selling.parsePrice("1 250 €"), 1250)
    }

    func testOrdinaryPricesUnchanged() {
        XCTAssertEqual(Selling.parsePrice("24,50"), 24.5)
        XCTAssertEqual(Selling.parsePrice("12.50"), 12.5)
        XCTAssertEqual(Selling.parsePrice("12,5"), 12.5)
        XCTAssertEqual(Selling.parsePrice("30 €"), 30)
        XCTAssertNil(Selling.parsePrice("0"))
        XCTAssertNil(Selling.parsePrice(""))
    }

    func testHashtagIsNotDoubled() {
        let text = ListingText(title: "T", description: "B", hashtags: ["#retro", "y2k", "##vintage jacke", "#"])
        XCTAssertEqual(text.fullText, "B\n\n#retro #y2k #vintagejacke")
    }
}
