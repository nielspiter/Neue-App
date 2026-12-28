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
        scanSymbol: "circle.dotted",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .grouped,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .classic,   // normale Leiste mit fünf Zielen (D2)
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .comparison,   // nur Rückfall: Die App zeigt ihre eigene Seite (`AspektaPaywall`)
            discovery: .rings,
            captureFrame: .none,
            roadmap: .timeline,
            consent: .rows,
            privacyLine: .belowShutter,
            profile: .card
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
            // Das Abo heißt überall wie im App Store: „Aspekta Plus“.
            "onboarding.price": T("core.onboarding.price"),
            "onboarding.price.trial": T("core.onboarding.price.trial"),
            "onboarding.price.free": T("core.onboarding.price.free"),
            "paywall.col.premium": "Plus",
            "paywall.pending.message": T("core.paywall.pending.message"),
            "settings.premiumActive": T("core.settings.premiumActive"),
            "settings.getPremium": T("core.settings.getPremium"),
            "settings.getPremium.card": T("core.settings.getPremium.card"),
            "settings.cancel.help": T("core.settings.cancel.help"),
            "consent.title": T("core.consent.title"),
            "consent.send.title": T("core.consent.send.title"),
            "consent.send.detail": T("core.consent.send.detail"),
            "consent.local.title": T("core.consent.local.title"),
            "consent.local.detail": T("core.consent.local.detail"),
            "consent.control.title": T("core.consent.control.title"),
            "consent.control.detail": T("core.consent.control.detail"),
            "consent.agree": T("core.consent.agree"),
            "capture.private": T("core.capture.private"),
            "error.notConfigured": T("core.error.notConfigured"),
            "settings.delete.message": T("core.settings.delete.message"),
            "settings.privacy.body": T("core.settings.privacy.body")
        ]
    }

    /// Rückfall, falls der Kern seine eigene Seite zeigt (gezeigt wird `AspektaPaywall`): voller Name, eine kurze Frage, Preise, dann die Tabelle Gratis/Plus. Was gratis bleibt, steht ehrlich dabei.
    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.name"),
        subheadline: T("paywall.headline"),
        benefits: [
            PaywallBenefit(systemImage: "circle.dotted", text: T("paywall.b.patterns"), freeValue: "–", premiumValue: "✓"),
            PaywallBenefit(systemImage: "camera", text: T("paywall.b.diary"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "person.2", text: T("paywall.b.compare"), freeValue: "2", premiumValue: "∞"),
            PaywallBenefit(systemImage: TabSymbol.chart, text: T("paywall.b.chart"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: TabSymbol.sky, text: T("paywall.b.sky"), freeValue: "✓", premiumValue: "✓")
        ],
        symbol: "circle.dotted"
    ) }

    /// Beispiel-Auswertung, nur für automatische Bildschirmfotos (`-shotScan YES`). Sonst nil: Fehlt im Bau die Adresse des
    /// Auswertungsdienstes, gäbe der Kern das Beispiel für jedes eigene Foto als Ergebnis aus. Ohne Beispiel sagt er, dass nichts verschickt wurde.
    static func demoResult(defaults: UserDefaults = .standard) -> Data? {
        guard defaults.bool(forKey: "shotScan") else { return nil }
        return Bundle.main.url(forResource: "DemoDiary", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
    }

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
        Badge(id: "first_entry", title: T("badge.first"), detail: T("badge.first.d"), systemImage: "square.and.pencil"),
        Badge(id: "entries_14", title: T("badge.14"), detail: T("badge.14.d"), systemImage: "circle.dotted"),
        Badge(id: "entries_28", title: T("badge.28"), detail: T("badge.28.d"), systemImage: "moon.stars"),
        Badge(id: "compare_1", title: T("badge.compare"), detail: T("badge.compare.d"), systemImage: "person.2"),
        Badge(id: "sky_1", title: T("badge.sky"), detail: T("badge.sky.d"), systemImage: "camera")
    ] }

    /// Eine Frage nach der Begrüßung (`WelcomeView`); danach folgt die Geburtsdaten-Seite (Plan-Seite des Kerns).
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "use", title: T("q.use.title"), subtitle: T("q.use.sub"),
                // Kennungen = `StartPage.options`: Die Antwort bestimmt, womit die App startet.
                kind: .choice([
                    OnboardingOption("today", title: T("q.use.today"), systemImage: TabSymbol.today),
                    OnboardingOption("chart", title: T("q.use.chart"), systemImage: TabSymbol.chart),
                    OnboardingOption("diary", title: T("q.use.diary"), systemImage: TabSymbol.diary),
                    OnboardingOption("sky", title: T("q.use.sky"), systemImage: TabSymbol.sky)
                ])
            )
        ]
    }
}

/// Zeichen der fünf Bereiche, in Menüleiste und Einstieg dieselben.
enum TabSymbol {
    static let today = "sun.horizon"
    /// Rad mit Mitte. Ein halb gefüllter Kreis kehrte im Dunkeln scheinbar seine Hälften um.
    static let chart = "smallcircle.circle"
    static let diary = "circle.dotted"
    static let sky = "moon.stars"
    static let profile = "person"
}
