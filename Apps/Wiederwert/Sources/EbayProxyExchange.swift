import Foundation
import PhotoCore

/// WW-0081: Tausch „Code gegen Zeichen“ und Erneuern über den eigenen Vermittler (`POST /v1/ebay/token`, PR 323).
/// Gesendet wird nur der einmalige Code bzw. das Erneuerungs-Zeichen, dazu der App-Schlüssel wie bei der Auswertung.
/// Der Vermittler speichert nichts. Einziger eigener Netzweg der App neben dem Kern; im Datenblatt (APP.md) genannt und
/// in `DataSheetTests.allowedNetwork` zugelassen.
struct EbayProxyExchange: EbayConnect.Exchange {
    var proxy = ProxyConfig.fromInfoPlist()
    var session: URLSession = .shared

    var isAvailable: Bool { proxy.baseURL != nil }

    func token(for code: String, now: Date) async throws -> EbayConnect.Token {
        try await send(EbayConnect.exchangeBody(code: code), now: now, previous: nil)
    }

    func refreshed(_ token: EbayConnect.Token, now: Date) async throws -> EbayConnect.Token {
        try await send(EbayConnect.refreshBody(token), now: now, previous: token)
    }

    /// Anfrage an `/v1/ebay/token` (testbar ohne Netz).
    static func request(base: URL, secret: String, body: [String: String]) -> URLRequest? {
        guard let data = try? JSONSerialization.data(withJSONObject: body) else { return nil }
        var request = URLRequest(url: base.appendingPathComponent("v1/ebay/token"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(secret, forHTTPHeaderField: "X-App-Secret")
        request.httpBody = data
        request.timeoutInterval = 20
        return request
    }

    private func send(_ body: [String: String], now: Date, previous: EbayConnect.Token?) async throws -> EbayConnect.Token {
        guard let base = proxy.baseURL,
              let request = Self.request(base: base, secret: proxy.sharedSecret, body: body) else {
            throw EbayConnect.ExchangeError.notConfigured
        }
        let (data, response) = try await session.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        return try EbayConnect.token(status: status, body: data, now: now, previous: previous).get()
    }
}
