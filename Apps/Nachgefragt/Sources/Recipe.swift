import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    /// Kennung des Rezepts im Vermittlungs-Dienst (`proxy/src/recipes/askhelper.ts`).
    static let appID = "askhelper"

    static var theme: Theme { Look.theme }

    static let config = AppConfig(
        id: appID,
        displayName: "Nachgefragt",
        theme: Look.theme,
        // Der Kern zählt Gratis-Auswertungen auf Lebenszeit. Nachgefragt zählt selbst je Tag (DailyAllowance:
        // 3 Fragen am Tag gratis), darum hier 0 und eigene Wortlaute für die Stellen, an denen der Kern sonst
        // „Auswertungen gehören zu Premium“ schreibt.
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "nachgefragt.premium.yearly",
            monthlyID: "nachgefragt.premium.monthly",
            // Kein Wochenabo (Messlatte Nr. 23).
            trialDays: 7,
            sampleYearlyPrice: 39.99,
            sampleMonthlyPrice: 4.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/nachgefragt/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/nachgefragt/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        texts: coreTexts
    )

    /// Eigene Wortlaute für Kern-Texte (Sie-Form, Tagesgrenze statt Gesamtzahl). Platzhalter wie im Kern.
    static var coreTexts: [String: String] {
        [
            "settings.noFree": T("core.settings.noFree"),
            "onboarding.price.nofree": T("core.price.nofree"),
            "onboarding.price.nofree.trial": T("core.price.nofree.trial"),
            "onboarding.price.nofree.unknown": T("core.price.nofree.unknown")
        ]
    }

    /// Inhalt der Bezahlseite (bei Sprachwechsel neu erzeugt).
    static func makePaywall() -> PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "text.bubble", text: T("paywall.b.questions"), freeValue: "3", premiumValue: T("paywall.b.questions.premium")),
                PaywallBenefit(systemImage: "exclamationmark.shield", text: T("paywall.b.scam"), freeValue: "✓"),
                PaywallBenefit(systemImage: "speaker.wave.2", text: T("paywall.b.read"), freeValue: "✓"),
                PaywallBenefit(systemImage: "lock", text: T("paywall.b.private"), freeValue: "✓")
            ],
            symbol: "text.bubble",
            freeNote: T("paywall.free")
        )
    }

    static let paywall = makePaywall()

    /// Kurzer Einstieg: was die App macht, Schriftgröße, Vorlesen. Danach direkt der Fragen-Bildschirm.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "text.bubble", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "textSize", title: T("q.size.title"), subtitle: T("q.size.sub"),
                kind: .choice(TextSize.allCases.filter { $0 != .system }.map { size in
                    OnboardingOption(size.rawValue, title: size.title)
                } + [OnboardingOption(TextSize.system.rawValue, title: TextSize.system.title)])
            ),
            OnboardingQuestion(
                id: "readAloud", title: T("q.read.title"), subtitle: T("q.read.sub"),
                kind: .choice([
                    OnboardingOption("yes", title: T("q.read.yes")),
                    OnboardingOption("no", title: T("q.read.no"))
                ])
            )
        ]
    }

    /// Antworten des Einstiegs übernehmen.
    static func apply(_ answers: OnboardingAnswers, defaults: UserDefaults = .standard) {
        if let size = answers["textSize"], TextSize(rawValue: size) != nil {
            defaults.set(size, forKey: Prefs.textSize)
        }
        if let read = answers["readAloud"] {
            defaults.set(read != "no", forKey: Prefs.readAloud)
        }
    }
}
