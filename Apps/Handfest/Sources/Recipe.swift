import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "repair"

    static let theme = Theme(
        accent: Color(hex: 0xE2570F),
        accentSecondary: Color(hex: 0xF2A516),
        onAccent: .white,
        fontDesign: .default,
        cornerRadius: 12,
        scanSymbol: "wrench.and.screwdriver.fill",
        surface: .elevated,
        buttonShape: .block,
        buttonFill: .gradient,
        backdrop: .grouped,
        headingWeight: .bold,
        layout: LayoutVariants(
            shell: .classic,
            onboardingProgress: .bar,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .timeline,
            discovery: .beam,
            captureFrame: .corners,
            roadmap: .stepper
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Handfest",
        theme: theme,
        freeScans: 2,
        subscriptions: SubscriptionConfig(
            yearlyID: "handfest.premium.yearly",
            monthlyID: "handfest.premium.monthly",
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/handfest/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/handfest/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "camera.viewfinder", text: T("paywall.b.scans"), freeValue: "2×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "eurosign.circle.fill", text: T("paywall.b.cost"), freeValue: "✓"),
            PaywallBenefit(systemImage: "checkmark.seal.fill", text: T("paywall.b.quotes"), freeValue: "✓"),
            PaywallBenefit(systemImage: "list.number", text: T("paywall.b.guide"), freeValue: "✓"),
            PaywallBenefit(systemImage: "shield.lefthalf.filled", text: T("paywall.b.safety"), freeValue: "✓")
        ],
        symbol: "wrench.and.screwdriver.fill"
    )

    static func scanConfig(answers: OnboardingAnswers, quick: QuickAnswers = QuickAnswers()) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.close"), hint: T("scan.extra.close.hint")),
                ExtraShot(title: T("scan.extra.wide"), hint: T("scan.extra.wide.hint"))
            ],
            context: { context(answers: answers).merging(quick.context) { _, new in new } }
        )
    }

    /// Was die KI über den Haushalt wissen soll (nur Antworten aus dem Fragebogen, nichts Persönliches).
    static func context(answers: OnboardingAnswers) -> [String: String] {
        var context: [String: String] = [:]
        switch answers["housing"] {
        case "rent": context["housing"] = "rents the home (tenant)"
        case "own_flat": context["housing"] = "owns a flat in a shared building"
        case "own_house": context["housing"] = "owns a house"
        default: break
        }
        switch answers["area"] {
        case "city": context["area"] = "big city"
        case "town": context["area"] = "small or medium town"
        case "rural": context["area"] = "rural area"
        default: break
        }
        switch answers["skill"] {
        case "none": context["skill"] = "none, never repaired anything"
        case "some": context["skill"] = "some, simple repairs"
        case "handy": context["skill"] = "experienced DIYer"
        default: break
        }
        switch answers["tools"] {
        case "few": context["tools"] = "hardly any"
        case "basic": context["tools"] = "basic hand tools"
        case "workshop": context["tools"] = "well equipped incl. power tools"
        default: break
        }
        return context
    }

    static var isTenant: Bool { OnboardingStore.load()["housing"] == "rent" }

    static let badges: [Badge] = [
        Badge(id: "first_scan", title: T("badge.first_scan"), detail: T("badge.first_scan.d"), systemImage: "camera.viewfinder"),
        Badge(id: "first_quote", title: T("badge.first_quote"), detail: T("badge.first_quote.d"), systemImage: "doc.text.magnifyingglass"),
        Badge(id: "compare", title: T("badge.compare"), detail: T("badge.compare.d"), systemImage: "scalemass.fill"),
        Badge(id: "first_fix", title: T("badge.first_fix"), detail: T("badge.first_fix.d"), systemImage: "checkmark.seal.fill"),
        Badge(id: "first_diy", title: T("badge.first_diy"), detail: T("badge.first_diy.d"), systemImage: "hammer.fill"),
        Badge(id: "fixes_5", title: T("badge.fixes_5"), detail: T("badge.fixes_5.d"), systemImage: "star.fill"),
        Badge(id: "saved_100", title: T("badge.saved_100"), detail: T("badge.saved_100.d"), systemImage: "eurosign.circle.fill"),
        Badge(id: "saved_500", title: T("badge.saved_500"), detail: T("badge.saved_500.d"), systemImage: "trophy.fill")
    ]

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "wrench.and.screwdriver.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "housing", title: T("q.housing.title"), subtitle: T("q.housing.sub"),
                kind: .choice([
                    OnboardingOption("rent", title: T("q.housing.rent"), subtitle: T("q.housing.rent.sub"), systemImage: "key.fill"),
                    OnboardingOption("own_flat", title: T("q.housing.own_flat"), systemImage: "building.2.fill"),
                    OnboardingOption("own_house", title: T("q.housing.own_house"), systemImage: "house.fill")
                ])
            ),
            OnboardingQuestion(
                id: "area", title: T("q.area.title"), subtitle: T("q.area.sub"),
                kind: .choice([
                    OnboardingOption("city", title: T("q.area.city"), systemImage: "building.columns.fill"),
                    OnboardingOption("town", title: T("q.area.town"), systemImage: "house.and.flag.fill"),
                    OnboardingOption("rural", title: T("q.area.rural"), systemImage: "tree.fill")
                ])
            ),
            OnboardingQuestion(
                id: "skill", title: T("q.skill.title"),
                kind: .choice([
                    OnboardingOption("none", title: T("q.skill.none"), subtitle: T("q.skill.none.sub"), systemImage: "questionmark.circle.fill"),
                    OnboardingOption("some", title: T("q.skill.some"), subtitle: T("q.skill.some.sub"), systemImage: "screwdriver.fill"),
                    OnboardingOption("handy", title: T("q.skill.handy"), subtitle: T("q.skill.handy.sub"), systemImage: "hammer.fill")
                ])
            ),
            OnboardingQuestion(
                id: "tools", title: T("q.tools.title"),
                kind: .choice([
                    OnboardingOption("few", title: T("q.tools.few"), systemImage: "tray"),
                    OnboardingOption("basic", title: T("q.tools.basic"), subtitle: T("q.tools.basic.sub"), systemImage: "wrench.adjustable.fill"),
                    OnboardingOption("workshop", title: T("q.tools.workshop"), subtitle: T("q.tools.workshop.sub"), systemImage: "powerplug.fill")
                ])
            ),
            OnboardingQuestion(
                id: "safety", title: T("q.safety.title"), subtitle: T("q.safety.sub"),
                kind: .info(systemImage: "shield.lefthalf.filled", bullets: [T("q.safety.b1"), T("q.safety.b2"), T("q.safety.b3")])
            )
        ]
    }
}

/// Abzeichen auswerten.
@MainActor
enum Achievements {
    static func evaluate(cases: [RepairCase], badges: BadgeStore) {
        let summary = Ledger.summary(of: cases)
        badges.evaluate("first_scan", when: !cases.isEmpty)
        badges.evaluate("first_quote", when: cases.contains { !$0.quotes.isEmpty })
        badges.evaluate("compare", when: cases.contains { $0.quotes.count >= 2 })
        badges.evaluate("first_fix", when: summary.doneCount >= 1)
        badges.evaluate("first_diy", when: summary.diyDoneCount >= 1)
        badges.evaluate("fixes_5", when: summary.doneCount >= 5)
        badges.evaluate("saved_100", when: summary.saved >= 100)
        badges.evaluate("saved_500", when: summary.saved >= 500)
    }
}
