import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "fishing"

    /// Grundstil „Messbrett“ (Entwürfe v4, Stil A). Werte stehen zentral in `FangStyle`.
    /// Im Kern ist die Akzentfarbe Petrol-Türkis (`FangStyle.chartreuse`, hell #0A7F8A, damit weiße Schrift lesbar bleibt):
    /// Knöpfe des Kerns (Bezahlseite, Fragebogen) als Pille.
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
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .calm,
            discovery: .calm,
            captureFrame: .corners,
            roadmap: .timeline,
            consent: .hairline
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
        // Mit dem Barsch- oder Hechtfoto (`-qaPhoto demo-barsch.jpg`) passt das Beispiel zum Bild, sonst ist es die Forelle.
        let photo = UserDefaults.standard.string(forKey: "qaPhoto")
        if photo == "demo-hecht.jpg" { return demoPike(demo) ?? data }
        let perch = photo == "demo-barsch.jpg"
        let species: FishSpecies = perch ? .perch : .brown_trout
        demo.species = SpeciesInfo(speciesID: species.rawValue, commonName: species.title,
                                   latinName: perch ? "Perca fluviatilis" : "Salmo trutta fario", confidence: "high")
        demo.lengthCm = perch ? 22 : 52
        demo.lengthLowCm = perch ? 21 : 49
        demo.lengthHighCm = perch ? 23 : 55
        demo.features = perch ? [] : [T("demo.feature.1"), T("demo.feature.2"), T("demo.feature.3")]
        // Auf dem Barschfoto liegt kein Maßband.
        demo.sizeBasis = perch ? "" : T("demo.basis")
        demo.handling = T("demo.handling")
        demo.funFact = ""
        demo.tip = T("demo.tip")
        return (try? JSONEncoder().encode(demo)) ?? data
    }

    /// Kleiner Hecht für das Bild „untermaßig“.
    private static func demoPike(_ base: CatchAnalysis) -> Data? {
        var demo = base
        demo.species = SpeciesInfo(speciesID: FishSpecies.pike.rawValue, commonName: FishSpecies.pike.title, latinName: "Esox lucius", confidence: "high")
        demo.lengthCm = 44
        demo.lengthLowCm = 42
        demo.lengthHighCm = 46
        demo.features = []
        demo.sizeBasis = T("demo.basis")
        demo.handling = T("demo.handling")
        demo.funFact = ""
        demo.tip = ""
        return try? JSONEncoder().encode(demo)
    }

    /// Der Kern verlangt einen Inhalt; gezeigt wird überall die eigene Bezahlseite (`FangPaywall`).
    static var paywall: PaywallContent {
        PaywallContent(headline: T("paywall.headline"),
                       subheadline: T("paywall.sub", FairCap.subscriptionDaily, FairCap.subscriptionMonthly),
                       benefits: [], symbol: "fish.fill")
    }

    static func scanConfig(profile: AnglerProfile) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            // Das Maßband zuerst: Ohne es gibt es keine Länge.
            tips: [T("scan.tip.2"), T("scan.tip.1"), T("scan.tip.3"), T("scan.tip.privacy")],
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
                // Das Bild ist `WelcomeHero` (gesetzt in `FangbuchApp`): ein Beispielfang am Lineal, dazu ein kurzer Satz zum Datenschutz.
                kind: .info(systemImage: "fish", bullets: [])
            ),
            OnboardingQuestion(
                id: "state", title: T("q.state.title"), subtitle: T("q.state.sub"),
                kind: .choice(FishingRegion.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title,
                                     subtitle: $0.coverage.title)
                })
            ),
            OnboardingQuestion(
                id: "targets", title: T("q.targets.title"), subtitle: T("q.targets.sub"),
                kind: .multiChoice(FishSpecies.targets.map {
                    OnboardingOption($0.rawValue, title: $0.title)
                })
            )
        ]
    }
}
