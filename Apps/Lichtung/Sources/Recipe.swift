import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Lichtung nutzt keinen Proxy und keine Kamera: Die Kennung "lichtung" ist nur vorgeschrieben, sie wird nie aufgerufen.
enum AppRecipe {
    static let appID = "lichtung"

    /// Kern-Gestaltung „premium“ mit Azur #1677F2 als einziger Akzentfarbe (Grundstil „Saldo Karten“, DESIGN_STANDARD).
    static let theme = Theme.premium(
        accent: Color(hex: 0x1677F2),
        onAccent: .white,
        scanSymbol: "rectangle.stack",
        layout: LayoutVariants(
            shell: .dock,
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .calm,
            discovery: .calm,
            captureFrame: .none,
            roadmap: .timeline,
            consent: .rows,
            privacyLine: .belowTitle,
            profile: .list
        )
    )

    /// Bilderkennung von Apple auf dem iPhone (nicht übers Internet). Wird im Profil beim Datenschutz genannt.
    static let onDevice = AIService(name: "Apple", privacy: URL(string: "https://www.apple.com/legal/privacy/")!)

    static let config = AppConfig(
        id: appID,
        displayName: "FotoSaldo",
        theme: theme,
        // Lichtung zählt keine Auswertungen, sondern Löschungen (150 im Monat gratis, siehe FreeAllowance).
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "lichtung.premium.yearly",
            monthlyID: "lichtung.premium.monthly",
            trialDays: 7,
            sampleYearlyPrice: 19.99,
            sampleMonthlyPrice: 2.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/lichtung/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/lichtung/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        proxy: ProxyConfig(baseURL: nil, sharedSecret: ""),
        aiService: onDevice,
        texts: [
            "settings.privacy.title": T("kern.privacy.title"),
            "settings.privacy.body": T("kern.privacy.body"),
            "settings.consent.none": T("kern.consent.none"),
            "settings.noFree": T("kern.noFree"),
            "settings.demoMode": T("kern.demoMode"),
            "settings.delete.message": T("kern.delete.message"),
            "paywall.calm.free": T("kern.paywall.free"),
            // Kurze Verweise, damit alle drei unter dem Kaufknopf in eine Zeile passen (Lichtung-D6).
            "paywall.restore": T("kern.paywall.restore"),
            "paywall.terms": T("kern.paywall.terms"),
            "paywall.privacy": T("kern.paywall.privacy")
        ]
    )

    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "trash", text: T("paywall.b.delete"), freeValue: T("paywall.b.delete.free"), premiumValue: "∞"),
                PaywallBenefit(systemImage: "text.viewfinder", text: T("paywall.b.reasons"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "rectangle.stack", text: T("paywall.b.pass"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "chart.bar", text: T("paywall.b.balance"), freeValue: "✓", premiumValue: "✓")
            ],
            symbol: "rectangle.stack",
            freeNote: T("paywall.free")
        )
    }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "rectangle.stack", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"),
                kind: .choice([
                    OnboardingOption("space", title: T("q.goal.space"), systemImage: "externaldrive"),
                    OnboardingOption("screenshots", title: T("q.goal.screenshots"), systemImage: "doc.text.viewfinder"),
                    OnboardingOption("series", title: T("q.goal.series"), systemImage: "square.stack"),
                    OnboardingOption("videos", title: T("q.goal.videos"), systemImage: "film")
                ])
            )
        ]
    }
}
