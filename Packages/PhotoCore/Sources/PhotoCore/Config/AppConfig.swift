import Foundation

/// Alles, was eine einzelne App vom Kern unterscheidet und nicht Ansicht ist.
/// Jede App erstellt genau eine `AppConfig` (ihr "Rezept") und reicht sie an `CoreRoot`.
public struct AppConfig: Sendable {
    /// Technische Kennung, muss zum Rezept im Proxy passen (z. B. "gainplate").
    public var id: String
    public var displayName: String
    public var theme: Theme
    /// So viele Analysen sind ohne Abo frei.
    public var freeScans: Int
    public var subscriptions: SubscriptionConfig
    public var legal: LegalLinks
    /// Mindestalter, über selbst angegebenes Geburtsjahr geprüft. `nil` = keine Altersgrenze.
    public var minimumAge: Int?
    /// Hinweise und Hilfe-Adressen zu Essstörungen anzeigen.
    public var showsEatingDisorderHelp: Bool
    /// Hinweis "Keine medizinische Beratung" anzeigen.
    public var showsMedicalDisclaimer: Bool
    public var proxy: ProxyConfig

    public init(
        id: String,
        displayName: String,
        theme: Theme,
        freeScans: Int = 3,
        subscriptions: SubscriptionConfig,
        legal: LegalLinks,
        minimumAge: Int? = nil,
        showsEatingDisorderHelp: Bool = false,
        showsMedicalDisclaimer: Bool = false,
        proxy: ProxyConfig = .fromInfoPlist()
    ) {
        self.id = id
        self.displayName = displayName
        self.theme = theme
        self.freeScans = freeScans
        self.subscriptions = subscriptions
        self.legal = legal
        self.minimumAge = minimumAge
        self.showsEatingDisorderHelp = showsEatingDisorderHelp
        self.showsMedicalDisclaimer = showsMedicalDisclaimer
        self.proxy = proxy
    }
}

public struct SubscriptionConfig: Sendable {
    public var yearlyID: String
    public var monthlyID: String?
    public var weeklyID: String?
    /// Geplante Länge des Gratis-Tests (nur zur Dokumentation). Angezeigt wird immer der echte
    /// Test, der in App Store Connect beim jeweiligen Abo eingestellt ist.
    public var trialDays: Int

    public init(yearlyID: String, monthlyID: String? = nil, weeklyID: String? = nil, trialDays: Int = 3) {
        self.yearlyID = yearlyID
        self.monthlyID = monthlyID
        self.weeklyID = weeklyID
        self.trialDays = trialDays
    }

    public var allIDs: [String] { [yearlyID, monthlyID, weeklyID].compactMap { $0 } }
}

public struct LegalLinks: Sendable {
    public var privacy: URL
    public var terms: URL
    public var support: URL?

    public init(privacy: URL, terms: URL, support: URL? = nil) {
        self.privacy = privacy
        self.terms = terms
        self.support = support
    }

    /// Apples Standard-Nutzungsbedingungen für Abos.
    public static let appleStandardTerms = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
}

public struct ProxyConfig: Sendable {
    public var baseURL: URL?
    public var sharedSecret: String

    public init(baseURL: URL?, sharedSecret: String) {
        self.baseURL = baseURL
        self.sharedSecret = sharedSecret
    }

    public var isConfigured: Bool { baseURL != nil }

    /// Liest `ProxyBaseURL` und `AppSharedSecret` aus der Info.plist (beim Build aus GitHub-Geheimnissen gesetzt).
    public static func fromInfoPlist(_ bundle: Bundle = .main) -> ProxyConfig {
        let raw = (bundle.object(forInfoDictionaryKey: "ProxyBaseURL") as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let url = raw.hasPrefix("https://") ? URL(string: raw) : nil
        let secret = bundle.object(forInfoDictionaryKey: "AppSharedSecret") as? String ?? ""
        return ProxyConfig(baseURL: url, sharedSecret: secret)
    }
}
