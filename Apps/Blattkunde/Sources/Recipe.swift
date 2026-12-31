import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Name „Sepalio“ (blinde gemeinsame Bewertung Claude + Astra, 14.12.2026, marke/abstimmung-name.md).
enum AppRecipe {
    static let appID = "pflanzen"
    /// Zweites KI-Rezept: Pflanzen-Doktor (proxy/src/recipes/pflanzen-doktor.ts).
    static let doctorRecipeID = "pflanzen-doktor"
    static let displayName = "Sepalio"

    /// Gestaltung „Farbe ist Wasser“: Werte zentral in `Herb` (Views/Herbar.swift). Aufbau-Zeile in APP.md.
    static let theme: Theme = {
        var theme = baseTheme
        // Ein Grund auf allen Seiten, auch Begrüßung, Zustimmung und Bezahlseite (Blattkunde-D9).
        theme.page = Herb.sheet
        return theme
    }()

    private static let baseTheme = Theme(
        accent: Herb.jade,
        accentSecondary: Herb.tint,
        onAccent: Herb.onJade,
        fontDesign: .default,
        cornerRadius: 20,
        scanSymbol: "camera",
        surface: .filled,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .grouped,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .quiet,
            onboardingProgress: .segments,
            onboardingOptions: .tiles,
            onboardingCentered: false,
            entry: .straightToScan,
            paywall: .calm,
            discovery: .checklist,
            captureFrame: .corners,
            roadmap: .stepper,
            consent: .hairline,
            privacyLine: .belowTitle
        )
    )

    /// Beispiel-Antwort, NUR für automatische Bildschirmfotos (`-shotScan YES`). Ohne Adresse des Auswertungsdienstes bekommt ein eigenes
    /// Foto eine ehrliche Meldung, nie die Pflanze aus dem Beispiel; dann zählt auch keine Gratis-Auswertung.
    /// Ein Beispiel für beide Abläufe (Bestimmen und Doktor): die Datei enthält die Felder beider Antworten. Je Sprache eine Datei;
    /// `DemoPlant.json` ist Deutsch und springt ein, falls eine fehlt.
    static func demoResult(defaults: UserDefaults = .standard) -> Data? {
        guard defaults.bool(forKey: "shotScan") else { return nil }
        let file = Bundle.main.url(forResource: "DemoPlant-\(PlantLanguage.effective)", withExtension: "json")
            ?? Bundle.main.url(forResource: "DemoPlant", withExtension: "json")
        let data = file.flatMap { try? Data(contentsOf: $0) }
        #if DEBUG
        if let kind = defaults.string(forKey: "shotPlant"), let data { return example(kind, from: data) }
        if defaults.bool(forKey: "shotUnsure") { return data.flatMap(unsure) }
        #endif
        return data
    }

    #if DEBUG
    /// `-shotUnsure YES`: dieselbe Beispiel-Antwort, aber unsicher bestimmt und ohne bekannte Gift-Einstufung.
    static func unsure(_ data: Data) -> Data? {
        guard var fields = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return nil }
        fields["confidence"] = "low"
        fields["need_more"] = "leaf_underside"
        fields["toxicity"] = ["humans": "unknown", "dogs": "unknown", "cats": "unknown", "note": "", "source": ""]
        return try? JSONSerialization.data(withJSONObject: fields)
    }
    #endif

    #if DEBUG
    /// `-shotPlant <Art>`: weitere Zustände des Ergebnisses für Bildschirmfotos. `safe` ungiftig (dazu `-qaPhoto garden-1`), `long` langer
    /// Name, `longUnsure` langer Name und unsicher, `unsureToxic` unsicher, aber eine Stufe warnt, `none` keine Pflanze erkannt.
    static func example(_ kind: String, from data: Data) -> Data? {
        let base: Data? = kind == "longUnsure" || kind == "unsureToxic" ? unsure(data) : data
        guard let base, var fields = (try? JSONSerialization.jsonObject(with: base)) as? [String: Any] else { return nil }
        switch kind {
        case "safe":
            fields["common_name"] = "Basilikum"
            fields["botanical_name"] = "Ocimum basilicum"
            fields["family"] = "Lamiaceae"
            fields["features"] = [String]()
            fields["lookalikes"] = [String]()
            fields["tip"] = ""
            fields["toxicity"] = ["humans": "safe", "dogs": "safe", "cats": "safe", "note": "", "source": "ASPCA"]
        case "long", "longUnsure":
            fields["common_name"] = "Drüsenblättrige Kugeldistel"
            fields["botanical_name"] = "Echinops sphaerocephalus"
        case "unsureToxic":
            fields["toxicity"] = ["humans": "unknown", "dogs": "toxic", "cats": "toxic", "note": "", "source": ""]
        case "none":
            fields["is_plant"] = false
            fields["common_name"] = ""
            fields["tip"] = ""
        default:
            return nil
        }
        return try? JSONSerialization.data(withJSONObject: fields)
    }
    #endif

    static var config: AppConfig { AppConfig(
        id: appID,
        displayName: displayName,
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "pflanzen.premium.yearly",
            monthlyID: "pflanzen.premium.monthly",
            trialDays: 7,
            // Nur Beispielpreise für Bildschirmfotos (Vorschlag SOLL.md: 3,99 €/Monat, 24,99 €/Jahr). Käufer sehen
            // immer Preis, Testzeit und Abbuchung aus dem geladenen Apple-Angebot.
            sampleYearlyPrice: 24.99,
            sampleMonthlyPrice: 3.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/pflanzen/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/pflanzen/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        texts: coreTexts,
        // Rat zu Sicherheit nie aus einer alten Antwort: Jede Auswertung fragt neu.
        reusesAnswers: false
    ) }

    /// Eigene Wortlaute für Texte des Kerns, in der gewählten Sprache (Blattkunde-D13).
    static var coreTexts: [String: String] {
        [
            "consent.title": T("core.consent.title"),
            "consent.send.title": T("core.consent.send.title"),
            "consent.send.detail": T("core.consent.send.detail"),
            "consent.local.title": T("core.consent.local.title"),
            "consent.local.detail": T("core.consent.local.detail"),
            "consent.control.title": T("core.consent.control.title"),
            "consent.control.detail": T("core.consent.control.detail"),
            "consent.agree": T("core.consent.agree"),
            // Zustimmungs-Seite des Kerns in „Sie“ und kürzer, damit nichts halb unter dem Knopfblock liegt (Blattkunde-D8/D9).
            "consent.what.title": T("core.consent.what.title"),
            "consent.what.lead": T("core.consent.what.lead"),
            "consent.who.title": T("core.consent.who.title"),
            "consent.who.lead": T("core.consent.who.lead"),
            "consent.stays.title": T("core.consent.stays.title"),
            "consent.stays.lead": T("core.consent.stays.lead"),
            "consent.details.text": T("core.consent.details.text"),
            "consent.fine": T("core.consent.fine"),
            "capture.private": T("core.capture.private"),
            // Auch Bezahlseite, Kamera, Fehler und Profil in „Sie“ (Blattkunde-D13); die Rückfrage zum Löschen
            // nennt, was wirklich gelöscht wird.
            "paywall.trialNote": T("core.paywall.trialNote"),
            "paywall.trialNote.ask": T("core.paywall.trialNote.ask"),
            "trial.reminder.detail": T("core.trial.reminder.detail"),
            "trial.reminder.detail.ask": T("core.trial.reminder.detail.ask"),
            "paywall.calm.free": T("core.paywall.calm.free"),
            "trial.notification": T("core.trial.notification"),
            "paywall.unavailable": T("core.paywall.unavailable"),
            "capture.denied": T("core.capture.denied"),
            "capture.unavailable": T("core.capture.unavailable"),
            "capture.loadFailed": T("core.capture.loadFailed"),
            "error.notConfigured": T("core.error.notConfigured"),
            "error.offline": T("core.error.offline"),
            "error.rateLimited": T("core.error.rateLimited"),
            "error.server": T("core.error.server"),
            "error.unreadable": T("core.error.unreadable"),
            "error.paused": T("core.error.paused"),
            "error.consentMissing": T("core.error.consentMissing"),
            "quality.dark.tip": T("core.quality.dark.tip"),
            "quality.blurry.tip": T("core.quality.blurry.tip"),
            "correction.footer": T("core.correction.footer"),
            "trust.nextStep": T("core.trust.nextStep"),
            "settings.delete.message": T("core.settings.delete.message"),
            "settings.cancel.help": T("core.settings.cancel.help"),
            "settings.cancel.helpFree": T("core.settings.cancel.helpFree"),
            "settings.consent.none": T("core.settings.consent.none")
        ]
    }

    /// Ehrlich (Soll V3): begrenzt ist nur die Zahl der KI-Auswertungen. Gift-Zeile, Grundpflege, Garten, Erinnerungen und Herbar
    /// bleiben gratis (gegen die häufigste Klage über den Marktführer: Grundinfos hinter der Bezahlschranke).
    /// Gezeigt wird immer die eigene Bezahlseite `SepalioPaywall`; dieser Inhalt gehört zum Grundgerüst des Kerns.
    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.title"),
        subheadline: nil,
        benefits: [],
        symbol: "leaf",
        freeNote: T("paywall.sub")
    ) }

    /// Bestimmen: bis zu 4 Fotos (Blatt, Blüte, ganze Pflanze, Rinde/Frucht), ein Foto reicht zum Start.
    @MainActor
    static func scanConfig(answers: OnboardingAnswers) -> ScanFlowConfig {
        var config = ScanFlowConfig(
            title: T("scan.title"),
            tips: [],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            context: { context(answers: answers) },
            capturePrivacyLine: T("core.capture.private")
        )
        config.capturePage = page(plantSlots, action: T("scan.button"))
        return config
    }

    static var plantSlots: [PhotoSlot] { [
        PhotoSlot(name: T("scan.leaf"), title: T("scan.leaf"), hint: T("scan.leaf.hint")),
        PhotoSlot(name: T("scan.extra.flower"), title: T("scan.extra.flower.title"), hint: T("scan.extra.flower.hint")),
        PhotoSlot(name: T("scan.extra.whole"), title: T("scan.extra.whole"), hint: T("scan.extra.whole.hint")),
        PhotoSlot(name: T("scan.extra.bark"), title: T("scan.extra.bark"), hint: T("scan.extra.bark.hint"))
    ] }

    static var doctorSlots: [PhotoSlot] { [
        PhotoSlot(name: T("doc.scan.spot"), title: T("doc.scan.spot"), hint: T("doc.scan.spot.hint")),
        PhotoSlot(name: T("doc.scan.extra.whole"), title: T("doc.scan.extra.whole"), hint: T("doc.scan.extra.whole.hint")),
        PhotoSlot(name: T("doc.scan.extra.soil"), title: T("doc.scan.extra.soil"), hint: T("doc.scan.extra.soil.hint")),
        PhotoSlot(name: T("doc.scan.extra.under"), title: T("doc.scan.extra.under"), hint: T("doc.scan.extra.under.hint"))
    ] }

    @MainActor
    private static func page(_ slots: [PhotoSlot], action: String) -> (@escaping ([UIImage]) -> Void, @escaping () -> Void) -> AnyView {
        { submit, close in AnyView(PlantCapturePage(slots: slots, actionTitle: action, onImages: submit, onClose: close)) }
    }

    /// Pflanzen-Doktor: kranke Stelle nah, dann ganze Pflanze und Erde/Topf.
    @MainActor
    static func doctorConfig(answers: OnboardingAnswers) -> ScanFlowConfig {
        var config = ScanFlowConfig(
            title: T("doc.scan.title"),
            tips: [],
            analyzingSteps: [T("doc.scan.step.1"), T("doc.scan.step.2"), T("doc.scan.step.3")],
            recipeID: doctorRecipeID,
            context: { context(answers: answers) },
            capturePrivacyLine: T("core.capture.private")
        )
        config.capturePage = page(doctorSlots, action: coreText("capture.analyzeNow"))
        return config
    }

    /// Was zur Auswertung mitgeht: nur, wo die Pflanzen stehen, falls im Profil angegeben (Zimmer/Garten/Spaziergang). Der Haushalt bleibt auf dem Gerät;
    /// die Gift-Einstufung kommt immer für alle drei Gruppen zurück und wird hier hervorgehoben.
    static func context(answers: OnboardingAnswers) -> [String: String] {
        var context: [String: String] = [:]
        let places = answers.list("places")
        if !places.isEmpty { context["places"] = places.joined(separator: ",") }
        return context
    }

    static var badges: [Badge] { [
        Badge(id: "first_specimen", title: T("badge.first"), detail: T("badge.first.d"), systemImage: "leaf"),
        Badge(id: "herbar_10", title: T("badge.herbar10"), detail: T("badge.herbar10.d"), systemImage: "books.vertical"),
        Badge(id: "families_5", title: T("badge.families5"), detail: T("badge.families5.d"), systemImage: "tree"),
        Badge(id: "garden_5", title: T("badge.garden5"), detail: T("badge.garden5.d"), systemImage: "drop"),
        Badge(id: "doctor_closed", title: T("badge.doctor"), detail: T("badge.doctor.d"), systemImage: "stethoscope")
    ] }

    /// Eine Frage nach der eigenen ersten Seite (`WelcomePage`), dann direkt die Kamera. Wo die Pflanzen stehen, ist freiwillig und
    /// steht im Profil (`places`): Es ist nur ein Hinweis für die Bestimmung.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "household", title: T("q.household.title"), subtitle: T("q.household.sub"),
                kind: .multiChoice([
                    OnboardingOption("kids", title: T("q.household.kids"), systemImage: "figure.and.child.holdinghands"),
                    OnboardingOption("dog", title: T("q.household.dog"), systemImage: "dog"),
                    OnboardingOption("cat", title: T("q.household.cat"), systemImage: "cat"),
                    OnboardingOption("none", title: T("q.household.none"), systemImage: "person", isExclusive: true)
                ])
            )
        ]
    }

    /// Orte für das Profil, in fester Reihenfolge. Dieselben Kennungen wie früher im Einstieg: Alte Antworten gelten weiter.
    static var places: [(id: String, title: String)] {
        [("indoor", T("q.places.indoor")), ("balcony", T("q.places.balcony")), ("garden", T("q.places.garden")), ("walks", T("q.places.walks"))]
    }
}
