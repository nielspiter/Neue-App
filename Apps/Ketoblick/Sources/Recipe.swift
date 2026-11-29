import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum Recipe {
    static let appID = "keto"

    /// Kakao und Butter: warme, eigene Farbwelt (die Ampel-Farben bleiben davon klar getrennt).
    static let theme = Theme(
        accent: Color(hex: 0x8A4B2A),
        accentSecondary: Color(hex: 0xE0A33A),
        onAccent: .white,
        fontDesign: .default,
        cornerRadius: 20,
        scanSymbol: "viewfinder",
        surface: .filled,
        buttonShape: .capsule,
        buttonFill: .gradient,
        backdrop: .tinted,
        headingWeight: .heavy,
        layout: LayoutVariants(
            shell: .dock,
            onboardingProgress: .segments,
            onboardingOptions: .rows,
            onboardingCentered: true,
            entry: .planThenMain,
            paywall: .timeline,
            discovery: .checklist,
            captureFrame: .corners,
            roadmap: .stepper
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Ketoblick",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "ketoblick.premium.yearly",
            monthlyID: "ketoblick.premium.monthly",
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/ketoblick/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/ketoblick/support.html")
        ),
        minimumAge: 18,
        showsEatingDisorderHelp: true,
        showsMedicalDisclaimer: true,
        // Eigener Wortlaut für den Preis unter der letzten Frage: nennt die 7 Gratis-Tage des Abos.
        texts: ["onboarding.price": T("onboarding.price.own")]
    )

    static func paywall(plan: KetoPlan?) -> PaywallContent {
        let headline = plan.map { T("paywall.headline.plan", $0.netCarbBudget.whole) } ?? T("paywall.headline")
        return PaywallContent(
            headline: headline,
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "camera.viewfinder", text: T("paywall.b.scans")),
                PaywallBenefit(systemImage: "arrow.triangle.swap", text: T("paywall.b.swaps")),
                PaywallBenefit(systemImage: "text.bubble", text: T("paywall.b.describe")),
                PaywallBenefit(systemImage: "magnifyingglass", text: T("paywall.b.hidden"))
            ],
            symbol: "leaf.circle.fill"
        )
    }

    static func scanConfig(remainingNetCarbs: Double, plan: KetoPlan?, mealText: String? = nil) -> ScanFlowConfig {
        ScanFlowConfig(
            title: mealText == nil ? T("scan.title") : T("describe.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: mealText == nil ? T("scan.describe") : nil,
            checksPhotoQuality: mealText == nil,
            context: {
                var context = ["remaining_net_carbs": String(Int(max(remainingNetCarbs, 0).rounded()))]
                switch plan?.style {
                case .strict: context["style"] = "strict"
                case .lowcarb: context["style"] = "lowcarb"
                default: context["style"] = "keto"
                }
                let avoid = OnboardingStore.load().list("avoid").filter { $0 != "none" }
                if !avoid.isEmpty { context["avoid"] = avoid.joined(separator: ", ") }
                if let mealText { context["meal_text"] = String(mealText.prefix(280)) }
                return context
            }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_scan", title: T("badge.first_scan"), detail: T("badge.first_scan.d"), systemImage: "viewfinder"),
        Badge(id: "first_swap", title: T("badge.first_swap"), detail: T("badge.first_swap.d"), systemImage: "arrow.triangle.swap"),
        Badge(id: "green_day", title: T("badge.green_day"), detail: T("badge.green_day.d"), systemImage: "circle.fill"),
        Badge(id: "green_3", title: T("badge.green_3"), detail: T("badge.green_3.d"), systemImage: "flame.fill"),
        Badge(id: "green_7", title: T("badge.green_7"), detail: T("badge.green_7.d"), systemImage: "flame.circle.fill"),
        Badge(id: "green_30", title: T("badge.green_30"), detail: T("badge.green_30.d"), systemImage: "crown.fill"),
        Badge(id: "meals_25", title: T("badge.meals_25"), detail: T("badge.meals_25.d"), systemImage: "fork.knife"),
        Badge(id: "saved_100", title: T("badge.saved_100"), detail: T("badge.saved_100.d"), systemImage: "leaf.fill"),
        Badge(id: "week_full", title: T("badge.week_full"), detail: T("badge.week_full.d"), systemImage: "calendar.badge.checkmark")
    ]

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "viewfinder.circle.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"),
                kind: .choice([
                    OnboardingOption("lose", title: T("q.goal.lose"), systemImage: "arrow.down.right"),
                    OnboardingOption("energy", title: T("q.goal.energy"), systemImage: "bolt.fill"),
                    OnboardingOption("bloodSugar", title: T("q.goal.bloodSugar"), systemImage: "waveform.path.ecg"),
                    OnboardingOption("explore", title: T("q.goal.explore"), systemImage: "sparkles")
                ])
            ),
            OnboardingQuestion(
                id: "style", title: T("q.style.title"), subtitle: T("q.style.sub"),
                kind: .choice([
                    OnboardingOption("strict", title: T("q.style.strict"), subtitle: T("q.style.strict.sub")),
                    OnboardingOption("standard", title: T("q.style.standard"), subtitle: T("q.style.standard.sub")),
                    OnboardingOption("moderate", title: T("q.style.moderate"), subtitle: T("q.style.moderate.sub")),
                    OnboardingOption("lowcarb", title: T("q.style.lowcarb"), subtitle: T("q.style.lowcarb.sub"))
                ])
            ),
            OnboardingQuestion(
                id: "avoid", title: T("q.avoid.title"), subtitle: T("q.avoid.sub"),
                kind: .multiChoice([
                    OnboardingOption("none", title: T("q.avoid.none")),
                    OnboardingOption("pork", title: T("q.avoid.pork")),
                    OnboardingOption("dairy", title: T("q.avoid.dairy")),
                    OnboardingOption("nuts", title: T("q.avoid.nuts")),
                    OnboardingOption("fish", title: T("q.avoid.fish")),
                    OnboardingOption("eggs", title: T("q.avoid.eggs"))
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
                id: "height", title: T("q.height.title"),
                kind: .number(unit: "cm", range: 140...215, step: 1, defaultValue: { answers in
                    answers["sex"] == "female" ? 166 : answers["sex"] == "male" ? 180 : 172
                })
            ),
            OnboardingQuestion(
                id: "weight", title: T("q.weight.title"), subtitle: T("q.weight.sub"),
                kind: .number(unit: "kg", range: 40...220, step: 0.5, defaultValue: { answers in
                    answers["sex"] == "female" ? 70 : 85
                })
            ),
            OnboardingQuestion(
                id: "activity", title: T("q.activity.title"),
                kind: .choice([
                    OnboardingOption("low", title: T("q.activity.low"), subtitle: T("q.activity.low.sub"), systemImage: "chair.lounge.fill"),
                    OnboardingOption("medium", title: T("q.activity.medium"), subtitle: T("q.activity.medium.sub"), systemImage: "figure.walk"),
                    OnboardingOption("high", title: T("q.activity.high"), subtitle: T("q.activity.high.sub"), systemImage: "figure.run")
                ])
            ),
            OnboardingQuestion(
                id: "meds", title: T("q.meds.title"), subtitle: T("q.meds.sub"),
                kind: .choice([
                    OnboardingOption("no", title: T("q.meds.no")),
                    OnboardingOption("yes", title: T("q.meds.yes")),
                    OnboardingOption("unsure", title: T("q.meds.unsure"))
                ])
            ),
            OnboardingQuestion(
                id: "pregnant", title: T("q.pregnant.title"),
                kind: .choice([
                    OnboardingOption("no", title: T("q.pregnant.no")),
                    OnboardingOption("yes", title: T("q.pregnant.yes"))
                ]),
                isVisible: { $0["sex"] != "male" }
            ),
            OnboardingQuestion(
                id: "edHistory", title: T("q.ed.title"), subtitle: T("q.ed.sub"),
                kind: .choice([
                    OnboardingOption("no", title: T("q.ed.no")),
                    OnboardingOption("yes", title: T("q.ed.yes")),
                    OnboardingOption("skip", title: T("q.ed.skip"))
                ])
            ),
            OnboardingQuestion(
                id: "ready", title: T("q.ready.title"), subtitle: T("q.ready.sub"),
                kind: .info(systemImage: "light.beacon.max.fill", bullets: [T("q.ready.b1"), T("q.ready.b2"), T("q.ready.b3")])
            )
        ]
    }
}
