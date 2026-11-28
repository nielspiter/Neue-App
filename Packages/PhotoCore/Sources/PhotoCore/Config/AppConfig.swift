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
    /// KI-Dienst, an den Fotos zur Auswertung gehen. Er wird im Zustimmungs-Bildschirm mit Namen genannt
    /// und muss zur Einstellung `PROVIDER` im Proxy passen.
    public var aiService: AIService
    /// Eigene Wortlaute der App für Texte des Kerns (Zustimmung, Datenschutz-Satz, Preis-Hinweis, Kündigen ...),
    /// bereits übersetzt, z. B. `["consent.title": T("consent.title")]`. Siehe `CoreText`.
    public var texts: [String: String]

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
        proxy: ProxyConfig = .fromInfoPlist(),
        aiService: AIService = .fromInfoPlist(),
        texts: [String: String] = [:]
    ) {
        self.id = id
        self.displayName = displayName
        self.theme = theme
        // Mindestens eine Gratis-Auswertung: Das erste echte Ergebnis kommt immer vor der Bezahlseite.
        self.freeScans = max(1, freeScans)
        self.subscriptions = subscriptions
        self.legal = legal
        self.minimumAge = minimumAge
        self.showsEatingDisorderHelp = showsEatingDisorderHelp
        self.showsMedicalDisclaimer = showsMedicalDisclaimer
        self.proxy = proxy
        self.aiService = aiService
        self.texts = texts
    }
}

/// Der KI-Dienst hinter der Auswertung. Apple verlangt, dass er vor dem ersten Foto genannt wird.
public struct AIService: Sendable, Equatable {
    public var name: String
    /// Datenschutzhinweise des Dienstes.
    public var privacy: URL

    public init(name: String, privacy: URL) {
        self.name = name
        self.privacy = privacy
    }

    public static let openAI = AIService(name: "OpenAI", privacy: URL(string: "https://openai.com/policies/privacy-policy/")!)
    public static let anthropic = AIService(name: "Anthropic", privacy: URL(string: "https://www.anthropic.com/legal/privacy")!)

    /// Liest `AIProvider` aus der Info.plist ("openai" oder "anthropic"). Ohne Angabe: OpenAI, wie im Proxy eingestellt.
    public static func fromInfoPlist(_ bundle: Bundle = .main) -> AIService {
        let raw = (bundle.object(forInfoDictionaryKey: "AIProvider") as? String)?.lowercased() ?? ""
        return raw == "anthropic" ? .anthropic : .openAI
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
