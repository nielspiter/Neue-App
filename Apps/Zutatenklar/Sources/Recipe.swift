import SwiftUI
import UIKit
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "halal"

    /// Grundstil „Klar und kühl“ (Empfehlung der Entwurfs-Frage, 14.12.2026, bis zur Wahl des Inhabers):
    /// Kobaltblau und Gelb, serifenlose Schrift – im grellen Supermarktlicht gut lesbar, sachlich wie ein Prüfgerät,
    /// ohne religiöse Symbole oder Klischee-Farben (für alle vier Profile gleich neutral).
    /// Kobaltblau; in der dunklen Ansicht heller, damit Knöpfe und Links auf Schwarz lesbar bleiben.
    static let ink = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0x6B / 255, green: 0x8C / 255, blue: 0xFF / 255, alpha: 1)
            : UIColor(red: 0x1F / 255, green: 0x4F / 255, blue: 0xD8 / 255, alpha: 1)
    })
    /// Gelb als Akzent; hell etwas dunkler, damit es als Schrift auf Weiß lesbar bleibt.
    static let signal = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0xFF / 255, green: 0xC4 / 255, blue: 0x14 / 255, alpha: 1)
            : UIColor(red: 0xB5 / 255, green: 0x80 / 255, blue: 0x00 / 255, alpha: 1)
    })

    /// Menüleiste: ab Werk wie bisher (`.classic`); hinter dem Schalter `NewSurface` die Leiste mit Kamera-Knopf
    /// in der Mitte (`.dock`), damit kein schwebender Knopf Lexikon, Regal oder Profil verdeckt (Paket ZK-0005).
    static func shell(defaults: UserDefaults = .standard) -> LayoutVariants.Shell {
        NewSurface.isOn(defaults: defaults) ? .dock : .classic
    }

    /// Das Gestaltungsrezept mit der gewählten Menüleiste. Das Rezept selbst ist nur zur Startzeit festgelegt.
    static func makeTheme(shell: LayoutVariants.Shell) -> Theme {
        Theme(
        accent: ink,
        accentSecondary: signal,
        onAccent: .white,
        fontDesign: .default,
        cornerRadius: 14,
        scanSymbol: "text.viewfinder",
        surface: .elevated,
        buttonShape: .rounded,
        buttonFill: .gradient,
        backdrop: .plain,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: shell,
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
    }

    static let theme = makeTheme(shell: shell())

    /// Großzügig, weil Bezahlschranken diese Zielgruppe besonders ärgern; das Lexikon bleibt ganz frei.
    static let freeScans = 10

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
            trialDays: 7,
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
        subheadline: T("paywall.sub", freeScans),
        benefits: [
            PaywallBenefit(systemImage: "text.viewfinder", text: T("paywall.b.scans"), freeValue: "\(freeScans)×", premiumValue: "∞"),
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
