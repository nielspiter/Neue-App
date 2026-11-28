import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "allergy"

    /// Pflaume und Pfirsich: ruhig und schützend, bewusst kein "Ampel-Grün", damit nichts nach "sicher" aussieht.
    static let theme = Theme(
        accent: Color(hex: 0x7A2E8E),
        accentSecondary: Color(hex: 0xFF8A65),
        onAccent: .white,
        fontDesign: .default,
        cornerRadius: 18,
        scanSymbol: "text.viewfinder",
        surface: .filled,
        buttonShape: .capsule,
        buttonFill: .gradient,
        backdrop: .grouped,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .floating,
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .straightToScan,
            paywall: .spotlight,
            discovery: .checklist,
            captureFrame: .none,
            roadmap: .timeline
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Spurenfrei",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "spurenfrei.premium.yearly",
            monthlyID: "spurenfrei.premium.monthly",
            weeklyID: "spurenfrei.premium.weekly",
            trialDays: 3
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/spurenfrei/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/spurenfrei/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: true
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "text.viewfinder", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "person.text.rectangle.fill", text: T("paywall.b.card"), freeValue: "✓"),
            PaywallBenefit(systemImage: "arrow.triangle.2.circlepath", text: T("paywall.b.recheck"), freeValue: "✓"),
            PaywallBenefit(systemImage: "plus.circle.fill", text: T("paywall.b.custom"), freeValue: "✓")
        ],
        symbol: "checkmark.shield.fill"
    )

    static func scanConfig(profile: AllergyProfile) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.back"), hint: T("scan.extra.back.hint")),
                ExtraShot(title: T("scan.extra.more"), hint: T("scan.extra.more.hint"))
            ],
            context: { profile.context }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_check", title: T("badge.first_check"), detail: T("badge.first_check.d"), systemImage: "text.viewfinder"),
        Badge(id: "checks_10", title: T("badge.checks_10"), detail: T("badge.checks_10.d"), systemImage: "list.bullet.clipboard.fill"),
        Badge(id: "checks_50", title: T("badge.checks_50"), detail: T("badge.checks_50.d"), systemImage: "checkmark.shield.fill"),
        Badge(id: "card", title: T("badge.card"), detail: T("badge.card.d"), systemImage: "person.text.rectangle.fill"),
        Badge(id: "recheck", title: T("badge.recheck"), detail: T("badge.recheck.d"), systemImage: "arrow.triangle.2.circlepath"),
        Badge(id: "abroad", title: T("badge.abroad"), detail: T("badge.abroad.d"), systemImage: "globe.europe.africa.fill"),
        Badge(id: "menu", title: T("badge.menu"), detail: T("badge.menu.d"), systemImage: "menucard.fill")
    ]

    /// Kurz vor dem ersten Foto: Begrüßung, eigene Allergene, Stärke (drei Seiten).
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "checkmark.shield.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "allergens", title: T("q.allergens.title"), subtitle: T("q.allergens.sub"),
                kind: .multiChoice(Allergen.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title, subtitle: $0.examples, systemImage: $0.symbol)
                } + [OnboardingOption("none", title: T("q.allergens.none"), systemImage: "questionmark.circle")])
            ),
            OnboardingQuestion(
                id: "severity", title: T("q.severity.title"), subtitle: T("q.severity.sub"),
                kind: .choice(Severity.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title, subtitle: $0.subtitle, systemImage: $0.symbol)
                })
            )
        ]
    }
}
