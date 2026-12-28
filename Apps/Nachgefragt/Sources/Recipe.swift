import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    /// Kennung des Rezepts im Vermittlungs-Dienst (`proxy/src/recipes/askhelper.ts`).
    static let appID = "askhelper"

    static var theme: Theme { Look.theme }

    static let config = AppConfig(
        id: appID,
        displayName: "Klarilo",
        theme: Look.theme,
        // Der Kern zählt Gratis-Auswertungen auf Lebenszeit. Klarilo zählt selbst je Tag (DailyAllowance:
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
        texts: coreTexts,
        // Sicherheit (Betrug, Notfall): Auch dieselbe Frage wird immer neu gestellt, keine Antwort bleibt aufgehoben.
        reusesAnswers: false
    )

    /// Kern-Texte, die diese App anders sagt: höfliche Anrede, „Frage“ statt „Foto auswerten“, Tagesgrenze statt Gesamtzahl.
    /// Jeder Schlüssel steht in texte/texte.py als `core.<Schlüssel>`; Platzhalter wie im Kern.
    static let coreKeys: [String] = [
        "settings.noFree", "onboarding.price.nofree", "onboarding.price.nofree.trial", "onboarding.price.nofree.unknown",
        "settings.privacy.title", "settings.privacy.body", "settings.delete.message", "settings.cancel.help", "settings.cancel.helpFree",
        "settings.consent.none", "settings.consent.withdraw",
        "paywall.unavailable", "paywall.trialNote", "paywall.trialNote.ask",
        "trial.reminder.detail", "trial.reminder.detail.ask", "trial.notification",
        "error.offline", "error.rateLimited", "error.server", "error.unreadable", "error.paused", "error.notConfigured"
    ]

    static var coreTexts: [String: String] {
        Dictionary(uniqueKeysWithValues: coreKeys.map { ($0, T("core.\($0)")) })
    }

    /// Inhalt der Bezahlseite für den Kern (bei Sprachwechsel neu erzeugt). Gezeigt wird die eigene Seite `KlariloPaywall` mit denselben
    /// Sätzen. Verkauft wird nur, was es ohne Abo nicht gibt: mehr Fragen am Tag.
    static func makePaywall() -> PaywallContent {
        PaywallContent(
            headline: T("paywall.headline", DailyAllowance.premiumPerDay),
            subheadline: T("paywall.free", DailyAllowance.freePerDay),
            benefits: [
                PaywallBenefit(systemImage: "text.bubble", text: T("paywall.b.questions"))
            ],
            symbol: "text.bubble",
            freeNote: T("paywall.free", DailyAllowance.freePerDay)
        )
    }

    static let paywall = makePaywall()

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
