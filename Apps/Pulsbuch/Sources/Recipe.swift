import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Ein reines Tagebuch: keine Foto-Auswertung, keine KI, kein Server.
enum AppRecipe {
    static let appID = "pulsbuch"

    /// Projektstandard Design 23:25, Knöpfe in Tintenviolett (#4A2FD0); „Himbeere“ (Abstimmung mit Astra Runde 3,
    /// `entwuerfe/abstimmung.md`) heißt nur noch „nicht im Ziel“. Gilt für die Kern-Bausteine (Fragebogen, Bezahlseite, Abzeichen). Die eigenen Bildschirme nutzen `Praxis` in `Views/Style.swift`.
    /// Aufbau-Variante: SOLL.md Nr. 10. Die Bezahlseite steht auf `.calm`.
    static let theme: Theme = {
        var theme = Theme(
            accent: Praxis.accent,
            accentSecondary: Praxis.accent,
            onAccent: Praxis.onAccent,
            fontDesign: .default,
            cornerRadius: 20,
            scanSymbol: "plus",
            surface: .outlined,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .grouped,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .dock,
                onboardingProgress: .segments,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .rounded,
                roadmap: .stepper
            )
        )
        theme.system = .premium
        theme.page = Praxis.paper
        // Nach den zwei Fragen des Kerns kommt die eigene Frage nach dem Ziel (`GoalQuestionView`).
        theme.onboardingExtraSteps = 1
        theme.onboardingStepColor = Praxis.ink
        // Gleicher Kopf und gleicher Rand wie auf der eigenen Frage nach dem Ziel.
        theme.onboardingAligned = true
        theme.primaryButtonHeight = 56
        return theme
    }()

    /// Texte des Kerns in der gewählten Sprache und im Wortlaut dieser App (Sie-Form, keine Rede von „Auswertungen“).
    static let coreKeys = ["paywall.calm.cancel", "paywall.calm.charge", "paywall.fine.plain", "paywall.fine.trialDate",
                           "paywall.pending.message", "paywall.trialNote", "paywall.trialNote.ask", "paywall.unavailable",
                           "trial.notification", "onboarding.price.nofree", "onboarding.price.nofree.trial",
                           "onboarding.price.nofree.unknown"]

    static var coreTexts: [String: String] {
        Dictionary(uniqueKeysWithValues: coreKeys.map { ($0, T("core.\($0)")) })
    }

    static func applyLanguage() {
        CoreText.apply(language: LanguageChoice.effective, overrides: coreTexts)
    }

    static var config: AppConfig { AppConfig(
        id: appID,
        displayName: "TensiNote",
        theme: theme,
        // Keine Foto-Auswertungen: kein Zähler, eintragen ist immer gratis.
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "pulsbuch.premium.yearly",
            monthlyID: "pulsbuch.premium.monthly",
            // Bewusst kein Wochenabo (Messlatte Nr. 23).
            weeklyID: nil,
            trialDays: 7,
            sampleYearlyPrice: 39.99,
            sampleMonthlyPrice: 6.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/pulsbuch/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/pulsbuch/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: true,
        texts: coreTexts,
        usesAI: false
    ) }

    /// Pflichtangabe für den Kern; gezeigt wird die eigene Seite `OfferView`. Nur was Premium wirklich freischaltet.
    /// Was gratis bleibt, sagt der eigene Satz darunter.
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline", 90),
            benefits: [
                PaywallBenefit(systemImage: "chart.bar.xaxis", text: T("paywall.b.long")),
                PaywallBenefit(systemImage: "arrow.left.arrow.right", text: T("paywall.b.compare")),
                PaywallBenefit(systemImage: "person.2", text: T("paywall.b.people"))
            ],
            symbol: "",
            freeNote: T("paywall.free")
        )
    }

    static var badges: [Badge] { [
        Badge(id: "first", title: T("badge.first"), detail: T("badge.first.d"), systemImage: "heart.fill"),
        Badge(id: "report", title: T("badge.report"), detail: T("badge.report.d"), systemImage: "doc.text.fill")
    ] }

    /// Fragebogen kurz: Begrüßung mit Hinweis, wann gemessen wird (Erinnerungen). Das Ziel fragt `GoalQuestionView`.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                // Titel und Text stehen unter dem gezeichneten Messgerät (`WelcomeHero`), nicht darüber.
                id: "welcome", title: "", subtitle: nil,
                kind: .info(systemImage: "", bullets: [])
            ),
            OnboardingQuestion(
                id: "times", title: T("q.times.title"), subtitle: T("q.times.sub"),
                kind: .choice([
                    OnboardingOption("both", title: T("q.times.both")),
                    OnboardingOption("morning", title: T("q.times.morning")),
                    OnboardingOption("evening", title: T("q.times.evening")),
                    OnboardingOption("none", title: T("q.times.none"))
                ])
            )
        ]
    }

    /// Antworten des Fragebogens übernehmen: Erinnerungszeiten.
    static func apply(_ answers: OnboardingAnswers) {
        reminders(for: answers["times"]).save()
    }

    static func reminders(for answer: String?) -> ReminderPlan {
        var plan = ReminderPlan.off
        plan.morningOn = answer == "both" || answer == "morning"
        plan.eveningOn = answer == "both" || answer == "evening"
        return plan
    }
}
