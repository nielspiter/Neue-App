import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "antique"

    /// Grundstil „Porzellanblau“ (22.12.2026): Weiß, wenige Karten, große leichte Zahlen, ein Akzent. Werte zentral in `Inv`.
    static let theme = Theme(
        accent: Inv.stamp,
        // Gleiche Farbe: So kann auch auf gemeinsamen Seiten nirgends ein Verlauf entstehen.
        accentSecondary: Inv.stamp,
        onAccent: Inv.onStamp,
        fontDesign: .default,
        cornerRadius: 20,
        scanSymbol: "camera.fill",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .quiet,
            onboardingProgress: .bar,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .straightToScan,
            paywall: .calm,
            discovery: .calm,
            captureFrame: .corners,
            roadmap: .stepper,
            profile: .list
        )
    )

    /// Dienste der App in der gezeigten Sprache. Nach einem Sprachwechsel neu erzeugen: Die Texte stecken darin.
    @MainActor
    static func makeCore(defaults: UserDefaults = .standard) -> CoreServices {
        applyLanguage()
        // Ein Beispiel nur für Bildschirmfotos. Sonst meldet der Kern ohne Adresse einen Fehler und zählt nichts.
        return CoreServices(config: config, paywall: paywall, demoResult: Beispiel.daten("DemoFind", defaults: defaults))
    }

    /// Kern-Texte, Datum und Sprache der KI-Antworten folgen sofort der gezeigten Sprache. Immer die gezeigte Sprache setzen,
    /// auch bei „Wie das iPhone“: Ist das iPhone z. B. auf Schwedisch, zeigt die App Englisch, und die KI soll dann auch Englisch antworten.
    static func applyLanguage() {
        CoreText.apply(language: FundLanguage.effective, overrides: config.texts)
    }

    /// Eigene Wortlaute für Texte des Kerns.
    static var ownTexts: [String: String] {
        [
            "consent.title": T("core.consent.title"),
            // Nur diese Zeile nennt den Empfänger (%@).
            "consent.who.title": T("core.consent.send.title"),
            "consent.details.text": T("core.consent.send.detail"),
            "consent.stays.title": T("core.consent.local.title"),
            "consent.stays.lead": T("core.consent.local.detail"),
            "consent.agree": T("core.consent.agree"),
            "capture.private": T("core.capture.private"),
            "onboarding.price": T("core.onboarding.price"),
            "onboarding.price.free": T("core.onboarding.price.free"),
            "trial.today.detail": T("core.trial.today", FairUse.dailyCap, FairUse.monthlyCap),
            // Kurz, damit die drei Verweise der Bezahlseite in einer Zeile stehen.
            "paywall.restore": T("core.paywall.restore"),
            "settings.delete.message": T("core.delete.message"),
            // Ohne Adresse des KI-Dienstes: ehrlich sagen, dass nichts verschickt und nichts gezählt wurde.
            "error.notConfigured": T("core.error.notConfigured")
        ]
    }

    static var config: AppConfig { AppConfig(
        id: appID,
        displayName: "Estimaro",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "fundwert.premium.yearly",
            monthlyID: "fundwert.premium.monthly",
            trialDays: 7,
            // Nur Beispielpreise für Bildschirmfotos (Vorschlag in APP.md bis zur Entscheidung des Inhabers). Käufer sehen
            // immer Preis, Testzeit und Abbuchung aus dem geladenen Apple-Angebot.
            sampleYearlyPrice: 34.99,
            sampleMonthlyPrice: 7.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/fundwert/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/fundwert/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        // Unten liegen die Kern-Texte der in der App gewählten Sprache, darüber die eigenen Wortlaute.
        texts: CoreTexts.table(FundLanguage.effective).merging(ownTexts) { _, own in own }
    ) }

    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: nil,
        benefits: [
            // Ehrlich: begrenzt ist nur die Zahl der Einschätzungen, mit Abo die faire Grenze (`FairUse`), am Tag und im Monat.
            PaywallBenefit(systemImage: "camera", text: T("paywall.fair", FairUse.dailyCap, FairUse.monthlyCap), freeValue: "3×",
                           premiumValue: T("paywall.premium.fair", FairUse.dailyCap)),
            PaywallBenefit(systemImage: "bubble.left", text: T("paywall.b.ask"),
                           freeValue: T("paywall.free.whileScans"), premiumValue: T("paywall.premium.fair", FairUse.dailyCap))
        ],
        symbol: "building.columns",
        // Sammlung, Prüfliste, Leitfäden und Sicherung bleiben gratis.
        freeNote: T("paywall.free.note", config.freeScans)
    ) }

    /// Normale Einschätzung mit Zusatzfotos; am Flohmarkt (`askingPrice` > 0) nur ein schnelles Foto.
    static func scanConfig(answers: OnboardingAnswers, askingPrice: Double = 0, markLookup: Bool = false,
                           withMark: Bool = false, modes: [CaptureFace.Mode] = []) -> ScanFlowConfig {
        let flea = askingPrice > 0
        return ScanFlowConfig(
            title: markLookup ? T("mark.scan.tip.1") : flea ? T("flea.scan.title") : T("scan.title"),
            tips: markLookup ? [T("mark.scan.tip.1"), T("mark.scan.tip.2")]
                : flea ? [T("flea.scan.tip.1"), T("flea.scan.tip.2")] : [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: flea || markLookup ? nil : T("scan.describe"),
            extraShots: markLookup ? [
                ExtraShot(title: T("mark.scan.extra"), hint: T("mark.scan.extra.hint"))
            ] : flea ? [
                ExtraShot(title: T("scan.extra.marks"), hint: T("flea.scan.extra.hint"))
            ] : [
                // Astra Runde 1: weitere Fotos klar als freiwillig, Hinweis je Objektart.
                ExtraShot(title: T("inv.shot.2"), hint: T("inv.shot.2.hint")),
                ExtraShot(title: T("inv.shot.3"), hint: T("inv.shot.3.hint")),
                ExtraShot(title: T("inv.shot.4"), hint: T("scan.extra.detail.hint"))
            ],
            // Am Stand zählt jede Sekunde: Ein Foto genügt und wird gleich ausgewertet, außer es soll noch die Marke dazu.
            autoAnalyzeAfterFirstShot: flea && !markLookup && !withMark,
            context: {
                var context: [String: String] = [:]
                switch answers["situation"] {
                case "inherited": context["situation"] = "clearing an inherited household, wants to know what is worth keeping or selling"
                case "flea": context["situation"] = "regular flea market buyer looking for undervalued finds"
                case "collector": context["situation"] = "collector who wants to document and insure the collection"
                case "attic": context["situation"] = "found the object at home and is curious"
                default: break
                }
                // Der Stand-Preis bleibt auf dem Gerät (Urteil wird hier gerechnet), damit er die Schätzung nicht färbt.
                if flea { context["flea_market"] = "yes" }
                if markLookup { context["mark_lookup"] = "yes" }
                return context
            },
            // Bei der Marke füllt eine Nahaufnahme das Bild, dazu passt kein Brett.
            captureFace: kamera(modes: modes, brett: !markLookup)
        )
    }

    static var badges: [Badge] { [
        Badge(id: "first_find", title: T("badge.first_find"), detail: T("badge.first_find.d"), systemImage: "magnifyingglass"),
        Badge(id: "first_mark", title: T("badge.first_mark"), detail: T("badge.first_mark.d"), systemImage: "seal.fill"),
        Badge(id: "checked", title: T("badge.checked"), detail: T("badge.checked.d"), systemImage: "checklist.checked"),
        Badge(id: "dossier", title: T("badge.dossier"), detail: T("badge.dossier.d"), systemImage: "folder.fill"),
        Badge(id: "bargain", title: T("badge.bargain"), detail: T("badge.bargain.d"), systemImage: "cart.fill"),
        Badge(id: "collection_10", title: T("badge.collection_10"), detail: T("badge.collection_10.d"), systemImage: "building.columns.fill"),
        Badge(id: "centuries_3", title: T("badge.centuries_3"), detail: T("badge.centuries_3.d"), systemImage: "hourglass"),
        Badge(id: "treasure", title: T("badge.treasure"), detail: T("badge.treasure.d"), systemImage: "crown.fill")
    ] }

    /// Die eine Frage nach der Begrüßung (`WelcomeView`). Gefragt wird nur, was die Einschätzung ändert.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "situation", title: T("q.situation.title"), subtitle: T("q.situation.sub"),
                kind: .choice([
                    OnboardingOption("inherited", title: T("q.situation.inherited"), systemImage: "house"),
                    OnboardingOption("flea", title: T("q.situation.flea"), systemImage: "cart"),
                    OnboardingOption("collector", title: T("q.situation.collector"), systemImage: "building.columns"),
                    OnboardingOption("attic", title: T("q.situation.attic"), systemImage: "shippingbox")
                ])
            )
        ]
    }

    /// Aufbau der Kamera: Das Stück steht auf einem gezeichneten Brett, darunter der Umschalter als Wörter.
    static func kamera(modes: [CaptureFace.Mode], brett: Bool = true) -> CaptureFace {
        CaptureFace(outline: .shelf, modes: modes, freeWord: T("cam.free"), freeCount: { T("cam.left", $0) }, showsOutline: brett)
    }
}

/// Abzeichen nach jeder Änderung prüfen.
@MainActor
enum Achievements {
    static func evaluate(finds: [Find], badges: BadgeStore) {
        // Beispiele früherer Fassungen sind keine eigenen Stücke.
        let finds = finds.filter { !$0.beispiel }
        let collection = finds.filter(\.inCollection)
        badges.evaluate("first_find", when: !finds.isEmpty)
        badges.evaluate("first_mark", when: finds.contains { !($0.analysis?.marks.isEmpty ?? true) })
        badges.evaluate("checked", when: finds.contains { Valuation.checkProgress($0) >= 1 && !($0.analysis?.checklist.isEmpty ?? true) })
        badges.evaluate("dossier", when: finds.contains { Valuation.stage(of: $0) >= .documented })
        badges.evaluate("bargain", when: finds.contains { find in
            // Nur bei belegter Echtheit und unter dem unteren Wert (oder dem selbst nachgesehenen).
            guard find.paidPrice > 0, Valuation.priceCall(for: find) == .worth else { return false }
            return Valuation.boughtBelowEstimate(find)
        })
        badges.evaluate("collection_10", when: collection.count >= 10)
        badges.evaluate("centuries_3", when: Valuation.eras(of: collection).filter { $0.century > 0 }.count >= 3)
        badges.evaluate("treasure", when: collection.contains { find in
            Valuation.ownValue(find) >= 500
                || (find.analysis.map { !Valuation.isValueUnclear($0) && $0.value.normalized.typical >= 500 } ?? false)
        })
    }
}
