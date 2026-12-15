import SwiftUI
import PhotoCore

/// Das „Rezept“ dieser App: alles, was sie vom Kern unterscheidet. Nachtbuch ist ein Schlaf-Tagebuch mit sanftem Wecker,
/// ohne Foto und ohne KI: Es wird nichts übertragen.
enum AppRecipe {
    static let appID = "sleep"

    /// Strenge Gestaltung des Leitfadens (`system = .premium`). Aufbau-Variante: siehe `APP.md`.
    static let theme: Theme = {
        var theme = baseTheme
        theme.system = .premium
        return theme
    }()

    private static let baseTheme = Theme(
        accent: Palette.accent,
        accentSecondary: Palette.sage,
        onAccent: Palette.onAccent,
        fontDesign: .rounded,
        cornerRadius: 20,
        scanSymbol: "moon.fill",
        surface: .outlined,
        buttonShape: .rounded,
        buttonFill: .solid,
        backdrop: .grouped,
        headingWeight: .heavy,
        layout: LayoutVariants(
            shell: .dock,
            onboardingProgress: .segments,
            onboardingOptions: .tiles,
            onboardingCentered: true,
            entry: .planThenMain,
            paywall: .calm,
            discovery: .rings,
            captureFrame: .none,
            roadmap: .stepper
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Nachtbuch",
        theme: theme,
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "nachtbuch.premium.yearly",
            monthlyID: "nachtbuch.premium.monthly",
            // Kein Wochenabo (Messlatte Nr. 23).
            weeklyID: nil,
            trialDays: 7,
            // Nur Beispielpreise für Bildschirmfotos (Preis-Regel: bis 10 % unter Sleep Cycle, SOLL.md Abschnitt 9).
            sampleYearlyPrice: 35.99,
            sampleMonthlyPrice: 8.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/nachtbuch/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/nachtbuch/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "alarm", text: T("paywall.b.alarm"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "book.closed", text: T("paywall.b.diary"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "chart.bar", text: T("paywall.b.history"), freeValue: T("paywall.b.history.free"), premiumValue: "∞"),
            PaywallBenefit(systemImage: "arrow.left.arrow.right", text: T("paywall.b.compare")),
            PaywallBenefit(systemImage: "doc.text", text: T("paywall.b.pdf"))
        ],
        symbol: "moon.stars",
        freeNote: T("paywall.free")
    )

    /// Wie viele Tage der Verlauf ohne Abo zeigt.
    static let freeHistoryDays = 7

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "moon.stars", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"),
                kind: .choice([
                    OnboardingOption("regular", title: T("q.goal.regular"), systemImage: "clock"),
                    OnboardingOption("gentle", title: T("q.goal.gentle"), systemImage: "sunrise"),
                    OnboardingOption("doctor", title: T("q.goal.doctor"), systemImage: "doc.text"),
                    OnboardingOption("understand", title: T("q.goal.understand"), systemImage: "magnifyingglass")
                ])
            ),
            OnboardingQuestion(
                id: "wake", title: T("q.wake.title"), subtitle: T("q.wake.sub"),
                kind: .choice([
                    OnboardingOption("360", title: "06:00"),
                    OnboardingOption("390", title: "06:30"),
                    OnboardingOption("420", title: "07:00"),
                    OnboardingOption("450", title: "07:30"),
                    OnboardingOption("480", title: "08:00"),
                    OnboardingOption("510", title: "08:30")
                ])
            ),
            OnboardingQuestion(
                id: "need", title: T("q.need.title"), subtitle: T("q.need.sub"),
                kind: .choice([
                    OnboardingOption("420", title: T("q.need.7")),
                    OnboardingOption("450", title: T("q.need.7h30")),
                    OnboardingOption("480", title: T("q.need.8")),
                    OnboardingOption("540", title: T("q.need.9"))
                ])
            ),
            OnboardingQuestion(
                id: "window", title: T("q.window.title"), subtitle: T("q.window.sub"),
                kind: .choice([
                    OnboardingOption("10", title: T("q.window.10")),
                    OnboardingOption("20", title: T("q.window.20")),
                    OnboardingOption("30", title: T("q.window.30")),
                    OnboardingOption("0", title: T("q.window.0"))
                ])
            )
        ]
    }

    /// Antworten des Fragebogens in die Wecker-Einstellungen übernehmen.
    static func apply(_ answers: OnboardingAnswers, defaults: UserDefaults = .standard) {
        let wake = answers.int("wake") ?? 420
        defaults.set(wake / 60, forKey: AlarmSettings.hourKey)
        defaults.set(wake % 60, forKey: AlarmSettings.minuteKey)
        defaults.set(answers.int("window") ?? 20, forKey: AlarmSettings.windowKey)
        defaults.set(true, forKey: AlarmSettings.enabledKey)
        let bedtime = SleepPlan.bedtime(wakeMinutes: wake, needMinutes: answers.int("need") ?? 450)
        defaults.set(bedtime / 60, forKey: AlarmSettings.reminderHourKey)
        defaults.set(bedtime % 60, forKey: AlarmSettings.reminderMinuteKey)
    }
}

/// Persönlicher Plan aus dem Fragebogen.
enum SleepPlan {
    /// Empfohlene Zubettgehzeit (Minuten ab Mitternacht): Weckzeit minus Schlafbedarf minus 15 Minuten zum Einschlafen.
    static func bedtime(wakeMinutes: Int, needMinutes: Int) -> Int {
        ((wakeMinutes - needMinutes - 15) % 1440 + 1440) % 1440
    }

    /// Erinnerung 15 Minuten vor der Zubettgehzeit.
    static func reminder(bedtimeMinutes: Int) -> Int {
        ((bedtimeMinutes - 15) % 1440 + 1440) % 1440
    }
}
