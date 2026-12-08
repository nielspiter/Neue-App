import Foundation
import Security

// Paket WW-0081, App-Teil (Weg 2: eBay über die offizielle Schnittstelle). Anmeldung des Nutzers bei eBay im
// Systemfenster (OAuth „Authorization Code“), Zeichen (Token) nur im Schlüsselbund dieses Geräts, nie auf einem Server
// von Wiederwert gespeichert. Der Tausch „Code gegen Zeichen“ braucht das Geheimnis der App und läuft deshalb über den
// Vermittler (`proxy/`); diese Route ist noch nicht gebaut (außerhalb des eigenen Rezepts, Vermittler-Teil von WW-0081).
// Bis dahin und solange keine eBay-Schlüssel hinterlegt sind (Niels, Fragebogen-Karte e-ebay), ist die Verbindung
// ehrlich „nicht verfügbar“ und die Oberfläche zeigt nichts davon. Anfragen baut `EbaySell` (WW-0093).

enum EbayConnect {
    /// Rechte: Angebote anlegen und Rahmenbedingungen lesen (Teil C.2 der Recherche).
    static let scopes = ["https://api.ebay.com/oauth/api_scope/sell.inventory",
                         "https://api.ebay.com/oauth/api_scope/sell.account"]
    static let authorizeBase = "https://auth.ebay.com/oauth2/authorize"
    /// Rücksprung in die App (die Annahme-Seite des eBay-RuName leitet hierher weiter; Teil des Vermittlers).
    static let callbackScheme = "wiederwert"

    // MARK: Einstellungen aus der App (leer = nicht eingerichtet)

    struct Config: Equatable {
        var clientID: String
        var ruName: String
        var isConfigured: Bool {
            !clientID.isEmpty && !ruName.isEmpty && !clientID.hasPrefix("$(") && !ruName.hasPrefix("$(")
        }

        static func fromBundle(_ bundle: Bundle = .main) -> Config {
            Config(clientID: (bundle.object(forInfoDictionaryKey: "EbayClientID") as? String) ?? "",
                   ruName: (bundle.object(forInfoDictionaryKey: "EbayRuName") as? String) ?? "")
        }
    }

    /// Adresse der eBay-Anmeldung. `state` schützt vor fremden Rücksprüngen (wird beim Rücksprung verglichen).
    static func authorizeURL(config: Config, state: String) -> URL? {
        guard config.isConfigured else { return nil }
        var parts = URLComponents(string: authorizeBase)
        parts?.queryItems = [
            URLQueryItem(name: "client_id", value: config.clientID),
            URLQueryItem(name: "redirect_uri", value: config.ruName),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: scopes.joined(separator: " ")),
            URLQueryItem(name: "state", value: state),
        ]
        return parts?.url
    }

    /// Code aus dem Rücksprung; nur bei passendem `state` und ohne Fehler.
    static func code(from callback: URL, expectedState: String) -> String? {
        guard callback.scheme == callbackScheme,
              let items = URLComponents(url: callback, resolvingAgainstBaseURL: false)?.queryItems else { return nil }
        func value(_ name: String) -> String? { items.first { $0.name == name }?.value }
        guard value("error") == nil, value("state") == expectedState, let code = value("code"), !code.isEmpty else { return nil }
        return code
    }

    // MARK: Zeichen

    struct Token: Codable, Equatable {
        var accessToken: String
        var accessExpires: Date
        var refreshToken: String
        var refreshExpires: Date

        /// Zugriff gültig (mit einer Minute Puffer).
        func accessValid(now: Date) -> Bool { now.addingTimeInterval(60) < accessExpires }
        /// Verbindung besteht, solange das Erneuerungs-Zeichen gilt.
        func connected(now: Date) -> Bool { now < refreshExpires }
    }

    enum State: Equatable {
        /// Keine Schlüssel hinterlegt oder Vermittler-Route fehlt: nichts anzeigen.
        case notAvailable
        case disconnected
        case connected(until: Date)
    }

    static func state(config: Config, token: Token?, exchangeAvailable: Bool, now: Date) -> State {
        guard config.isConfigured, exchangeAvailable else { return .notAvailable }
        guard let token, token.connected(now: now) else { return .disconnected }
        return .connected(until: token.refreshExpires)
    }

    /// Tausch „Code gegen Zeichen“ (über den Vermittler). Austauschbar für Tests.
    protocol Exchange {
        var isAvailable: Bool { get }
        func token(for code: String, now: Date) async throws -> Token
        /// Zugriff erneuern; eBay gibt dabei kein neues Erneuerungs-Zeichen, das alte bleibt.
        func refreshed(_ token: Token, now: Date) async throws -> Token
    }

    /// Ohne Vermittler-Adresse: nicht verfügbar, nichts wird gesendet.
    struct NoExchange: Exchange {
        struct Unavailable: Error {}
        var isAvailable: Bool { false }
        func token(for code: String, now: Date) async throws -> Token { throw Unavailable() }
        func refreshed(_ token: Token, now: Date) async throws -> Token { throw Unavailable() }
    }

    /// Antworten des Vermittlers (Vertrag PR 323, `/v1/ebay/token`).
    enum ExchangeError: Error, Equatable {
        /// 503 `ebay_not_configured`: Route ohne eBay-Schlüssel, Karte bleibt unsichtbar.
        case notConfigured
        /// 400 `ebay_rejected`: neu anmelden.
        case rejected
        /// 503 sonst oder keine Antwort: später erneut.
        case retry
    }

    /// Inhalt der Anfrage an den Vermittler: nur der einmalige Code oder das Erneuerungs-Zeichen, sonst nichts.
    static func exchangeBody(code: String) -> [String: String] { ["grant": "code", "code": code] }
    static func refreshBody(_ token: Token) -> [String: String] { ["grant": "refresh", "refresh_token": token.refreshToken] }

    /// Antwort des Vermittlers lesen. Fehlt beim Erneuern das Erneuerungs-Zeichen, gilt das bisherige weiter.
    /// Ohne Angabe zur Gültigkeit des Erneuerungs-Zeichens: 18 Monate (eBay-Standard, Annahme bis zur Sandbox-Prüfung).
    static func token(status: Int, body: Data, now: Date, previous: Token?) -> Result<Token, ExchangeError> {
        let json = (try? JSONSerialization.jsonObject(with: body)) as? [String: Any] ?? [:]
        switch status {
        case 200..<300:
            guard let access = json["access_token"] as? String, !access.isEmpty,
                  let expiresIn = (json["expires_in"] as? NSNumber)?.doubleValue else { return .failure(.retry) }
            let refresh = (json["refresh_token"] as? String) ?? previous?.refreshToken ?? ""
            guard !refresh.isEmpty else { return .failure(.rejected) }
            let refreshExpires = (json["refresh_token_expires_in"] as? NSNumber).map { now.addingTimeInterval($0.doubleValue) }
                ?? previous?.refreshExpires ?? now.addingTimeInterval(18 * 30 * 86_400)
            return .success(Token(accessToken: access, accessExpires: now.addingTimeInterval(expiresIn),
                                  refreshToken: refresh, refreshExpires: refreshExpires))
        case 400: return .failure(.rejected)
        case 503 where (json["error"] as? String) == "ebay_not_configured": return .failure(.notConfigured)
        default: return .failure(.retry)
        }
    }
}

/// Zeichen nur im Schlüsselbund dieses Geräts („nur dieses Gerät“, kein Abgleich über iCloud), nie in UserDefaults.
struct EbayTokenStore {
    var service = "com.nielspiter.wiederwert.ebay"
    var account = "token"

    private var query: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: account]
    }

    func load() -> EbayConnect.Token? {
        var q = query
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: AnyObject?
        guard SecItemCopyMatching(q as CFDictionary, &result) == errSecSuccess, let data = result as? Data else { return nil }
        return try? JSONDecoder().decode(EbayConnect.Token.self, from: data)
    }

    @discardableResult
    func save(_ token: EbayConnect.Token) -> Bool {
        guard let data = try? JSONEncoder().encode(token) else { return false }
        SecItemDelete(query as CFDictionary)
        var q = query
        q[kSecValueData as String] = data
        q[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        return SecItemAdd(q as CFDictionary, nil) == errSecSuccess
    }

    /// „Trennen“ und „Alle Daten löschen“.
    func delete() { SecItemDelete(query as CFDictionary) }
}

extension EbayConnect {
    /// WW-0133: Der Nutzer hat das Anmeldefenster geschlossen (kein Fehler, kein roter Hinweis).
    /// `ASWebAuthenticationSessionError.canceledLogin` hat Code 1 in dieser Fehler-Domäne.
    static func isCancel(_ error: Error) -> Bool {
        let ns = error as NSError
        return ns.domain == "com.apple.AuthenticationServices.WebAuthenticationSession" && ns.code == 1
    }
}
