import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "vegan"

    /// Zeile "Grünteller (Vegan-Coach)" in docs/VARIANTEN.md.
    static let theme = Theme(
        accent: Color(hex: 0x3B8F5A),
        accentSecondary: Color(hex: 0xE0A526),
        onAccent: .white,
        fontDesign: .rounded,
        cornerRadius: 20,
        scanSymbol: "leaf.fill",
        surface: .elevated,
        buttonShape: .rounded,
        buttonFill: .gradient,
        backdrop: .plain,
        headingWeight: .bold,
        layout: LayoutVariants(
            shell: .dock,
            onboardingProgress: .segments,
            onboardingOptions: .rows,
            onboardingCentered: true,
            entry: .planThenPaywall,
            paywall: .comparison,
            discovery: .checklist,
            captureFrame: .corners,
            roadmap: .cards
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Grünteller",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "gruenteller.premium.yearly",
            monthlyID: "gruenteller.premium.monthly",
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/gruenteller/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/gruenteller/support.html")
        ),
        minimumAge: 16,
        showsEatingDisorderHelp: true,
        showsMedicalDisclaimer: true
    )

    /// Ehrlich: Ampel, Einkaufsliste, Ergänzungen und Verlauf gehen auch ohne Abo.
    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "camera.viewfinder", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "arrow.triangle.swap", text: T("paywall.b.swaps"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "circle.grid.3x3.fill", text: T("paywall.b.lights"), freeValue: "✓"),
            PaywallBenefit(systemImage: "cart.fill", text: T("paywall.b.shopping"), freeValue: "✓"),
            PaywallBenefit(systemImage: "pills.fill", text: T("paywall.b.supplements"), freeValue: "✓")
        ],
        symbol: "leaf.fill"
    )

    static func scanConfig(focus: [Nutrient], supplements: [Supplement]) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            context: {
                var ctx: [String: String] = [:]
                if !focus.isEmpty { ctx["focus"] = focus.map(\.rawValue).joined(separator: ", ") }
                if !supplements.isEmpty { ctx["supplements"] = supplements.map(\.rawValue).joined(separator: ", ") }
                return ctx
            }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_plate", title: T("badge.first_plate"), detail: T("badge.first_plate.d"), systemImage: "leaf.fill"),
        Badge(id: "plates_10", title: T("badge.plates_10"), detail: T("badge.plates_10.d"), systemImage: "fork.knife"),
        Badge(id: "plates_50", title: T("badge.plates_50"), detail: T("badge.plates_50.d"), systemImage: "trophy.fill"),
        Badge(id: "streak_3", title: T("badge.streak_3"), detail: T("badge.streak_3.d"), systemImage: "flame.fill"),
        Badge(id: "streak_7", title: T("badge.streak_7"), detail: T("badge.streak_7.d"), systemImage: "flame.circle.fill"),
        Badge(id: "b12_safe", title: T("badge.b12_safe"), detail: T("badge.b12_safe.d"), systemImage: "pills.fill"),
        Badge(id: "green_4", title: T("badge.green_4"), detail: T("badge.green_4.d"), systemImage: "circle.grid.2x2.fill"),
        Badge(id: "green_6", title: T("badge.green_6"), detail: T("badge.green_6.d"), systemImage: "crown.fill"),
        Badge(id: "swap_saved", title: T("badge.swap_saved"), detail: T("badge.swap_saved.d"), systemImage: "arrow.triangle.swap"),
        Badge(id: "shop_5", title: T("badge.shop_5"), detail: T("badge.shop_5.d"), systemImage: "cart.fill")
    ]

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "leaf.circle.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "since", title: T("q.since.title"),
                kind: .choice([
                    OnboardingOption("transition", title: T("q.since.transition"), subtitle: T("q.since.transition.sub"), systemImage: "arrow.right.circle.fill"),
                    OnboardingOption("new", title: T("q.since.new"), subtitle: T("q.since.new.sub"), systemImage: "sparkle"),
                    OnboardingOption("years", title: T("q.since.years"), subtitle: T("q.since.years.sub"), systemImage: "leaf.fill"),
                    OnboardingOption("long", title: T("q.since.long"), subtitle: T("q.since.long.sub"), systemImage: "tree.fill")
                ])
            ),
            OnboardingQuestion(
                id: "sex", title: T("q.sex.title"), subtitle: T("q.sex.sub"),
                kind: .choice([
                    OnboardingOption("female", title: T("q.sex.female")),
                    OnboardingOption("male", title: T("q.sex.male")),
                    OnboardingOption("other", title: T("q.sex.other"))
                ])
            ),
            OnboardingQuestion(id: "birthYear", title: T("q.birth.title"), subtitle: T("q.birth.sub"), kind: .birthYear),
            OnboardingQuestion(
                id: "weight", title: T("q.weight.title"), subtitle: T("q.weight.sub"),
                kind: .number(unit: "kg", range: 35...200, step: 1, defaultValue: { answers in
                    answers["sex"] == "male" ? 75 : 63
                })
            ),
            OnboardingQuestion(
                id: "activity", title: T("q.activity.title"),
                kind: .choice([
                    OnboardingOption("low", title: T("q.activity.low"), subtitle: T("q.activity.low.sub"), systemImage: "figure.walk"),
                    OnboardingOption("medium", title: T("q.activity.medium"), subtitle: T("q.activity.medium.sub"), systemImage: "figure.hiking"),
                    OnboardingOption("high", title: T("q.activity.high"), subtitle: T("q.activity.high.sub"), systemImage: "figure.strengthtraining.functional")
                ])
            ),
            OnboardingQuestion(
                id: "pregnant", title: T("q.pregnant.title"), subtitle: T("q.pregnant.sub"),
                kind: .choice([
                    OnboardingOption("no", title: T("q.pregnant.no")),
                    OnboardingOption("yes", title: T("q.pregnant.yes")),
                    OnboardingOption("skip", title: T("q.pregnant.skip"))
                ]),
                isVisible: { $0["sex"] != "male" }
            ),
            OnboardingQuestion(
                id: "supplements", title: T("q.supp.title"), subtitle: T("q.supp.sub"),
                kind: .multiChoice([
                    OnboardingOption("b12", title: T("sup.b12"), subtitle: T("q.supp.b12.sub"), systemImage: "pills.fill"),
                    OnboardingOption("iodine", title: T("sup.iodine"), subtitle: T("q.supp.iodine.sub"), systemImage: "capsule.fill"),
                    OnboardingOption("algae", title: T("sup.algae"), subtitle: T("q.supp.algae.sub"), systemImage: "drop.circle.fill"),
                    OnboardingOption("none", title: T("q.supp.none"), systemImage: "xmark.circle")
                ])
            ),
            OnboardingQuestion(
                id: "b12Rhythm", title: T("q.b12rhythm.title"), subtitle: T("q.b12rhythm.sub"),
                kind: .choice([
                    OnboardingOption("daily", title: T("q.b12rhythm.daily"), systemImage: "sun.max.fill"),
                    OnboardingOption("weekly", title: T("q.b12rhythm.weekly"), systemImage: "calendar")
                ]),
                isVisible: { $0.list("supplements").contains("b12") }
            ),
            OnboardingQuestion(
                id: "habits", title: T("q.habits.title"), subtitle: T("q.habits.sub"),
                kind: .multiChoice([
                    OnboardingOption("iodsalt", title: T("q.habits.iodsalt"), subtitle: T("q.habits.iodsalt.sub"), systemImage: "sparkles"),
                    OnboardingOption("drink", title: T("q.habits.drink"), subtitle: T("q.habits.drink.sub"), systemImage: "cup.and.saucer.fill"),
                    OnboardingOption("linseed", title: T("q.habits.linseed"), subtitle: T("q.habits.linseed.sub"), systemImage: "drop.fill"),
                    OnboardingOption("none", title: T("q.habits.none"), systemImage: "xmark.circle")
                ])
            ),
            OnboardingQuestion(
                id: "shopDay", title: T("q.shop.title"), subtitle: T("q.shop.sub"),
                kind: .choice([
                    OnboardingOption("6", title: T("q.shop.fri"), systemImage: "cart"),
                    OnboardingOption("7", title: T("q.shop.sat"), systemImage: "cart.fill"),
                    OnboardingOption("2", title: T("q.shop.mon"), systemImage: "cart"),
                    OnboardingOption("0", title: T("q.shop.varies"), systemImage: "shuffle")
                ])
            ),
            OnboardingQuestion(
                id: "ready", title: T("q.ready.title"), subtitle: T("q.ready.sub"),
                kind: .info(systemImage: "circle.grid.3x3.fill", bullets: [T("q.ready.b1"), T("q.ready.b2"), T("q.ready.b3")])
            )
        ]
    }
}
