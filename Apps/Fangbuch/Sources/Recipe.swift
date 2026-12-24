import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "fishing"

    /// Grundstil „Messbrett“ (Entwürfe v4, Stil A). Werte stehen zentral in `FangStyle`.
    /// Im Kern ist die Akzentfarbe Petrol-Türkis (`FangStyle.chartreuse`, hell #0A7F8A, damit weiße Schrift lesbar bleibt):
    /// aktiver Reiter, Mittelknopf und Knöpfe des Kerns (Bezahlseite, Fragebogen) als Pille.
    static let theme: Theme = {
        var theme = base
        // Fragebogen und Bezahlseite auf demselben weißen Grund wie die übrige App.
        theme.page = FangStyle.paper
        return theme
    }()

    private static let base = Theme(
        accent: FangStyle.chartreuse,
        accentSecondary: FangStyle.petrol,
        onAccent: FangStyle.onChartreuse,
        fontDesign: .default,
        cornerRadius: FangStyle.corner,
        scanSymbol: "camera",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .grouped,
        headingWeight: .semibold,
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
        FangStyle.dynamic(light: light, dark: dark)
    }

    static let config = AppConfig(
        id: appID,
        displayName: "Finmetra",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "fangbuch.premium.yearly",
            monthlyID: "fangbuch.premium.monthly",
            // Bewusst kein Wochenabo (Marktbericht 06: Erkennungszeichen der Billig-Klone).
            weeklyID: nil,
            trialDays: 7,
            // Nur für Bildschirmfotos (Kern: nur im Testbau, mit Hinweis): die entschiedenen Preise.
            sampleYearlyPrice: 24.99,
            sampleMonthlyPrice: 4.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/fangbuch/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/fangbuch/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        texts: coreTexts
    )

    /// Eigene Wortlaute für Texte des Kerns, in der gewählten Sprache.
    static var coreTexts: [String: String] {
        [
            "paywall.terms": T("core.terms"),
            "settings.delete.message": T("core.delete.message")
        ]
    }

    /// Beispiel-Ergebnis (nur Testbau und Bildschirmfotos) mit Texten in der gewählten Sprache.
    static func demoResult() -> Data? {
        guard let url = Bundle.main.url(forResource: "DemoCatch", withExtension: "json"), let data = try? Data(contentsOf: url),
              var demo = try? JSONDecoder().decode(CatchAnalysis.self, from: data) else { return nil }
        demo.species.commonName = FishSpecies.pike.title
        demo.features = [T("demo.feature.1"), T("demo.feature.2"), T("demo.feature.3")]
        demo.sizeBasis = T("demo.basis")
        demo.handling = T("demo.handling")
        demo.funFact = ""
        demo.tip = T("demo.tip")
        return (try? JSONEncoder().encode(demo)) ?? data
    }

    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        // Ehrlich (faire Obergrenze, `FairCap`): mit Abo bis zu 25 Fänge am Tag per Foto bestimmen, nicht „unbegrenzt“.
        subheadline: T("paywall.sub", FairCap.subscriptionDaily, FairCap.subscriptionMonthly),
        benefits: [
            PaywallBenefit(systemImage: "fish.fill", text: T("paywall.b.scans"), freeValue: "3×",
                           premiumValue: T("paywall.b.scans.cap", FairCap.subscriptionDaily)),
            // Die Ampel rechnet mit der Tabelle auf dem iPhone, ohne KI; über „Ohne Foto eintragen“ geht sie auch an der
            // Grenze weiter. Darum hier keine Grenze, aber ein Wort statt „∞“.
            PaywallBenefit(systemImage: "ruler.fill", text: T("paywall.b.rules"), freeValue: "✓",
                           premiumValue: T("paywall.unlimited.local")),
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
                // Echtes Beispiel: gemeinfreies Hechtfoto, gemessene Länge und Schonmaß wie in der App für Bayern (50 cm).
                kind: .showcase(imageName: "demo-hecht.jpg", lines: [
                    ShowcaseLine(T("q.welcome.l1"), detail: T("q.welcome.l1.detail"), systemImage: "ruler"),
                    ShowcaseLine(T("q.welcome.l2"), detail: T("q.welcome.l2.detail"), systemImage: "doc.text")
                ], footnote: T("q.welcome.privacy"))
            ),
            OnboardingQuestion(
                id: "state", title: T("q.state.title"), subtitle: T("q.state.sub"),
                kind: .choice(FishingRegion.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title,
                                     subtitle: $0.coverage.title,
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
