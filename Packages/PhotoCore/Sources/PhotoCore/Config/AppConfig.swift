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
    /// `false` bei Apps, die keine Fotos an einen KI-Dienst schicken: Das Profil zeigt dann keine Zeilen zu Zustimmung
    /// und Datenschutz des KI-Dienstes.
    public var usesAI: Bool
    /// Dürfen gespeicherte Antworten (bis zu 14 Tage) wieder gezeigt werden? Bei Rat zu Gesundheit oder Sicherheit `false`
    /// (Medikamente, Allergien, Pilze, Tiere, Technik mit Gefahr): Dort darf nie ein überholter Rat stehen bleiben.
    public var reusesAnswers: Bool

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
        texts: [String: String] = [:],
        usesAI: Bool = true,
        reusesAnswers: Bool? = nil
    ) {
        self.id = id
        self.displayName = displayName
        // Sehr dunkle Akzentfarben werden in der dunklen Ansicht aufgehellt, damit Knöpfe und Verweise lesbar bleiben.
        self.theme = theme.readableInDarkMode()
        // Mindestens eine Gratis-Auswertung: Das erste echte Ergebnis kommt immer vor der Bezahlseite.
        // 0 ist erlaubt: Auswertungen gibt es dann nur im Gratis-Test oder mit Premium (Standard bleibt 3).
        self.freeScans = max(0, freeScans)
        self.subscriptions = subscriptions
        self.legal = legal
        self.minimumAge = minimumAge
        self.showsEatingDisorderHelp = showsEatingDisorderHelp
        self.showsMedicalDisclaimer = showsMedicalDisclaimer
        self.proxy = proxy
        self.aiService = aiService
        self.texts = texts
        self.usesAI = usesAI
        // Ohne Angabe: Apps mit Gesundheits-Hinweis fragen immer neu.
        self.reusesAnswers = reusesAnswers ?? !(showsMedicalDisclaimer || showsEatingDisorderHelp)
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
    public static let google = AIService(name: "Google", privacy: URL(string: "https://policies.google.com/privacy")!)

    /// Kennung für den Proxy ("openai", "anthropic", "google"). Der Proxy schickt Fotos nur an Dienste, die die App
    /// hier nennt, also nur an den Dienst aus Zustimmung und Datenblatt.
    public var id: String { name.lowercased() }

    /// Liest `AIProvider` aus der Info.plist ("openai", "anthropic" oder "google"). Ohne Angabe: OpenAI, wie im Proxy eingestellt.
    public static func fromInfoPlist(_ bundle: Bundle = .main) -> AIService {
        let raw = (bundle.object(forInfoDictionaryKey: "AIProvider") as? String)?.lowercased() ?? ""
        switch raw {
        case "anthropic": return .anthropic
        case "google": return .google
        default: return .openAI
        }
    }
}

/// Käufe ohne Verlängerung, für Apps mit seltenem Anlass (ein Fund, ein Brief, ein Umbau).
/// Jede Art ist freiwillig; angeboten wird nur, wofür eine Kennung eingetragen ist.
public struct OneTimeOffers: Sendable {
    /// Einmalkauf, schaltet für immer frei (Apple: „Nicht verbrauchbar").
    public var lifetimeID: String?
    /// Zugang für `passDays` Tage, endet von selbst (Apple: „Abo ohne automatische Verlängerung").
    public var passID: String?
    public var passDays: Int
    /// Paket mit `packScans` Auswertungen (Apple: „Verbrauchbar"). Gilt auf diesem iPhone.
    public var packID: String?
    public var packScans: Int
    /// Einmal-Käufe stehen auf der Bezahlseite vor den Abos und sind vorausgewählt.
    public var listedFirst: Bool

    public init(
        lifetimeID: String? = nil, passID: String? = nil, passDays: Int = 30,
        packID: String? = nil, packScans: Int = 20, listedFirst: Bool = true
    ) {
        self.lifetimeID = lifetimeID
        self.passID = passID
        self.passDays = max(1, passDays)
        self.packID = packID
        self.packScans = max(1, packScans)
        self.listedFirst = listedFirst
    }

    public var allIDs: [String] { [lifetimeID, passID, packID].compactMap { $0 } }
}

public struct SubscriptionConfig: Sendable {
    /// Leer lassen, wenn die App kein Jahresabo anbietet (siehe `init(oneTime:)`).
    public var yearlyID: String
    public var monthlyID: String?
    public var weeklyID: String?
    /// Geplante Länge des Gratis-Tests (nur zur Dokumentation). Angezeigt wird immer der echte
    /// Test, der in App Store Connect beim jeweiligen Abo eingestellt ist.
    public var trialDays: Int
    /// Käufe ohne Verlängerung (Einmalkauf, Zugang auf Zeit, Paket).
    public var oneTime: OneTimeOffers
    /// Geplante Preise in Euro, nur für die Beispiel-Bezahlseite in Bildschirmfotos (wenn Apple im Simulator
    /// keine Abos liefert). Echte Käufer sehen immer den Preis von Apple.
    public var sampleYearlyPrice: Double
    public var sampleMonthlyPrice: Double

    public init(
        yearlyID: String, monthlyID: String? = nil, weeklyID: String? = nil, trialDays: Int = 7,
        oneTime: OneTimeOffers = OneTimeOffers(), sampleYearlyPrice: Double = 29.99, sampleMonthlyPrice: Double = 4.99
    ) {
        self.sampleYearlyPrice = sampleYearlyPrice
        self.sampleMonthlyPrice = sampleMonthlyPrice
        self.oneTime = oneTime
        self.yearlyID = yearlyID
        self.monthlyID = monthlyID
        self.weeklyID = weeklyID
        self.trialDays = trialDays
    }

    /// App ganz ohne Abo: nur Käufe ohne Verlängerung.
    public init(oneTime: OneTimeOffers) {
        self.init(yearlyID: "", oneTime: oneTime)
    }

    /// Nur die Abos.
    /// Wochenabos bietet der Kern nicht an (Entscheidung des Inhabers, häufigster Geld-Ärger in der Branche):
    /// `weeklyID` wird nicht geladen und nie gezeigt, auch wenn eine App sie noch einträgt.
    public var subscriptionIDs: [String] { [yearlyID, monthlyID].compactMap { $0 }.filter { !$0.isEmpty } }
    public var allIDs: [String] { subscriptionIDs + oneTime.allIDs }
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
