import SwiftUI
import UIKit
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum Recipe {
    static let appID = "keto"

    /// Aubergine auf Weiß. Eine Akzentfarbe, keine Ampelfarben (siehe LEITBILD.md).
    static let theme = Theme(
        accent: Color(hex: 0x5B2350),
        accentSecondary: Color(hex: 0x73346A),
        // Der Kern hellt den Akzent im Dunkeln auf; dort trägt er dunkle Schrift.
        onAccent: Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(Color(hex: 0x17131A)) : .white }),
        fontDesign: .default,
        cornerRadius: 16,
        scanSymbol: "camera",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .quiet,
            onboardingProgress: .segments,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .calm,
            discovery: .calm,
            captureFrame: .corners,
            roadmap: .timeline,
            consent: .hairline,
            profile: .list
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
        showsMedicalDisclaimer: true
    )

    /// Texte für den Kern. Gezeigt wird die eigene Bezahlseite (`KetoPaywall`).
    static let paywall = PaywallContent(
        headline: T("paywall.title"),
        subheadline: T("paywall.free"),
        benefits: [PaywallBenefit(systemImage: "camera", text: T("paywall.what"))],
        symbol: "camera"
    )

    static func scanConfig(remainingNetCarbs: Double, plan: KetoPlan?, mealText: String? = nil,
                           onStart: @escaping () -> Void = {}) -> ScanFlowConfig {
        ScanFlowConfig(
            title: mealText == nil ? T("scan.title") : T("describe.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: mealText == nil ? T("scan.describe") : nil,
            checksPhotoQuality: mealText == nil,
            context: {
                onStart()
                var context: [String: String] = [:]
                // Ohne Grenze (Schwangerschaft, Stillzeit) gehen weder Rest noch Stil mit.
                if plan == nil || plan?.limit != nil {
                    context["remaining_net_carbs"] = String(Int(max(remainingNetCarbs, 0).rounded()))
                    switch plan?.style {
                    case .strict: context["style"] = "strict"
                    case .lowcarb: context["style"] = "lowcarb"
                    default: context["style"] = "keto"
                    }
                }
                let avoid = AvoidFilter.request(OnboardingStore.load().list("avoid"))
                if !avoid.isEmpty { context["avoid"] = avoid }
                if let mealText { context["meal_text"] = String(mealText.prefix(280)) }
                return context
            }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_scan", title: T("badge.first_scan"), detail: T("badge.first_scan.d"), systemImage: "camera"),
        Badge(id: "first_swap", title: T("badge.first_swap"), detail: T("badge.first_swap.d"), systemImage: "arrow.triangle.swap"),
        Badge(id: "green_day", title: T("badge.green_day"), detail: T("badge.green_day.d"), systemImage: "checkmark"),
        Badge(id: "green_3", title: T("badge.green_3"), detail: T("badge.green_3.d"), systemImage: "3.circle"),
        Badge(id: "green_7", title: T("badge.green_7"), detail: T("badge.green_7.d"), systemImage: "7.circle"),
        Badge(id: "green_30", title: T("badge.green_30"), detail: T("badge.green_30.d"), systemImage: "30.circle"),
        Badge(id: "meals_25", title: T("badge.meals_25"), detail: T("badge.meals_25.d"), systemImage: "fork.knife"),
        Badge(id: "saved_100", title: T("badge.saved_100"), detail: T("badge.saved_100.d"), systemImage: "scalemass"),
        Badge(id: "week_full", title: T("badge.week_full"), detail: T("badge.week_full.d"), systemImage: "calendar.badge.checkmark")
    ]

    private static func yesNoUnsure(_ id: String) -> OnboardingQuestion {
        OnboardingQuestion(
            id: id, title: T("q.\(id).title"), subtitle: T("q.\(id).sub"),
            kind: .choice([
                OnboardingOption("no", title: T("q.meds.no")),
                OnboardingOption("yes", title: T("q.meds.yes")),
                OnboardingOption("unsure", title: T("q.meds.unsure"))
            ])
        )
    }

    /// Die ersten zwei Fragen, Größe der Dose (`style`) und Ziel (`goal`), stellt die App auf eigenen Seiten (`BoxSizeView`, `GoalView`).
    /// Sie stehen auch hier, damit der Balken durchzählt und „Zurück“ von der dritten Frage aus geht.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "style", title: T("q.style.title"),
                kind: .choice(KetoPlan.Style.allCases.map {
                    OnboardingOption($0.rawValue, title: T("q.style.\($0.rawValue)"), subtitle: T("q.style.\($0.rawValue).sub"))
                })
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"),
                kind: .choice(KetoPlan.Goal.offered.map { OnboardingOption($0.rawValue, title: T("q.goal.\($0.rawValue)")) })
            ),
            OnboardingQuestion(
                id: "avoid", title: T("q.avoid.title"), subtitle: T("q.avoid.sub"),
                kind: .multiChoice(AvoidFilter.options.map { OnboardingOption($0, title: T("q.avoid.\($0)")) })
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
                    OnboardingOption("low", title: T("q.activity.low"), subtitle: T("q.activity.low.sub")),
                    OnboardingOption("medium", title: T("q.activity.medium"), subtitle: T("q.activity.medium.sub")),
                    OnboardingOption("high", title: T("q.activity.high"), subtitle: T("q.activity.high.sub"))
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
            yesNoUnsure("sglt2"),
            yesNoUnsure("kidney"),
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
                kind: .info(systemImage: "camera", bullets: [T("q.ready.b1"), T("q.ready.b2"), T("q.ready.b3")])
            )
        ]
    }
}
