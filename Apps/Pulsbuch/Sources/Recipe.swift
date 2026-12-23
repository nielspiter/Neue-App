import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Pulsbuch ist ein reines Tagebuch: keine Foto-Auswertung, keine KI, nichts verlässt das iPhone.
enum AppRecipe {
    static let appID = "pulsbuch"

    /// Projektstandard Design 23:25, Akzent „Himbeere“ (Abstimmung mit Astra Runde 3, `entwuerfe/abstimmung.md`): gilt für die
    /// Kern-Bausteine (Fragebogen, Bezahlseite, Abzeichen). Die eigenen Bildschirme nutzen `Praxis` in `Views/Style.swift`.
    /// Aufbau-Variante (SOLL.md Nr. 10): dock · segments · rows · links · planThenMain · calm · calm · rounded · stepper ·
    /// filled · block, gradient · grouped · rounded, semibold.
    static let theme: Theme = {
        var theme = Theme(
            accent: Color(uiColor: UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(red: 0xFF / 255, green: 0x6B / 255, blue: 0x9B / 255, alpha: 1)
                    : UIColor(red: 0xC2 / 255, green: 0x25 / 255, blue: 0x5C / 255, alpha: 1)
            }),
            accentSecondary: Color(hex: 0xA11D4C),
            onAccent: .white,
            fontDesign: .default,
            cornerRadius: 20,
            scanSymbol: "plus",
            surface: .outlined,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .grouped,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .dock,
                onboardingProgress: .segments,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .rounded,
                roadmap: .stepper
            )
        )
        theme.system = .premium
        return theme
    }()

    /// Frühere Honig-Farbe; heute = Hauptknopf-Farbe des Projektstandards (Himbeere), damit alte Stellen mitziehen.
    static var apricot: Color { Praxis.action }
    static var apricotDeep: Color { Praxis.action }

    static let config = AppConfig(
        id: appID,
        displayName: "TensiNote",
        theme: theme,
        // Keine Foto-Auswertungen: kein Zähler, eintragen ist immer gratis.
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "pulsbuch.premium.yearly",
            monthlyID: "pulsbuch.premium.monthly",
            // Bewusst kein Wochenabo (Messlatte Nr. 23).
            weeklyID: nil,
            trialDays: 7,
            sampleYearlyPrice: 39.99,
            sampleMonthlyPrice: 6.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/pulsbuch/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/pulsbuch/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: true,
        texts: [
            "paywall.calm.cancel": T("paywall.cancel")
        ]
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "plus.circle", text: T("paywall.b.entry"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "doc.text", text: T("paywall.b.report"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "chart.xyaxis.line", text: T("paywall.b.long"), premiumValue: "✓"),
            PaywallBenefit(systemImage: "sun.and.horizon", text: T("paywall.b.pattern"), premiumValue: "✓"),
            PaywallBenefit(systemImage: "person.2", text: T("paywall.b.people"), premiumValue: "✓")
        ],
        symbol: "heart.text.square",
        freeNote: T("paywall.free")
    )

    static let badges: [Badge] = [
        Badge(id: "first", title: T("badge.first"), detail: T("badge.first.d"), systemImage: "heart.fill"),
        Badge(id: "week", title: T("badge.week"), detail: T("badge.week.d"), systemImage: "calendar"),
        Badge(id: "report", title: T("badge.report"), detail: T("badge.report.d"), systemImage: "doc.text.fill")
    ]

    /// Fragebogen kurz: Begrüßung mit Hinweis, wann gemessen wird (Erinnerungen), Zielbereich vom Arzt.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "heart.text.square", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3"), T("q.welcome.b4")])
            ),
            OnboardingQuestion(
                id: "times", title: T("q.times.title"), subtitle: T("q.times.sub"),
                kind: .choice([
                    OnboardingOption("both", title: T("q.times.both"), systemImage: "sun.and.horizon"),
                    OnboardingOption("morning", title: T("q.times.morning"), systemImage: "sunrise"),
                    OnboardingOption("evening", title: T("q.times.evening"), systemImage: "moon"),
                    OnboardingOption("none", title: T("q.times.none"), systemImage: "bell.slash")
                ])
            ),
            OnboardingQuestion(
                id: "target", title: T("q.target.title"), subtitle: T("q.target.sub"),
                kind: .choice([
                    OnboardingOption("135_85", title: T("target.below", "135/85"), subtitle: T("q.target.home")),
                    OnboardingOption("130_80", title: T("target.below", "130/80")),
                    OnboardingOption("140_90", title: T("target.below", "140/90")),
                    OnboardingOption("unknown", title: T("q.target.unknown"), subtitle: T("q.target.unknown.sub"))
                ])
            )
        ]
    }

    /// Antworten des Fragebogens übernehmen: Zielbereich und Erinnerungszeiten.
    static func apply(_ answers: OnboardingAnswers) {
        let target: TargetRange?
        switch answers.values["target"] {
        case "135_85": target = TargetRange(systolicBelow: 135, diastolicBelow: 85)
        case "130_80": target = TargetRange(systolicBelow: 130, diastolicBelow: 80)
        case "140_90": target = TargetRange(systolicBelow: 140, diastolicBelow: 90)
        default: target = nil
        }
        TargetRange.save(target)
        var plan = ReminderPlan.load()
        switch answers.values["times"] {
        case "morning": plan.morningOn = true; plan.eveningOn = false
        case "evening": plan.morningOn = false; plan.eveningOn = true
        case "none": plan.morningOn = false; plan.eveningOn = false
        default: plan.morningOn = true; plan.eveningOn = true
        }
        plan.save()
    }
}
