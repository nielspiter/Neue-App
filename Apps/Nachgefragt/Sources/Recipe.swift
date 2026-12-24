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
        texts: coreTexts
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

    /// Inhalt der Bezahlseite (bei Sprachwechsel neu erzeugt). Verkauft wird nur, was es ohne Abo nicht gibt: mehr Fragen am Tag.
    static func makePaywall() -> PaywallContent {
        var content = PaywallContent(
            headline: T("paywall.headline", DailyAllowance.premiumPerDay),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "text.bubble", text: T("paywall.b.questions"))
            ],
            symbol: "text.bubble",
            freeNote: T("paywall.free", DailyAllowance.freePerDay)
        )
        content.bars = [
            PaywallBar(
                label: T("paywall.bar.free"), value: T("paywall.bar.perDay", DailyAllowance.freePerDay),
                fraction: Double(DailyAllowance.freePerDay) / Double(DailyAllowance.premiumPerDay)
            ),
            PaywallBar(
                label: "Premium", value: T("paywall.bar.perDay", DailyAllowance.premiumPerDay), fraction: 1, highlighted: true
            )
        ]
        return content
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
