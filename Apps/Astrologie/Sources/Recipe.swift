import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Name „Aspekta“ (blinde gemeinsame Bewertung Claude + Astra, 15.12.2026, marke/abstimmung.md). Aufbau-Zeile: APP.md.
enum AppRecipe {
    static let appID = "astrologie"
    static let displayName = "Aspekta"

    /// Grundstil nach Projektstandard Design 23:25 (Werte zentral in `Ink`, Style.swift).
    static let theme: Theme = {
        var theme = baseTheme
        // Fragebogen und Bezahlseite auf demselben Grund wie die App.
        theme.page = Ink.sheet
        return theme
    }()

    private static let baseTheme = Theme(
        accent: Ink.midnight,
        accentSecondary: Ink.midnight,   // eine Akzentfarbe, nirgends ein Verlauf
        onAccent: Ink.onMidnight,
        fontDesign: .default,
        cornerRadius: 20,
        scanSymbol: "book.closed",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .grouped,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .classic,   // normale Leiste mit fünf Zielen (D2)
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: true,
            entry: .planThenMain,
            paywall: .comparison,   // Platz 1 s5-v3 (Tabelle Gratis/Plus), Alternative .timeline = s5-v4
            discovery: .rings,
            captureFrame: .none,
            roadmap: .timeline,
            consent: .rows,
            privacyLine: .belowShutter
        )
    )

    static var config: AppConfig { AppConfig(
        id: appID,
        displayName: displayName,
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "astrologie.premium.yearly",
            monthlyID: "astrologie.premium.monthly",
            trialDays: 7,
            // Nur Beispielpreise für Bildschirmfotos (SOLL.md 2: 4,99 €/Monat, 34,99 €/Jahr). Käufer sehen
            // immer Preis, Testzeit und Abbuchung aus dem geladenen Apple-Angebot.
            sampleYearlyPrice: 34.99,
            sampleMonthlyPrice: 4.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/astrologie/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/astrologie/support.html")
        ),
        minimumAge: 16,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        texts: coreTexts
    ) }

    /// Eigene Wortlaute für Texte des Kerns.
    static var coreTexts: [String: String] {
        [
            "consent.title": T("core.consent.title"),
            "consent.send.title": T("core.consent.send.title"),
            "consent.send.detail": T("core.consent.send.detail"),
            "consent.local.title": T("core.consent.local.title"),
            "consent.local.detail": T("core.consent.local.detail"),
            "consent.control.title": T("core.consent.control.title"),
            "consent.control.detail": T("core.consent.control.detail"),
            "consent.agree": T("core.consent.agree"),
            "capture.private": T("core.capture.private"),
            "settings.delete.message": T("core.settings.delete.message"),
            "settings.privacy.body": T("core.settings.privacy.body")
        ]
    }

    /// Ehrlich (SOLL 2): Horoskop, Tagestext, Himmel, Vergleiche und Tagebuch-Schreiben bleiben gratis; begrenzt sind nur die KI-Auswertungen.
    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "book.closed", text: T("paywall.b.diary"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "chart.dots.scatter", text: T("paywall.b.patterns"), freeValue: "–", premiumValue: "✓"),
            PaywallBenefit(systemImage: "circle.circle", text: T("paywall.b.chart"), freeValue: "✓"),
            PaywallBenefit(systemImage: "camera.viewfinder", text: T("paywall.b.sky"), freeValue: "✓"),
            PaywallBenefit(systemImage: "person.2", text: T("paywall.b.compare"), freeValue: "2", premiumValue: "∞")
        ],
        symbol: "circle.circle"
    ) }

    /// Tagebuch-Foto: ein Foto des Tages. Gesendet wird nur das Foto; Satz, Stimmung und Geburtsdaten bleiben auf dem Gerät (SOLL 8).
    static func diaryConfig() -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3")],
            checksPhotoQuality: false,
            context: { [:] },
            capturePrivacyLine: T("core.capture.private")
        )
    }

    static var badges: [Badge] { [
        Badge(id: "first_entry", title: T("badge.first"), detail: T("badge.first.d"), systemImage: "book.closed"),
        Badge(id: "entries_14", title: T("badge.14"), detail: T("badge.14.d"), systemImage: "chart.dots.scatter"),
        Badge(id: "entries_28", title: T("badge.28"), detail: T("badge.28.d"), systemImage: "moon.stars"),
        Badge(id: "compare_1", title: T("badge.compare"), detail: T("badge.compare.d"), systemImage: "person.2"),
        Badge(id: "sky_1", title: T("badge.sky"), detail: T("badge.sky.d"), systemImage: "camera.viewfinder")
    ] }

    /// Kurze Begrüßung; danach folgt die Geburtsdaten-Seite (Plan-Seite des Kerns).
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "circle.circle", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "use", title: T("q.use.title"), subtitle: T("q.use.sub"),
                // Kennungen = `StartPage.options`: Die Antwort bestimmt, womit die App startet.
                kind: .choice([
                    OnboardingOption("today", title: T("q.use.today"), systemImage: "sun.max"),
                    OnboardingOption("chart", title: T("q.use.chart"), systemImage: "circle.circle"),
                    OnboardingOption("diary", title: T("q.use.diary"), systemImage: "book.closed"),
                    OnboardingOption("sky", title: T("q.use.sky"), systemImage: "moon.stars")
                ])
            )
        ]
    }
}
