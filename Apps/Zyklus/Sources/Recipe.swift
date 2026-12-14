import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Zyklusbuch ist ein reines Tagebuch: keine Fotos, keine KI, kein Server, kein Konto. Nichts verlässt das iPhone,
/// außer die Nutzerin teilt den Bericht selbst.
enum AppRecipe {
    static let appID = "zyklus"

    /// Farbwelt „Gesamtbild-A1“ (Entwurfsseite Platz 1): Leinen, Pflaume, Granat für die Periode, Salbei für fruchtbare Tage.
    /// Bewusst weit weg vom Rosa des Leitbilds.
    /// Aufbau-Variante (SOLL.md Nr. 11): floating · counter · tiles · mittig · planThenMain · calm · calm · none · cards ·
    /// outlined · capsule, solid · tinted · default, semibold.
    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.garnet,
            accentSecondary: Palette.plum,
            onAccent: .white,
            fontDesign: .default,
            cornerRadius: 18,
            scanSymbol: "plus",
            surface: .outlined,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .tinted,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .floating,
                onboardingProgress: .counter,
                onboardingOptions: .tiles,
                onboardingCentered: true,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .none,
                roadmap: .cards
            )
        )
        theme.system = .premium
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Zyklusbuch",
        theme: theme,
        // Keine Foto-Auswertungen: eintragen ist immer gratis.
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "zyklus.premium.yearly",
            monthlyID: "zyklus.premium.monthly",
            // Bewusst kein Wochenabo (Messlatte Nr. 23).
            weeklyID: nil,
            trialDays: 7,
            sampleYearlyPrice: 35.99,
            sampleMonthlyPrice: 6.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/zyklus/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/zyklus/support.html")
        ),
        minimumAge: 16,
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
            PaywallBenefit(systemImage: "drop", text: T("paywall.b.log"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "calendar", text: T("paywall.b.forecast"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "doc.text", text: T("paywall.b.report3"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "chart.bar", text: T("paywall.b.patterns"), premiumValue: "✓"),
            PaywallBenefit(systemImage: "thermometer.medium", text: T("paywall.b.fertility"), premiumValue: "✓"),
            PaywallBenefit(systemImage: "doc.richtext", text: T("paywall.b.reportAll"), premiumValue: "✓")
        ],
        symbol: "calendar.circle",
        freeNote: T("paywall.free")
    )

    static let badges: [Badge] = [
        Badge(id: "first", title: T("badge.first"), detail: T("badge.first.d"), systemImage: "drop.fill"),
        Badge(id: "cycle", title: T("badge.cycle"), detail: T("badge.cycle.d"), systemImage: "arrow.triangle.2.circlepath"),
        Badge(id: "report", title: T("badge.report"), detail: T("badge.report.d"), systemImage: "doc.text.fill")
    ]

    /// Fragebogen: Begrüßung mit Grenzen, Ziel, übliche Längen, Geburtsjahr (ab 16).
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "calendar.circle", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3"), T("q.welcome.b4")])
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"), subtitle: T("q.goal.sub"),
                kind: .choice([
                    OnboardingOption("track", title: T("q.goal.track"), subtitle: T("q.goal.track.sub"), systemImage: "calendar"),
                    OnboardingOption("conceive", title: T("q.goal.conceive"), subtitle: T("q.goal.conceive.sub"), systemImage: "leaf")
                ])
            ),
            OnboardingQuestion(
                id: "cycle", title: T("q.cycle.title"), subtitle: T("q.cycle.sub"),
                kind: .number(unit: T("unit.days"), range: 21...45, step: 1, defaultValue: { _ in 28 }),
                isSkippable: true
            ),
            OnboardingQuestion(
                id: "period", title: T("q.period.title"), subtitle: T("q.period.sub"),
                kind: .number(unit: T("unit.days"), range: 2...10, step: 1, defaultValue: { _ in 5 }),
                isSkippable: true
            ),
            OnboardingQuestion(id: "birthYear", title: T("q.birth.title"), subtitle: T("q.birth.sub"), kind: .birthYear)
        ]
    }

    /// Antworten übernehmen: Ziel und übliche Längen (bis echte Zyklen eingetragen sind).
    static func apply(_ answers: OnboardingAnswers) {
        var s = CycleSettings.load()
        s.goal = answers["goal"] == "conceive" ? .conceive : .track
        if let c = answers.int("cycle") { s.usualCycle = min(45, max(21, c)) }
        if let p = answers.int("period") { s.usualPeriod = min(10, max(2, p)) }
        s.save()
    }
}

/// Farben je Ansicht (hell, dunkel) getrennt gewählt (Handbuch Schritt 6). Textfarben mit mindestens 4,5:1.
enum Palette {
    static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    /// Granat: Periode und Hauptknöpfe.
    static let garnet = dyn(0xA33A4A, 0xE88F9B)
    static let garnetSoft = dyn(0xF4E1E3, 0x3E2530)
    /// Salbei: fruchtbare Tage (immer „geschätzt“). Als Text die dunklere Stufe.
    static let sage = dyn(0x3E8A80, 0x6FC2B6)
    static let sageText = dyn(0x2F6E66, 0x8FD3C8)
    static let sageSoft = dyn(0xDDEFEC, 0x1F3A3E)
    /// Pflaume: Schrift-Akzent, heute-Markierung.
    static let plum = dyn(0x2B2233, 0xEFE9F2)
    static let plumSoft = dyn(0xEFE8E1, 0x2A2330)
    /// Ruhige Tage im Ring.
    static let quiet = dyn(0xE6DED6, 0x3A3240)
}
