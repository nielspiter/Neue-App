import XCTest
@testable import Wiederwert

/// WW-0081 (App-Teil): eBay-Anmeldung vorbereitet. Fester Zeitpunkt (nie `Date()`); Schlüsselbund mit eigenem Dienstnamen.
final class WW0081EbayConnectTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)
    private let config = EbayConnect.Config(clientID: "App-123", ruName: "Wiederwert-RuName")

    private func token(accessIn: TimeInterval = 7200, refreshIn: TimeInterval = 86_400 * 540) -> EbayConnect.Token {
        EbayConnect.Token(accessToken: "a", accessExpires: now.addingTimeInterval(accessIn),
                          refreshToken: "r", refreshExpires: now.addingTimeInterval(refreshIn))
    }

    private struct ReadyExchange: EbayConnect.Exchange {
        var isAvailable: Bool { true }
        func token(for code: String, now: Date) async throws -> EbayConnect.Token { throw EbayConnect.NoExchange.Unavailable() }
    }

    func testOhneSchluesselNichtVerfuegbar() {
        XCTAssertFalse(EbayConnect.Config(clientID: "", ruName: "").isConfigured)
        XCTAssertFalse(EbayConnect.Config(clientID: "$(EBAY_CLIENT_ID)", ruName: "$(EBAY_RUNAME)").isConfigured,
                       "nicht ersetzte Platzhalter zählen nicht")
        XCTAssertEqual(EbayConnect.state(config: .init(clientID: "", ruName: ""), token: nil, exchangeAvailable: true, now: now),
                       .notAvailable)
        XCTAssertEqual(EbayConnect.state(config: config, token: nil, exchangeAvailable: false, now: now), .notAvailable,
                       "ohne Vermittler-Route nichts anzeigen")
        XCTAssertFalse(EbayConnect.NoExchange().isAvailable)
        XCTAssertNil(EbayConnect.authorizeURL(config: .init(clientID: "", ruName: ""), state: "s"))
    }

    func testVerbundenBisUndAbgelaufen() {
        XCTAssertEqual(EbayConnect.state(config: config, token: nil, exchangeAvailable: true, now: now), .disconnected)
        let valid = token()
        XCTAssertEqual(EbayConnect.state(config: config, token: valid, exchangeAvailable: true, now: now),
                       .connected(until: valid.refreshExpires))
        XCTAssertEqual(EbayConnect.state(config: config, token: token(refreshIn: -1), exchangeAvailable: true, now: now),
                       .disconnected)
        XCTAssertTrue(valid.accessValid(now: now))
        XCTAssertFalse(token(accessIn: 30).accessValid(now: now), "eine Minute Puffer")
        XCTAssertTrue(ReadyExchange().isAvailable)
    }

    func testAnmeldeAdresse() throws {
        let url = try XCTUnwrap(EbayConnect.authorizeURL(config: config, state: "abc"))
        let items = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
        XCTAssertEqual(url.host, "auth.ebay.com")
        XCTAssertEqual(items.first { $0.name == "client_id" }?.value, "App-123")
        XCTAssertEqual(items.first { $0.name == "redirect_uri" }?.value, "Wiederwert-RuName")
        XCTAssertEqual(items.first { $0.name == "response_type" }?.value, "code")
        XCTAssertEqual(items.first { $0.name == "state" }?.value, "abc")
        XCTAssertTrue(items.first { $0.name == "scope" }?.value?.contains("sell.inventory") == true)
    }

    func testRuecksprungNurMitPassendemState() throws {
        let good = try XCTUnwrap(URL(string: "wiederwert://ebay-auth?code=C-1&state=abc"))
        XCTAssertEqual(EbayConnect.code(from: good, expectedState: "abc"), "C-1")
        XCTAssertNil(EbayConnect.code(from: good, expectedState: "xyz"), "fremder Rücksprung")
        XCTAssertNil(EbayConnect.code(from: try XCTUnwrap(URL(string: "wiederwert://ebay-auth?error=access_denied&state=abc")),
                                      expectedState: "abc"))
        XCTAssertNil(EbayConnect.code(from: try XCTUnwrap(URL(string: "https://evil.example/?code=C&state=abc")),
                                      expectedState: "abc"), "nur unser Rücksprung")
    }

    func testZeichenNurImSchluesselbund() {
        let store = EbayTokenStore(service: "WW0081Tests-\(UUID().uuidString)")
        defer { store.delete() }
        XCTAssertNil(store.load())
        let saved = token()
        // Im Simulator ohne Schlüsselbund-Berechtigung kann Speichern scheitern; dann gibt es nichts zu prüfen.
        guard store.save(saved) else { return }
        XCTAssertEqual(store.load(), saved)
        store.delete()
        XCTAssertNil(store.load(), "Trennen entfernt das Zeichen")
    }
}
