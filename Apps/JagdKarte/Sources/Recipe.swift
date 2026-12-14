import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Jagd-Karte hat keine Foto-Auswertung: Der Kern liefert Fragebogen, Bezahlseite, Abo und Menüleiste.
enum AppRecipe {
    static let appID = "jagdkarte"

    /// Grundstil „Drückjagd-Signal“ (Empfehlung der Entwürfe v3, 14.12.2026, bis zur Wahl des Inhabers): Signalorange als Fläche,
    /// Tintenblau als zweite Farbe, harte Kanten. Hell: Orange abgedunkelt, damit es auch als Schrift auf Grau lesbar bleibt.
    static let signal = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0xFF / 255, green: 0x7A / 255, blue: 0x26 / 255, alpha: 1)
            : UIColor(red: 0xC8 / 255, green: 0x4A / 255, blue: 0x00 / 255, alpha: 1)
    })
    /// Schrift auf Signal-Flächen: hell Weiß (Kontrast 4,6:1 auf #C84A00), dunkel Schwarz (auf #FF7A26 über 7:1).
    static let onSignal = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? .black : .white })
    static let ink = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0x9D / 255, green: 0xAE / 255, blue: 0xF0 / 255, alpha: 1)
            : UIColor(red: 0x1A / 255, green: 0x25 / 255, blue: 0x50 / 255, alpha: 1)
    })
    static let good = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0.44, green: 0.85, blue: 0.62, alpha: 1) : UIColor(red: 0x00 / 255, green: 0x47 / 255, blue: 0x2E / 255, alpha: 1) })
    static let borderline = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0.98, green: 0.78, blue: 0.33, alpha: 1) : UIColor(red: 0xA2 / 255, green: 0x68 / 255, blue: 0x00 / 255, alpha: 1) })
    static let bad = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 1.0, green: 0.45, blue: 0.47, alpha: 1) : UIColor(red: 0xAD / 255, green: 0x0A / 255, blue: 0x22 / 255, alpha: 1) })

    static func color(_ fit: WindFit) -> Color {
        switch fit {
        case .good: return good
        case .borderline: return borderline
        case .bad: return bad
        case .unknown: return .secondary
        }
    }

    /// Aufbau-Variante (Vorschlag für `docs/VARIANTEN.md`, Abstand 8 von 15 zu jeder vergebenen Zeile):
    /// dock · segments · tiles · mittig · planThenMain · timeline · calm · none · cards · outlined · block, gradient · grouped · default, bold.
    /// Strenge Gestaltung (`system = .premium`) wie alle neuen Apps (Handbuch Schritt 6).
    static let theme: Theme = {
        var theme = Theme(
            accent: AppRecipe.signal,
            accentSecondary: AppRecipe.ink,
            onAccent: .white,
            fontDesign: .default,
            cornerRadius: 4,
            scanSymbol: "plus",
            surface: .outlined,
            buttonShape: .block,
            buttonFill: .gradient,
            backdrop: .grouped,
            headingWeight: .bold,
            layout: LayoutVariants(
                shell: .dock,
                onboardingProgress: .segments,
                onboardingOptions: .tiles,
                onboardingCentered: true,
                entry: .planThenMain,
                paywall: .timeline,
                discovery: .calm,
                captureFrame: .none,
                roadmap: .cards
            )
        )
        theme.system = .premium
        return theme
    }()

    /// Gratis bleibt: ein Revier und so viele Einrichtungen; Strecke und Sichtungen sind nie begrenzt.
    static let freeReviere = 1
    static let freeFacilities = 8

    static let config = AppConfig(
        id: appID,
        displayName: "Jagd-Karte",
        theme: theme,
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "jagdkarte.premium.yearly",
            monthlyID: "jagdkarte.premium.monthly",
            // Kein Wochenabo (Messlatte Nr. 23).
            weeklyID: nil,
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/jagdkarte/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/jagdkarte/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "map", text: T("paywall.b.reviere"), freeValue: "1", premiumValue: "∞"),
            PaywallBenefit(systemImage: "chair.lounge", text: T("paywall.b.facilities"), freeValue: "\(freeFacilities)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "wind", text: T("paywall.b.wind")),
            PaywallBenefit(systemImage: "square.and.arrow.up", text: T("paywall.b.export")),
            PaywallBenefit(systemImage: "list.bullet", text: T("paywall.b.log"), freeValue: "✓", premiumValue: "✓")
        ],
        symbol: "map",
        freeNote: T("paywall.free")
    )

    /// Fragebogen kurz: Begrüßung, Bundesland, wie viele Reviere.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "map", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "region", title: T("q.region.title"), subtitle: T("q.region.sub"),
                kind: .choice(HuntingRegion.allCases.map { OnboardingOption($0.rawValue, title: $0.title) })
            ),
            OnboardingQuestion(
                id: "role", title: T("q.role.title"), subtitle: T("q.role.sub"),
                kind: .choice([
                    OnboardingOption("tenant", title: T("q.role.tenant"), systemImage: "key"),
                    OnboardingOption("guest", title: T("q.role.guest"), systemImage: "person.badge.key"),
                    OnboardingOption("new", title: T("q.role.new"), systemImage: "graduationcap")
                ])
            )
        ]
    }
}
