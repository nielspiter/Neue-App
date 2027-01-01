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
            "settings.delete.message": T("core.delete.message"),
            // Ohne Adresse der Auswertung geht nichts hinaus, und das steht auch so da.
            "error.notConfigured": T("core.unavailable")
        ]
    }

    /// Das Beispiel gibt es nur im Testbau und nur, wenn ein Startargument für Bildschirmfotos es verlangt. In jedem anderen Fall `nil`:
    /// Ohne Adresse der Auswertung meldet der Kern dann „Zurzeit nicht möglich“, statt eine erfundene Forelle zum eigenen Foto zu zeigen.
    static var demoForThisRun: Data? { demoResult(isShot: ScreenshotSupport.showsExample) }
    static func demoResult(isShot: Bool) -> Data? { isShot ? demoResult() : nil }

    /// Beispiel-Ergebnis (nur Testbau und Bildschirmfotos) mit Texten in der gewählten Sprache.
    /// `photo` = Name des Beispielfotos, `nil` = das aus dem Startargument.
    static func demoResult(photo: String? = nil) -> Data? {
        guard let url = Bundle.main.url(forResource: "DemoCatch", withExtension: "json"), let data = try? Data(contentsOf: url),
              var demo = try? JSONDecoder().decode(CatchAnalysis.self, from: data) else { return nil }
        // Art und Länge passen zum Foto (`-qaPhoto …`), ohne Angabe ist es die große Forelle.
        let shown: String = photo ?? UserDefaults.standard.string(forKey: "qaPhoto") ?? ""
        if DemoPhoto.showsNoFish(shown) {
            demo.isFish = false
            demo.species = SpeciesInfo(speciesID: FishSpecies.other.rawValue, commonName: "", latinName: "", confidence: "low")
            demo.hasReference = false
            demo.lengthCm = 0
            demo.lengthLowCm = 0
            demo.lengthHighCm = 0
            // Ohne eigenen Hinweis der Auswertung steht der feste Satz der App da.
            demo.tip = ""
            return (try? JSONEncoder().encode(demo)) ?? data
        }
        let fish = DemoPhoto.fish(shown)
        let isTrout = fish.species == .brown_trout
        demo.species = SpeciesInfo(speciesID: fish.species.rawValue, commonName: fish.species.title, latinName: fish.latin, confidence: "high")
        demo.lengthCm = fish.cm
        demo.lengthLowCm = fish.low
        demo.lengthHighCm = fish.high
        demo.ends = DemoPhoto.ends[fish.name]
        demo.features = isTrout ? [T("demo.feature.1"), T("demo.feature.2"), T("demo.feature.3")] : []
        demo.sizeBasis = T("demo.basis")
        demo.handling = T(isTrout ? "demo.handling" : "demo.handling.fish")
        demo.funFact = ""
        demo.tip = T("demo.tip")
        #if DEBUG
        demo.applyShot(UserDefaults.standard.string(forKey: "shotFish") ?? "")
        #endif
        return (try? JSONEncoder().encode(demo)) ?? data
    }

    /// Der Kern verlangt einen Inhalt; gezeigt wird überall die eigene Bezahlseite (`FangPaywall`).
    static var paywall: PaywallContent {
        PaywallContent(headline: T("paywall.headline"),
                       subheadline: T("paywall.sub", FairCap.subscriptionDaily, FairCap.subscriptionMonthly),
                       benefits: [], symbol: "fish.fill")
    }

    /// `onLibrary`: eigener Weg zur Mediathek, der die Aufnahmezeit des Fotos behält.
    /// `onStart`: jede Auswertung beginnt damit (für die Aufnahmezeit, `ShotClock`).
    /// `note`: eigene Worte aus einem Versuch ohne Netz, die der neue Ablauf des Kerns nicht mehr kennt; `nil` = keine.
    static func scanConfig(profile: AnglerProfile, onLibrary: (() -> Void)? = nil, onStart: @escaping () -> Void = {},
                           note: @escaping () -> String? = { nil }) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            // Das Maßband zuerst: Ohne es gibt es keine Länge.
            tips: [T("scan.tip.2"), T("scan.tip.more"), T("scan.tip.1"), T("scan.tip.3"), T("scan.tip.privacy")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.ruler"), hint: T("scan.extra.ruler.hint")),
                ExtraShot(title: T("scan.extra.detail"), hint: T("scan.extra.detail.hint"))
            ],
            // Nach dem Auslöser sofort auswerten. Maßband- und Detailfoto gehen vorher über „Weitere Fotos“ in der Kamera;
            // ein unscharfes Bild, ein Netzfehler oder ein Foto ohne Fisch zählt nicht.
            autoAnalyzeAfterFirstShot: true,
            alternateEntry: onLibrary.map { AlternateEntry(title: T("scan.library"), action: $0) },
            context: {
                onStart()
                var context: [String: String] = profile.context()
                if let words = note(), !words.isEmpty { context["description"] = words }
                return context
            }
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
