import XCTest
@testable import Wiederwert

/// WW-0130: Der feste Satz lässt sich Wort für Wort tippen; bereinigt wird erst beim Verlassen.
final class WW0130SignatureTypingTests: XCTestCase {
    func testLeerzeichenBleibenBeimTippen() {
        XCTAssertEqual(ListingSignature.typing("Versand "), "Versand ", "das Leerzeichen für das nächste Wort bleibt")
        XCTAssertEqual(ListingSignature.typing("Versand\nmöglich"), "Versand möglich")
        XCTAssertEqual(ListingSignature.typing(String(repeating: "a", count: 500)).count, ListingSignature.maxLength)
    }

    func testBeimVerlassenBereinigt() {
        XCTAssertEqual(ListingSignature.clean("  Versand   möglich  "), "Versand möglich")
    }

    func testFeldNutztTypingStattClean() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/SignatureCard.swift")
        let text = try String(contentsOf: url, encoding: .utf8)
        XCTAssertTrue(text.contains("set: { draft = ListingSignature.typing($0) }"))
        XCTAssertFalse(text.contains("set: { stored = ListingSignature.clean($0) }"), "nicht bei jedem Tastendruck bereinigen")
    }
}
