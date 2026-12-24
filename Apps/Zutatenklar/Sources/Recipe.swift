import SwiftUI
import UIKit
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "halal"

    /// Schwarz auf Weiß wie die Zutatenliste der Packung; Farbe tragen nur Textmarker, Urteil und Zeichen (Werte in `ZKStyle`).
    static let ink = ZKStyle.ink

    /// Menüleiste nur mit den vier Bereichen. Die Kamera sitzt als großer Knopf auf „Start“, nicht in der Leiste
    /// (Gestaltungsbericht D3): eine Hauptsache, nichts verdeckt Lexikon, Verlauf oder Profil.
    static let shell = LayoutVariants.Shell.classic

    /// Das Gestaltungsrezept mit der gewählten Menüleiste. Das Rezept selbst ist nur zur Startzeit festgelegt.
    static func makeTheme(shell: LayoutVariants.Shell) -> Theme {
        var theme = Theme(
        accent: ink,
        // Kein Farbverlauf: Zweitfarbe gleich Schriftfarbe, Mandarine bleibt Zeichen und Textmarker vorbehalten.
        accentSecondary: ink,
        onAccent: ZKStyle.onInk,
        fontDesign: .default,
        cornerRadius: ZKStyle.corner,
        scanSymbol: "text.viewfinder",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .bold,
        layout: LayoutVariants(
            shell: shell,
            onboardingProgress: .segments,
            onboardingOptions: .tiles,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .calm,
            discovery: .checklist,
            captureFrame: .none,
            roadmap: .stepper
        )
        )
        theme.page = ZKStyle.page
        return theme
    }

    static let theme = makeTheme(shell: shell)

    /// Großzügig, weil Bezahlschranken diese Zielgruppe besonders ärgern; das Lexikon bleibt ganz frei.
    static let freeScans = 10

    static let config = AppConfig(
        id: appID,
        displayName: "Listinta",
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

    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub", freeScans),
        benefits: [
            PaywallBenefit(systemImage: "text.viewfinder", text: T("paywall.b.scans"), freeValue: "\(freeScans)×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "gift", text: T("paywall.b.free"), freeValue: "✓", premiumValue: "✓")
        ],
        symbol: "text.viewfinder",
        freeNote: T("plan.price.line", freeScans)
    ) }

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
            // Zutatenlisten sind oft unter 2 mm klein gedruckt.
            sendsFineDetail: true,
            // Nur das Land geht mit (kommt vom Kern). Das Profil verrät die Religion und bleibt auf dem iPhone.
            context: { [:] }
        )
    }

    static var badges: [Badge] { [
        Badge(id: "first_check", title: T("badge.first_check"), detail: T("badge.first_check.d"), systemImage: "text.viewfinder"),
        Badge(id: "checks_10", title: T("badge.checks_10"), detail: T("badge.checks_10.d"), systemImage: "square.stack.3d.up.fill"),
        Badge(id: "asked", title: T("badge.asked"), detail: T("badge.asked.d"), systemImage: "envelope.fill"),
        Badge(id: "answered", title: T("badge.answered"), detail: T("badge.answered.d"), systemImage: "envelope.open.fill"),
        Badge(id: "shelf_5", title: T("badge.shelf_5"), detail: T("badge.shelf_5.d"), systemImage: "square.grid.3x2.fill"),
        Badge(id: "abroad", title: T("badge.abroad"), detail: T("badge.abroad.d"), systemImage: "globe.europe.africa.fill")
    ] }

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
