import SwiftUI
import PhotoCore

/// Das „Rezept“ dieser App: aus Fotos des eigenen Skripts werden Karteikarten und Prüfungsfragen mit Quelle.
/// Lernhilfe, keine Diagnose.
/// Grundstil „Leicht · Klee“ v2.1 (koordination/DESIGN_STANDARD.md, Blindtest entwuerfe/v2/BLINDTEST.md); Werte zentral in `Palette`.
enum AppRecipe {
    /// Muss zur Rezept-id im Proxy passen (proxy/src/recipes/medizinwissen.ts).
    static let appID = "medizinwissen"

    static let theme: Theme = {
        var theme = Theme(
        // Handlungen in Tinte wie auf den eigenen Seiten; Klee-Grün bleibt für Richtig und Fortschritt.
        accent: Palette.ink,
        accentSecondary: Palette.ink,
        onAccent: Palette.onInk,
        fontDesign: .default,
        // Leicht (DESIGN_STANDARD 14.12.): runde Karten, Pillen-Knöpfe.
        cornerRadius: 20,
        scanSymbol: "doc.viewfinder",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .dock,
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .comparison,
            discovery: .calm,
            captureFrame: .portrait,
            roadmap: .stepper,
            consent: .cards,
            privacyLine: .belowShutter
        )
        )
        theme.page = Palette.paper
        theme.accentInk = Palette.accentText
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "TintaTempo",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "medizinwissen.premium.yearly",
            monthlyID: "medizinwissen.premium.monthly",
            // Kein Wochenabo (Messlatte Nr. 23). Preise: Annahme 6,99 €/Monat, 39,99 €/Jahr (Hürde Geld).
            trialDays: 7,
            sampleYearlyPrice: 39.99,
            sampleMonthlyPrice: 6.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/medizinwissen/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/medizinwissen/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        // Hinweis „Lernhilfe, keine Diagnose oder Behandlung“ (SOLL.md Grenzen).
        showsMedicalDisclaimer: true
    )

    /// Jedes Mal neu gebaut, damit die Bezahlseite der Sprachwahl folgt. Die Spalte „Gratis“ muss genau stimmen.
    static func paywall() -> PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "doc.viewfinder", text: T("paywall.b.scripts"), freeValue: "3×", premiumValue: "∞"),
                PaywallBenefit(systemImage: "timer", text: T("paywall.b.simulation"), freeValue: "1×", premiumValue: "∞"),
                PaywallBenefit(systemImage: "checklist", text: T("paywall.b.questions"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "quote.opening", text: T("paywall.b.source"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "calendar", text: T("paywall.b.exam"), freeValue: "✓", premiumValue: "✓")
            ],
            symbol: "checkmark.square"
        )
    }

    /// Kern-Texte in der Sprache der App; der allgemeine Gesundheits-Hinweis spricht von „Werten“, hier geht es um Karten.
    static func applyCoreLanguage() {
        CoreText.apply(
            language: AppSprache.chosen.isEmpty ? nil : AppSprache.chosen,
            overrides: ["disclaimer.medical": T("disclaimer.long"), "settings.health": T("profile.notice")]
        )
    }

    static func scanConfig() -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.page2"), hint: T("scan.extra.hint")),
                ExtraShot(title: T("scan.extra.page3"), hint: T("scan.extra.hint")),
                ExtraShot(title: T("scan.extra.page4"), hint: T("scan.extra.hint"))
            ],
            // Vor dem ersten Foto sagen, nicht erst in der Kamera.
            consentNote: T("scan.consent"),
            // Skripte haben kleine Schrift: schärfer hochladen (2048 px).
            sendsFineDetail: true,
            // Patientendaten sollen gar nicht erst übertragen werden: typische Felder werden geschwärzt.
            redaction: RedactionConfig(
                keywords: ["patient", "geburtsdatum", "geb.", "versichertennummer", "fallnummer", "date of birth", "mrn"],
                searchedTopShare: 1
            ),
            context: {
                let answers = OnboardingStore.load()
                var context: [String: String] = [:]
                if let level = answers["level"] { context["level"] = level }
                return context
            }
        )
    }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "checkmark.square", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "level", title: T("q.level.title"),
                kind: .choice([
                    OnboardingOption("medicine", title: T("q.level.medicine"), systemImage: "graduationcap"),
                    OnboardingOption("nursing", title: T("q.level.nursing"), systemImage: "cross.case"),
                    OnboardingOption("allied", title: T("q.level.allied"), systemImage: "person.2"),
                    OnboardingOption("other", title: T("q.level.other"), systemImage: "book")
                ])
            ),
            OnboardingQuestion(
                id: "exam", title: T("q.exam.title"), subtitle: T("q.exam.sub"),
                kind: .choice([
                    OnboardingOption("4", title: T("q.exam.4w")),
                    OnboardingOption("12", title: T("q.exam.3m")),
                    OnboardingOption("26", title: T("q.exam.6m")),
                    OnboardingOption("none", title: T("q.exam.none"))
                ])
            ),
            OnboardingQuestion(
                id: "minutes", title: T("q.minutes.title"),
                kind: .choice([
                    OnboardingOption("10", title: T("q.minutes.10")),
                    OnboardingOption("20", title: T("q.minutes.20")),
                    OnboardingOption("40", title: T("q.minutes.40"))
                ])
            )
        ]
    }

    /// Antworten übernehmen: Prüfungsdatum (Wochen ab heute) und Tagesziel in Minuten.
    static func apply(_ answers: OnboardingAnswers, defaults: UserDefaults = .standard, now: Date = .now) {
        if let weeks = answers.int("exam"), let exam = Calendar.current.date(byAdding: .day, value: weeks * 7, to: now) {
            defaults.set(exam.timeIntervalSince1970, forKey: StudyPlan.examKey)
        } else {
            defaults.removeObject(forKey: StudyPlan.examKey)
        }
        defaults.set(answers.int("minutes") ?? 20, forKey: StudyPlan.minutesKey)
    }
}

/// Persönlicher Lernplan (nur auf dem Gerät).
enum StudyPlan {
    static let examKey = "plan.exam"
    static let minutesKey = "plan.minutes"

    static func exam(_ defaults: UserDefaults = .standard) -> Date? {
        let t = defaults.double(forKey: examKey)
        return t > 0 ? Date(timeIntervalSince1970: t) : nil
    }

    static func dailyMinutes(_ defaults: UserDefaults = .standard) -> Int {
        let m = defaults.integer(forKey: minutesKey)
        return m > 0 ? m : 20
    }
}
