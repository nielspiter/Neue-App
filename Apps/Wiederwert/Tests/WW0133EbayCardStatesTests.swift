import XCTest
@testable import Wiederwert

/// WW-0133: eBay-Karte – Lade-Zustand, Ansage, abgebrochene Anmeldung ist kein Fehler.
final class WW0133EbayCardStatesTests: XCTestCase {
    func testAbbruchIstKeinFehler() {
        let cancel = NSError(domain: "com.apple.AuthenticationServices.WebAuthenticationSession", code: 1)
        XCTAssertTrue(EbayConnect.isCancel(cancel))
        XCTAssertFalse(EbayConnect.isCancel(URLError(.notConnectedToInternet)))
        XCTAssertFalse(EbayConnect.isCancel(NSError(domain: "com.apple.AuthenticationServices.WebAuthenticationSession", code: 2)))
    }

    func testKarteZeigtLadenUndSagtAn() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/EbayConnectCard.swift")
        let text = try String(contentsOf: url, encoding: .utf8)
        XCTAssertTrue(text.contains("T(\"ebay.publish.running\")"))
        XCTAssertTrue(text.contains("Announce.say(Self.message(result) ?? T(\"ebay.publish.done\"))"))
        XCTAssertTrue(text.contains("failed = !EbayConnect.isCancel(error)"))
        for lang in ["de", "en"] {
            let bundle = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))))
            XCTAssertNotEqual(bundle.localizedString(forKey: "ebay.publish.running", value: "__fehlt__", table: nil), "__fehlt__")
        }
    }
}
