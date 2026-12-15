import SwiftUI
import PhotoCore

/// Das „Rezept“ dieser App: alles, was sie vom Kern unterscheidet. Lichtprobe prüft Fotos auf dem Gerät
/// (Vision + Core Image) und richtet sie. Es wird nichts übertragen, kein KI-Server, kein Konto.
enum AppRecipe {
    static let appID = "lichtprobe"
    /// Anzeigename an einer Stelle (Name wird nach SOLL.md Nachtrag 19:50 mit Astra geprüft, ggf. ersetzt).
    static let displayName = "Gradino"

    /// Grundstil „Stufenlicht“ v2 (Projektstandard leicht); Aufbau-Variante siehe APP.md.
    static let theme: Theme = {
        var theme = baseTheme
        theme.system = .premium
        return theme
    }()

    private static let baseTheme = Theme(
        accent: Farbe.knopf,
        accentSecondary: Farbe.cyan,
        onAccent: Farbe.aufKnopf,
        fontDesign: .default,
        cornerRadius: 20,
        scanSymbol: "viewfinder",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .quiet,
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .straightToScan,
            paywall: .comparison,
            discovery: .checklist,
            captureFrame: .none,
            roadmap: .stepper,
            privacyLine: .belowTitle
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: displayName,
        theme: theme,
        // Die Wochen-Grenze (5 Befunde) führt die App selbst (Wochenkontingent), der Kern zählt nicht mit.
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "lichtprobe.voll.yearly",
            monthlyID: "lichtprobe.voll.monthly",
            weeklyID: nil,
            trialDays: 0,
            oneTime: OneTimeOffers(lifetimeID: "lichtprobe.voll.lifetime", listedFirst: false),
            // Beispielpreise für Bildschirmfotos (SOLL.md Abschnitt 3, Annahme unter CapCut).
            sampleYearlyPrice: 24.99,
            sampleMonthlyPrice: 3.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/lichtprobe/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/lichtprobe/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "viewfinder", text: T("paywall.b.befund"), freeValue: T("paywall.b.befund.free"), premiumValue: "∞"),
            PaywallBenefit(systemImage: "square.and.arrow.down", text: T("paywall.b.export"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "film", text: T("paywall.b.serie")),
            PaywallBenefit(systemImage: "archivebox", text: T("paywall.b.archiv"), freeValue: "✓", premiumValue: "✓")
        ],
        symbol: "viewfinder",
        freeNote: T("paywall.free")
    )

    /// Befunde pro Woche ohne Voll (SOLL.md Abschnitt 3).
    static let gratisProWoche = 5
    /// Höchstzahl Fotos einer Serie.
    static let serieMax = 50

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "viewfinder", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "motiv", title: T("q.motiv.title"), subtitle: T("q.motiv.sub"),
                kind: .choice([
                    OnboardingOption("familie", title: T("q.motiv.familie"), systemImage: "person.2"),
                    OnboardingOption("reise", title: T("q.motiv.reise"), systemImage: "map"),
                    OnboardingOption("verkauf", title: T("q.motiv.verkauf"), systemImage: "tag"),
                    OnboardingOption("verein", title: T("q.motiv.verein"), systemImage: "flag")
                ])
            )
        ]
    }
}
