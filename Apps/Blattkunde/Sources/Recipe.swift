import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Name „Sepalio“ (blinde gemeinsame Bewertung Claude + Astra, 14.12.2026, marke/abstimmung-name.md).
enum AppRecipe {
    static let appID = "pflanzen"
    /// Zweites KI-Rezept: Pflanzen-Doktor (proxy/src/recipes/pflanzen-doktor.ts).
    static let doctorRecipeID = "pflanzen-doktor"
    static let displayName = "Sepalio"

    /// Grundstil nach Projektstandard Design 23:25 (Werte zentral in `Herb`, Views/Herbar.swift). Aufbau-Zeile in docs/VARIANTEN.md (APP.md).
    static let theme: Theme = {
        var theme = baseTheme
        // Ein Grund auf allen Seiten, auch Begrüßung, Zustimmung und Bezahlseite (Blattkunde-D9).
        theme.page = Herb.sheet
        return theme
    }()

    private static let baseTheme = Theme(
        accent: Herb.violet,
        accentSecondary: Herb.ochre,
        onAccent: Herb.onNight,
        fontDesign: .default,
        cornerRadius: 20,
        scanSymbol: "camera.viewfinder",
        surface: .filled,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .grouped,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .dock,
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
        texts: coreTexts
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
            // Auch Bezahlseite, Kamera, Fehler und Profil des Kerns in „Sie“ (Blattkunde-D13); die Rückfrage zum Löschen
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
    /// Ohne Untertitel stehen die Pläne mit Preis direkt unter der Überschrift, auch bei größter Schrift (Blattkunde-D12);
    /// was gratis bleibt, steht als Satz unter den Plänen (`freeNote`).
    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: nil,
        benefits: [
            PaywallBenefit(systemImage: "camera.viewfinder", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "stethoscope", text: T("paywall.b.doctor"), freeValue: T("paywall.free.shared"), premiumValue: "∞"),
            PaywallBenefit(systemImage: "exclamationmark.triangle", text: T("paywall.b.toxic"), freeValue: "✓"),
            PaywallBenefit(systemImage: "drop", text: T("paywall.b.garden"), freeValue: "✓"),
            PaywallBenefit(systemImage: "books.vertical", text: T("paywall.b.herbar"), freeValue: "✓")
        ],
        symbol: "leaf",
        freeNote: T("paywall.sub")
    ) }

    /// Bestimmen: bis zu 4 Fotos (Blatt, Blüte, ganze Pflanze, Rinde/Frucht), ein Foto reicht zum Start.
    static func scanConfig(answers: OnboardingAnswers) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            extraShots: [
                ExtraShot(title: T("scan.extra.flower"), hint: T("scan.extra.flower.hint")),
                ExtraShot(title: T("scan.extra.whole"), hint: T("scan.extra.whole.hint")),
                ExtraShot(title: T("scan.extra.bark"), hint: T("scan.extra.bark.hint"))
            ],
            context: { context(answers: answers) },
            capturePrivacyLine: T("core.capture.private")
        )
    }

    /// Pflanzen-Doktor: kranke Stelle nah, dann ganze Pflanze und Erde/Topf.
    static func doctorConfig(answers: OnboardingAnswers) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("doc.scan.title"),
            tips: [T("doc.scan.tip.1"), T("doc.scan.tip.2"), T("doc.scan.tip.3")],
            analyzingSteps: [T("doc.scan.step.1"), T("doc.scan.step.2"), T("doc.scan.step.3")],
            extraShots: [
                ExtraShot(title: T("doc.scan.extra.whole"), hint: T("doc.scan.extra.whole.hint")),
                ExtraShot(title: T("doc.scan.extra.soil"), hint: T("doc.scan.extra.soil.hint")),
                ExtraShot(title: T("doc.scan.extra.under"), hint: T("doc.scan.extra.under.hint"))
            ],
            recipeID: doctorRecipeID,
            context: { context(answers: answers) },
            capturePrivacyLine: T("core.capture.private")
        )
    }

    /// Was zur Auswertung mitgeht: nur, wo die Pflanze steht (Zimmer/Garten/Spaziergang). Der Haushalt bleibt auf dem Gerät;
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

    /// Kurze Begrüßung (Einstieg direkt mit Foto: höchstens drei Seiten).
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                // Ein Herbarblatt wie später im eigenen Herbar (`WelcomeHero`, gesetzt in BlattkundeApp) statt Verlaufs-Blatt
                // und Häkchen-Kreisen (Blattkunde-D10).
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "leaf", bullets: [])
            ),
            OnboardingQuestion(
                id: "household", title: T("q.household.title"), subtitle: T("q.household.sub"),
                kind: .multiChoice([
                    OnboardingOption("kids", title: T("q.household.kids"), systemImage: "figure.and.child.holdinghands"),
                    OnboardingOption("dog", title: T("q.household.dog"), systemImage: "dog"),
                    OnboardingOption("cat", title: T("q.household.cat"), systemImage: "cat"),
                    OnboardingOption("none", title: T("q.household.none"), systemImage: "person", isExclusive: true)
                ])
            ),
            OnboardingQuestion(
                id: "places", title: T("q.places.title"), subtitle: T("q.places.sub"),
                kind: .multiChoice([
                    OnboardingOption("indoor", title: T("q.places.indoor"), systemImage: "house"),
                    OnboardingOption("balcony", title: T("q.places.balcony"), systemImage: "sun.max"),
                    OnboardingOption("garden", title: T("q.places.garden"), systemImage: "leaf"),
                    OnboardingOption("walks", title: T("q.places.walks"), systemImage: "figure.walk")
                ])
            )
        ]
    }
}
