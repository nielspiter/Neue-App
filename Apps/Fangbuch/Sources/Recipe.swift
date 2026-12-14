import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "fishing"

    /// Seeblau und Signalorange (Grunddesign-Empfehlung der Entwurfsseite 14.12.): stärkster Kontrast in der Sonne
    /// und in der Dämmerung, beißt sich nicht mit den Urteilsfarben Grün/Gelb/Rot, klar anders als Fishbrain (Dunkelblau/Türkis).
    static let theme = Theme(
        accent: dynamic(light: 0x1C4FD6, dark: 0x4F7DFF),
        // Orange nur für den Fang-Knopf und Hervorhebungen.
        accentSecondary: dynamic(light: 0xD9480F, dark: 0xF26B2A),
        onAccent: .white,
        fontDesign: .default,
        cornerRadius: 12,
        scanSymbol: "fish.fill",
        surface: .outlined,
        buttonShape: .block,
        buttonFill: .solid,
        backdrop: .grouped,
        headingWeight: .heavy,
        layout: LayoutVariants(
            shell: .dock,
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: true,
            entry: .planThenMain,
            paywall: .comparison,
            discovery: .rings,
            captureFrame: .corners,
            roadmap: .timeline
        )
    )

    /// Farbe mit eigenem Wert im dunklen Modus.
    static func dynamic(light: UInt32, dark: UInt32) -> Color {
        func ui(_ v: UInt32) -> UIColor {
            UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        }
        return Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? ui(dark) : ui(light) })
    }

    static let config = AppConfig(
        id: appID,
        displayName: "Fangbuch",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "fangbuch.premium.yearly",
            monthlyID: "fangbuch.premium.monthly",
            // Bewusst kein Wochenabo (Marktbericht 06: Erkennungszeichen der Billig-Klone).
            weeklyID: nil,
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/fangbuch/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/fangbuch/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "fish.fill", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "ruler.fill", text: T("paywall.b.rules"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "book.closed.fill", text: T("paywall.b.log"), freeValue: "✓"),
            PaywallBenefit(systemImage: "trophy.fill", text: T("paywall.b.records"), freeValue: "✓"),
            PaywallBenefit(systemImage: "square.and.arrow.up", text: T("paywall.b.export"), freeValue: "✓")
        ],
        symbol: "fish.fill"
    ) }

    static func scanConfig(profile: AnglerProfile) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3"), T("scan.tip.privacy")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.ruler"), hint: T("scan.extra.ruler.hint")),
                ExtraShot(title: T("scan.extra.detail"), hint: T("scan.extra.detail.hint"))
            ],
            context: { profile.context() }
        )
    }

    static var badges: [Badge] { [
        Badge(id: "first_catch", title: T("badge.first_catch"), detail: T("badge.first_catch.d"), systemImage: "fish.fill"),
        Badge(id: "measured", title: T("badge.measured"), detail: T("badge.measured.d"), systemImage: "ruler.fill"),
        Badge(id: "species_5", title: T("badge.species_5"), detail: T("badge.species_5.d"), systemImage: "square.grid.3x3.fill"),
        Badge(id: "catches_25", title: T("badge.catches_25"), detail: T("badge.catches_25.d"), systemImage: "book.closed.fill"),
        Badge(id: "release_10", title: T("badge.release_10"), detail: T("badge.release_10.d"), systemImage: "arrow.uturn.backward.circle.fill"),
        Badge(id: "record", title: T("badge.record"), detail: T("badge.record.d"), systemImage: "trophy.fill"),
        Badge(id: "waters_3", title: T("badge.waters_3"), detail: T("badge.waters_3.d"), systemImage: "water.waves")
    ] }

    /// Fragebogen kurz: Begrüßung, Bundesland (Regeln), Zielfische (Erinnerungen). Mehr nicht.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                // Echtes Beispiel: gemeinfreies Hechtfoto, Ergebnis wie es die App für Bayern zeigt (Schonmaß 50 cm).
                kind: .showcase(imageName: "demo-hecht.jpg", lines: [
                    ShowcaseLine(T("q.welcome.l1"), detail: T("q.welcome.l1.detail"), systemImage: "checkmark.seal.fill"),
                    ShowcaseLine(T("q.welcome.l2"), detail: T("q.welcome.l2.detail"), systemImage: "doc.text")
                ], footnote: T("q.welcome.privacy"))
            ),
            OnboardingQuestion(
                id: "state", title: T("q.state.title"), subtitle: T("q.state.sub"),
                kind: .choice(FishingRegion.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title,
                                     subtitle: $0.isVerified ? T("region.verified") : T("region.notVerified"),
                                     systemImage: $0.symbol)
                })
            ),
            OnboardingQuestion(
                id: "targets", title: T("q.targets.title"), subtitle: T("q.targets.sub"),
                kind: .multiChoice(FishSpecies.targets.map {
                    OnboardingOption($0.rawValue, title: $0.title, systemImage: "fish")
                })
            )
        ]
    }
}
