import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Ein reines Tagebuch: keine Foto-Auswertung, keine KI, kein Server.
enum AppRecipe {
    static let appID = "pulsbuch"

    /// Projektstandard Design 23:25, Akzent „Himbeere“ (Abstimmung mit Astra Runde 3, `entwuerfe/abstimmung.md`): gilt für die
    /// Kern-Bausteine (Fragebogen, Bezahlseite, Abzeichen). Die eigenen Bildschirme nutzen `Praxis` in `Views/Style.swift`.
    /// Aufbau-Variante: SOLL.md Nr. 10. Die Bezahlseite steht auf `.calm`.
    static let theme: Theme = {
        var theme = Theme(
            accent: Praxis.accent,
            accentSecondary: Praxis.accent,
            onAccent: Praxis.onAction,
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

    /// Nur was Premium wirklich freischaltet. Was gratis bleibt, sagt der eigene Satz darunter.
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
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
        Badge(id: "week", title: T("badge.week"), detail: T("badge.week.d"), systemImage: "calendar"),
        Badge(id: "report", title: T("badge.report"), detail: T("badge.report.d"), systemImage: "doc.text.fill")
    ] }

    /// Fragebogen kurz: Begrüßung mit Hinweis, wann gemessen wird (Erinnerungen), Zielbereich vom Arzt.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "heart.text.square", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3"), T("q.welcome.b4")])
            ),
            OnboardingQuestion(
                id: "times", title: T("q.times.title"), subtitle: T("q.times.sub"),
                kind: .choice([
                    OnboardingOption("both", title: T("q.times.both"), systemImage: "sun.and.horizon"),
                    OnboardingOption("morning", title: T("q.times.morning"), systemImage: "sunrise"),
                    OnboardingOption("evening", title: T("q.times.evening"), systemImage: "moon"),
                    OnboardingOption("none", title: T("q.times.none"), systemImage: "bell.slash")
                ])
            ),
            OnboardingQuestion(
                id: "target", title: T("q.target.title"), subtitle: T("q.target.sub"),
                kind: .choice([
                    OnboardingOption("130_80", title: T("target.below", "130/80")),
                    OnboardingOption("135_85", title: T("target.below", "135/85")),
                    OnboardingOption("140_90", title: T("target.below", "140/90")),
                    OnboardingOption("unknown", title: T("q.target.unknown"), subtitle: T("q.target.unknown.sub"))
                ])
            )
        ]
    }

    /// Antworten des Fragebogens übernehmen: Zielbereich der Hauptperson und Erinnerungszeiten.
    @MainActor
    static func apply(_ answers: OnboardingAnswers, people: People) {
        people.setTarget(target(for: answers["target"]), for: Person.mainID)
        reminders(for: answers["times"]).save()
    }

    static func target(for answer: String?) -> TargetRange? {
        switch answer {
        case "135_85": return TargetRange(systolicBelow: 135, diastolicBelow: 85)
        case "130_80": return TargetRange(systolicBelow: 130, diastolicBelow: 80)
        case "140_90": return TargetRange(systolicBelow: 140, diastolicBelow: 90)
        default: return nil
        }
    }

    static func reminders(for answer: String?) -> ReminderPlan {
        var plan = ReminderPlan.off
        plan.morningOn = answer == "both" || answer == "morning"
        plan.eveningOn = answer == "both" || answer == "evening"
        return plan
    }
}
