import XCTest
@testable import Wiederwert

/// WW-0096: Start mit einer großen Zahl (nur bestätigte Preise unverkaufter Teile). Fester Zeitpunkt, keine Uhr nötig.
final class WW0096BigNumberTests: XCTestCase {
    func testSummeNurBestaetigteUnverkaufte() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let open = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        open.askingPrice = 30
        open.priceOrigin = PriceOrigin.own.rawValue
        open.stage = .priced
        let sold = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        sold.askingPrice = 50
        sold.priceOrigin = PriceOrigin.own.rawValue
        sold.stage = .sold
        XCTAssertEqual(Selling.confirmedListingSum([open, sold]), 30, "Verkauftes zählt nicht mit")
    }

    func testTextZweisprachig() throws {
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)
            let bundle = try XCTUnwrap(Bundle(path: path), lang)
            XCTAssertNotEqual(bundle.localizedString(forKey: "stack.ready.money", value: "__fehlt__", table: nil), "__fehlt__", lang)
        }
    }
}
