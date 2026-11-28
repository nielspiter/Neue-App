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
            entry: .planThenMain,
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
        // Kein Wochenabo (Messlatte A4): Jahr und Monat.
        subscriptions: SubscriptionConfig(
            yearlyID: "farbsaison.premium.yearly",
            monthlyID: "farbsaison.premium.monthly",
            weeklyID: nil,
            trialDays: 7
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

    /// Ehrlich: Typ, Palette, Tücher-Probe und Verlauf bleiben ohne Abo; das Abo bringt weitere Selfies.
    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "camera.metering.center.weighted", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "swatchpalette.fill", text: T("paywall.b.palette"), freeValue: "✓"),
            PaywallBenefit(systemImage: "person.crop.square.filled.and.at.rectangle", text: T("paywall.b.drape"), freeValue: "✓"),
            PaywallBenefit(systemImage: "checkmark.seal.fill", text: T("paywall.b.confirm"), freeValue: "✓")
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
            startsWithFrontCamera: true,
            context: {
                var context = ["shots": "selfie, then optional inner wrist"]
                let hints = SelfHints(answers: answers)
                if hints.hasAny { context["hints"] = hints.promptValue }
                return context
            }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_reading", title: T("badge.first_reading"), detail: T("badge.first_reading.d"), systemImage: "paintpalette.fill"),
        Badge(id: "confirmed", title: T("badge.confirmed"), detail: T("badge.confirmed.d"), systemImage: "checkmark.seal.fill"),
        Badge(id: "steady", title: T("badge.steady"), detail: T("badge.steady.d"), systemImage: "lock.fill"),
        Badge(id: "drape", title: T("badge.drape"), detail: T("badge.drape.d"), systemImage: "person.crop.square.filled.and.at.rectangle"),
        Badge(id: "neighbour", title: T("badge.neighbour"), detail: T("badge.neighbour.d"), systemImage: "arrow.left.arrow.right"),
        Badge(id: "shared", title: T("badge.shared"), detail: T("badge.shared.d"), systemImage: "square.and.arrow.up.fill")
    ]

    /// Fragebogen: nur Angaben, die das Ergebnis ändern (Naturhaarfarbe, gefärbt, Bräune, Adern).
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "paintpalette.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(id: "birth", title: T("q.birth.title"), subtitle: T("q.birth.sub"), kind: .birthYear),
            OnboardingQuestion(
                id: "hair", title: T("q.hair.title"), subtitle: T("q.hair.sub"),
                kind: .choice(HairHint.allCases.map { OnboardingOption($0.rawValue, title: $0.title, systemImage: "circle.fill") })
            ),
            OnboardingQuestion(
                id: "dyed", title: T("q.dyed.title"), subtitle: T("q.dyed.sub"),
                kind: .choice(DyedHint.allCases.map { OnboardingOption($0.rawValue, title: $0.title, systemImage: $0 == .dyed ? "paintbrush.fill" : "leaf.fill") })
            ),
            OnboardingQuestion(
                id: "sun", title: T("q.sun.title"), subtitle: T("q.sun.sub"),
                kind: .choice(SunHint.allCases.map { OnboardingOption($0.rawValue, title: $0.title, systemImage: "sun.max.fill") })
            ),
            OnboardingQuestion(
                id: "veins", title: T("q.veins.title"), subtitle: T("q.veins.sub"),
                kind: .choice(VeinHint.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title, subtitle: T("veins.\($0.rawValue).sub"), systemImage: "hand.raised.fill")
                })
            )
        ]
    }
}
