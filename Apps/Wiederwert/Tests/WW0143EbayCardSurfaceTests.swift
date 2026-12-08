import XCTest
@testable import Wiederwert

/// WW-0143: Die eBay-Karte nutzt in der neuen Oberfläche `surfaceCard()` wie die übrigen Karten der Börse.
final class WW0143EbayCardSurfaceTests: XCTestCase {
    func testKarteDerNeuenOberflaeche() throws {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/EbayConnectCard.swift")
        let source = try String(contentsOf: file, encoding: .utf8)
        XCTAssertTrue(source.contains("EbayBox {"))
        XCTAssertTrue(source.contains(".surfaceCard()"))
        XCTAssertTrue(source.contains("if NewSurface.isOn"))
        // Kern-`Card` nur noch als alte Fassung in `EbayBox`.
        XCTAssertEqual(source.components(separatedBy: "Card(padding:").count - 1, 1)
    }
}
