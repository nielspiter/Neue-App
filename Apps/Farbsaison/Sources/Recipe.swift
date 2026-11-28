import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "colortype"

    /// Pflaume und Pfirsich: von kühl zu warm, wie die Farbtypen selbst.
    static let theme = Theme(
        accent: Color(hex: 0x7A2E6E),
        accentSecondary: Color(hex: 0xF29E7A),
        onAccent: .white,
        fontDesign: .default,
        cornerRadius: 18,
        scanSymbol: "paintpalette.fill",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .gradient,
        backdrop: .plain,
        headingWeight: .bold,
        layout: LayoutVariants(
            shell: .dock,
            onboardingProgress: .bar,
            onboardingOptions: .tiles,
            onboardingCentered: false,
            entry: .planThenPaywall,
            paywall: .spotlight,
            discovery: .checklist,
            captureFrame: .rounded,
            roadmap: .stepper
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Farbsaison",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "farbsaison.premium.yearly",
            monthlyID: "farbsaison.premium.monthly",
            weeklyID: "farbsaison.premium.weekly",
            trialDays: 3
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/farbsaison/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/farbsaison/support.html")
        ),
        // Gesichtsfoto: erst ab 16 Jahren.
        minimumAge: 16,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "camera.metering.center.weighted", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "swatchpalette.fill", text: T("paywall.b.palette"), freeValue: "✓"),
            PaywallBenefit(systemImage: "bag.fill", text: T("paywall.b.shop"), freeValue: "✓"),
            PaywallBenefit(systemImage: "paintbrush.pointed.fill", text: T("paywall.b.look"), freeValue: "✓")
        ],
        symbol: "paintpalette.fill"
    )

    /// Selfie: Farbtyp bestimmen.
    static func faceScan(answers: OnboardingAnswers) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.face.title"),
            tips: [T("scan.face.tip.1"), T("scan.face.tip.2"), T("scan.face.tip.3")],
            analyzingSteps: [T("scan.face.step.1"), T("scan.face.step.2"), T("scan.face.step.3"), T("scan.face.step.4")],
            extraShots: [ExtraShot(title: T("scan.face.extra"), hint: T("scan.face.extra.hint"))],
            context: {
                var context = ["mode": "face", "shots": "selfie, then optional inner wrist"]
                let hints = SelfHints(answers: answers)
                if hints.hasAny { context["hints"] = hints.promptValue }
                return context
            }
        )
    }

    /// Kleidungsstück prüfen (Anprobe, auch im Laden).
    static func garmentScan(type: SeasonType) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.garment.title"),
            tips: [T("scan.garment.tip.1"), T("scan.garment.tip.2"), T("scan.garment.tip.3")],
            analyzingSteps: [T("scan.garment.step.1"), T("scan.garment.step.2"), T("scan.garment.step.3")],
            context: { ["mode": "garment", "color_type": type.rawValue, "palette": type.paletteContext] }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_reading", title: T("badge.first_reading"), detail: T("badge.first_reading.d"), systemImage: "paintpalette.fill"),
        Badge(id: "shared", title: T("badge.shared"), detail: T("badge.shared.d"), systemImage: "square.and.arrow.up.fill"),
        Badge(id: "first_check", title: T("badge.first_check"), detail: T("badge.first_check.d"), systemImage: "tshirt.fill"),
        Badge(id: "checks_10", title: T("badge.checks_10"), detail: T("badge.checks_10.d"), systemImage: "bag.fill"),
        Badge(id: "finds_5", title: T("badge.finds_5"), detail: T("badge.finds_5.d"), systemImage: "heart.fill"),
        Badge(id: "avoided_3", title: T("badge.avoided_3"), detail: T("badge.avoided_3.d"), systemImage: "hand.raised.fill"),
        Badge(id: "wardrobe_5", title: T("badge.wardrobe_5"), detail: T("badge.wardrobe_5.d"), systemImage: "hanger")
    ]

    /// Fragebogen: nur Angaben, die die Bestimmung wirklich verbessern (Naturhaarfarbe, Augen, Adern, Sonne, Schmuck).
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "paintpalette.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(id: "birth", title: T("q.birth.title"), subtitle: T("q.birth.sub"), kind: .birthYear),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"), subtitle: T("q.goal.sub"),
                kind: .multiChoice([
                    OnboardingOption("shopping", title: T("goal.shopping"), systemImage: "bag.fill"),
                    OnboardingOption("wardrobe", title: T("goal.wardrobe"), systemImage: "hanger"),
                    OnboardingOption("makeup", title: T("goal.makeup"), systemImage: "paintbrush.pointed.fill"),
                    OnboardingOption("hair", title: T("goal.hair"), systemImage: "scissors")
                ])
            ),
            OnboardingQuestion(
                id: "hair", title: T("q.hair.title"), subtitle: T("q.hair.sub"),
                kind: .choice(HairHint.allCases.map { OnboardingOption($0.rawValue, title: $0.title, systemImage: "circle.fill") })
            ),
            OnboardingQuestion(
                id: "eyes", title: T("q.eyes.title"), subtitle: T("q.eyes.sub"),
                kind: .choice(EyeHint.allCases.map { OnboardingOption($0.rawValue, title: $0.title, systemImage: "eye.fill") })
            ),
            OnboardingQuestion(
                id: "veins", title: T("q.veins.title"), subtitle: T("q.veins.sub"),
                kind: .choice(VeinHint.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title, subtitle: T("veins.\($0.rawValue).sub"), systemImage: "hand.raised.fill")
                })
            ),
            OnboardingQuestion(
                id: "sun", title: T("q.sun.title"), subtitle: T("q.sun.sub"),
                kind: .choice(SunHint.allCases.map { OnboardingOption($0.rawValue, title: $0.title, systemImage: "sun.max.fill") })
            ),
            OnboardingQuestion(
                id: "jewelry", title: T("q.jewelry.title"), subtitle: T("q.jewelry.sub"),
                kind: .choice(JewelryHint.allCases.map { OnboardingOption($0.rawValue, title: $0.title, systemImage: "sparkle") })
            )
        ]
    }
}
