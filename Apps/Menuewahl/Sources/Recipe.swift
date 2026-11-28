import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "menu"

    /// Weinrot und Safran: warm wie ein Restaurantabend, klar unterscheidbar von den anderen Essens-Apps.
    static let theme = Theme(
        accent: Color(hex: 0x9B1D4C),
        accentSecondary: Color(hex: 0xE8A33D),
        onAccent: .white,
        fontDesign: .rounded,
        cornerRadius: 20,
        scanSymbol: "menucard.fill",
        surface: .filled,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .classic,
            onboardingProgress: .counter,
            onboardingOptions: .tiles,
            onboardingCentered: false,
            entry: .straightToScan,
            paywall: .timeline,
            discovery: .beam,
            captureFrame: .rounded,
            roadmap: .cards
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Menüwahl",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "menuewahl.premium.yearly",
            monthlyID: "menuewahl.premium.monthly",
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/menuewahl/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/menuewahl/support.html")
        ),
        minimumAge: nil,
        // Ziel "leichter essen": Hilfe-Adressen bei Essstörungen im Profil anbieten.
        showsEatingDisorderHelp: true,
        showsMedicalDisclaimer: true
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "menucard.fill", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "text.bubble.fill", text: T("paywall.b.phrase"), freeValue: "✓"),
            PaywallBenefit(systemImage: "doc.on.doc.fill", text: T("paywall.b.pages"), freeValue: "✓"),
            PaywallBenefit(systemImage: "fork.knife.circle.fill", text: T("paywall.b.places"), freeValue: "✓")
        ],
        symbol: "menucard.fill"
    )

    static func scanConfig(answers: OnboardingAnswers, hunger: Hunger, taste: [String: String] = [:]) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.page2"), hint: T("scan.extra.page2.hint")),
                ExtraShot(title: T("scan.extra.page3"), hint: T("scan.extra.page3.hint"))
            ],
            context: { DinerProfile(answers: answers).context(hunger: hunger).merging(taste) { current, _ in current } }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_menu", title: T("badge.first_menu"), detail: T("badge.first_menu.d"), systemImage: "menucard.fill"),
        Badge(id: "first_pick", title: T("badge.first_pick"), detail: T("badge.first_pick.d"), systemImage: "hand.point.up.left.fill"),
        Badge(id: "waiter", title: T("badge.waiter"), detail: T("badge.waiter.d"), systemImage: "text.bubble.fill"),
        Badge(id: "places_3", title: T("badge.places_3"), detail: T("badge.places_3.d"), systemImage: "fork.knife"),
        Badge(id: "places_10", title: T("badge.places_10"), detail: T("badge.places_10.d"), systemImage: "map.fill"),
        Badge(id: "fit_10", title: T("badge.fit_10"), detail: T("badge.fit_10.d"), systemImage: "target"),
        Badge(id: "abroad", title: T("badge.abroad"), detail: T("badge.abroad.d"), systemImage: "globe.europe.africa.fill")
    ]

    /// Kurz vor dem ersten Foto: Begrüßung, Ziel, worauf geachtet werden soll (höchstens drei Seiten).
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "menucard.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"), subtitle: T("q.goal.sub"),
                kind: .choice(DinerGoal.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title, subtitle: $0.subtitle, systemImage: $0.symbol)
                })
            ),
            OnboardingQuestion(
                id: "restrictions", title: T("q.restrictions.title"), subtitle: T("q.restrictions.sub"),
                kind: .multiChoice(Restriction.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title, systemImage: $0.symbol)
                } + [OnboardingOption("none", title: T("q.restrictions.none"), systemImage: "checkmark.circle")])
            )
        ]
    }
}
