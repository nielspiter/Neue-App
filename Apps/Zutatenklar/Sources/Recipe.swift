import SwiftUI
import UIKit
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "halal"

    /// Tintenblau und Bernstein, Schrift mit Serifen: ruhig und sachlich wie ein Nachschlagewerk,
    /// ohne religiöse Symbole oder Klischee-Farben (für alle vier Profile gleich neutral).
    /// Tintenblau; in der dunklen Ansicht heller, damit Knöpfe und Links auf Schwarz lesbar bleiben
    /// (Gegenprüfung 3.0: "Schließen", "Ins Regal", "Ich weiß mehr" waren dunkelblau auf Schwarz).
    static let ink = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0x7E / 255, green: 0x9E / 255, blue: 0xCF / 255, alpha: 1)
            : UIColor(red: 0x24 / 255, green: 0x3B / 255, blue: 0x5A / 255, alpha: 1)
    })

    /// Strenge Gestaltung des Leitfadens (`system = .premium`, Fassung 2): eine einfarbige Haupttaste je Ansicht, neutrale
    /// Nebentasten, gefüllte Karten ohne Schatten, drei Radien (16, 12, 8), SF-Systemschrift (Design-Maßstab des Inhabers).
    /// Eigener Akzent bleibt Tintenblau mit Bernstein.
    static let theme: Theme = {
        var theme = baseTheme
        theme.system = .premium
        return theme
    }()

    private static let baseTheme = Theme(
        accent: ink,
        accentSecondary: .zkDynamic(light: 0x8F5D00, dark: 0xE8A93A),  // Bernstein, als Text lesbar (Nr. 27)
        onAccent: .zkDynamic(light: 0xFFFFFF, dark: 0x10233D),  // dunkle Schrift auf hellem Tintenblau im Dunkeln (Nr. 27)
        fontDesign: .default,
        cornerRadius: 16,
        scanSymbol: "text.viewfinder",
        surface: .filled,
        buttonShape: .rounded,
        buttonFill: .solid,  // Leitfaden Fassung 2: keine Verläufe
        backdrop: .grouped,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .classic,
            onboardingProgress: .segments,
            onboardingOptions: .tiles,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .timeline,
            discovery: .checklist,
            captureFrame: .none,
            roadmap: .stepper
        )
    )

    /// Keine Gratis-Foto-Prüfungen außerhalb des Tests (Regel des Inhabers, `CheckGate`). Großzügig bleibt die App über
    /// die freien Wege: Lexikon, Regal, Einkaufsliste, Herstellerfrage, Text berichtigen.
    static let freeScans = 0
    static let trialDays = 7

    static let config = AppConfig(
        id: appID,
        displayName: "Zutatenklar",
        theme: theme,
        freeScans: freeScans,
        // Bewusst kein Wochenabo (Messlatte A4).
        subscriptions: SubscriptionConfig(
            yearlyID: "zutatenklar.premium.yearly",
            monthlyID: "zutatenklar.premium.monthly",
            weeklyID: nil,
            trialDays: trialDays,
            sampleYearlyPrice: 19.99,
            sampleMonthlyPrice: 2.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/zutatenklar/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/zutatenklar/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub", trialDays, CheckGate.dailyCap),
        benefits: [
            PaywallBenefit(systemImage: "text.viewfinder", text: T("paywall.b.scans"), freeValue: "–", premiumValue: T("paywall.perDay", CheckGate.dailyCap)),
            PaywallBenefit(systemImage: "gift", text: T("paywall.b.free"), freeValue: "✓", premiumValue: "✓")
        ],
        symbol: "text.viewfinder"
    )

    static func scanConfig() -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: nil,
            extraShots: [
                ExtraShot(title: T("scan.extra.rest"), hint: T("scan.extra.rest.hint")),
                ExtraShot(title: T("scan.extra.seal"), hint: T("scan.extra.seal.hint"))
            ],
            consentNote: T("scan.consent.note"),
            // Nur das Land geht mit (kommt vom Kern). Das Profil verrät die Religion und bleibt auf dem iPhone.
            context: { [:] }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_check", title: T("badge.first_check"), detail: T("badge.first_check.d"), systemImage: "text.viewfinder"),
        Badge(id: "checks_10", title: T("badge.checks_10"), detail: T("badge.checks_10.d"), systemImage: "square.stack.3d.up.fill"),
        Badge(id: "asked", title: T("badge.asked"), detail: T("badge.asked.d"), systemImage: "envelope.fill"),
        Badge(id: "answered", title: T("badge.answered"), detail: T("badge.answered.d"), systemImage: "envelope.open.fill"),
        Badge(id: "shelf_5", title: T("badge.shelf_5"), detail: T("badge.shelf_5.d"), systemImage: "square.grid.3x2.fill"),
        Badge(id: "abroad", title: T("badge.abroad"), detail: T("badge.abroad.d"), systemImage: "globe.europe.africa.fill")
    ]

    /// Der Fragebogen ist das Profil (A18): Begrüßung, Ernährungsweise, Strenge.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                // Echtes Beispiel statt Symbol: die Beispiel-Packung (selbst gezeichnet) mit dem, was die App bei
                // "Halal, übliche Auslegung" daraus macht (siehe Test testDemoHalalNormalIsUnclearAndStrictConflicts).
                kind: .showcase(imageName: "demo-scan.jpg", lines: [
                    ShowcaseLine(T("q.welcome.l1"), detail: T("q.welcome.l1.detail"), systemImage: "questionmark.circle.fill"),
                    ShowcaseLine(T("q.welcome.l2"), detail: T("q.welcome.l2.detail"), systemImage: "questionmark.circle.fill"),
                    ShowcaseLine(T("q.welcome.l3"), detail: T("q.welcome.l3.detail"), systemImage: "envelope.fill")
                ], footnote: T("q.welcome.foot"))
            ),
            OnboardingQuestion(
                id: "diets", title: T("q.diets.title"), subtitle: T("q.diets.sub"),
                kind: .multiChoice(Diet.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title, subtitle: $0.subtitle, systemImage: $0.symbol)
                })
            ),
            OnboardingQuestion(
                id: "strictness", title: T("q.strict.title"), subtitle: T("q.strict.sub"),
                kind: .choice(Strictness.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title, subtitle: $0.subtitle, systemImage: $0.symbol)
                })
            )
        ]
    }
}
