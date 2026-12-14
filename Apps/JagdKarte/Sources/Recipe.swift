import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Jagd-Karte hat keine Foto-Auswertung: Der Kern liefert Fragebogen, Bezahlseite, Abo und Menüleiste.
enum AppRecipe {
    static let appID = "jagdkarte"

    /// Rotwild-Rost als Akzent, Dämmerblau als zweite Farbe (Sichtungen, Wetter). Eigene Farbwelt, nicht die des Leitbilds.
    static let rust = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0xE0 / 255, green: 0x7A / 255, blue: 0x55 / 255, alpha: 1)
            : UIColor(red: 0x9A / 255, green: 0x3B / 255, blue: 0x1E / 255, alpha: 1)
    })
    static let dusk = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0x7F / 255, green: 0xA7 / 255, blue: 0xC9 / 255, alpha: 1)
            : UIColor(red: 0x3D / 255, green: 0x5A / 255, blue: 0x80 / 255, alpha: 1)
    })
    static let good = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0.44, green: 0.81, blue: 0.56, alpha: 1) : UIColor(red: 0.18, green: 0.49, blue: 0.29, alpha: 1) })
    static let borderline = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0.94, green: 0.76, blue: 0.35, alpha: 1) : UIColor(red: 0.54, green: 0.35, blue: 0.0, alpha: 1) })
    static let bad = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0.94, green: 0.54, blue: 0.49, alpha: 1) : UIColor(red: 0.64, green: 0.15, blue: 0.11, alpha: 1) })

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
            accent: AppRecipe.rust,
            accentSecondary: AppRecipe.dusk,
            onAccent: .white,
            fontDesign: .default,
            cornerRadius: 12,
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
