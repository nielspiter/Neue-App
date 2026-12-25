import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "allergy"

    /// Schwarze Knöpfe (dunkel weiß) auf schlichtem Grund. Beere steht nur für Allergene, siehe `Palette`.
    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.ink,
            accentSecondary: Palette.ink,
            onAccent: Palette.onInk,
            fontDesign: .default,
            cornerRadius: 12,
            scanSymbol: "camera",
            surface: .filled,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .classic,
                onboardingProgress: .counter,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .planThenPaywall,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .none,
                roadmap: .timeline,
                consent: .hairline,
                profile: .list
            )
        )
        theme.page = Palette.page
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Spurenfrei",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "spurenfrei.premium.yearly",
            monthlyID: "spurenfrei.premium.monthly",
            trialDays: 7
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

    /// Die Bezahlseite ist `PaywallPage`; der Kern braucht den Inhalt nur als Rückfall.
    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.benefit"),
        benefits: [PaywallBenefit(systemImage: "camera", text: T("paywall.free"), freeValue: "3×", premiumValue: "∞")],
        symbol: "camera"
    )

    /// Das Allergenprofil wird nicht mitgeschickt: Die KI liest nur den Text, der Abgleich läuft auf dem iPhone.
    static func scanConfig() -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.back"), hint: T("scan.extra.back.hint")),
                ExtraShot(title: T("scan.extra.more"), hint: T("scan.extra.more.hint"))
            ],
            consentNote: T("scan.consent")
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

    /// Nach der Begrüßung (`WelcomeView`) zwei Fragen: eigene Allergene und Stärke.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "allergens", title: T("q.allergens.title"), subtitle: T("q.allergens.sub"),
                kind: .multiChoice(Allergen.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title, subtitle: $0.examples)
                } + [OnboardingOption("none", title: T("q.allergens.none"))])
            ),
            OnboardingQuestion(
                id: "severity", title: T("q.severity.title"), subtitle: T("q.severity.sub"),
                kind: .choice(Severity.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title, subtitle: $0.subtitle)
                })
            )
        ]
    }
}
