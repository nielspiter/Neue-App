import SwiftUI
import PhotoCore

/// Das „Rezept“ dieser App: alles, was sie vom Kern unterscheidet. Nachtbuch ist ein Schlaf-Tagebuch mit sanftem Wecker,
/// ohne Foto und ohne KI: Es wird nichts übertragen.
enum AppRecipe {
    static let appID = "sleep"

    /// Seiten des Kerns (Bezahlseite) im selben Kleid wie die App: gleicher weißer Grund, Pillenknopf, Systemschrift.
    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.accent,
            accentSecondary: Palette.accent,
            onAccent: Palette.onAccent,
            fontDesign: .default,
            cornerRadius: 20,
            scanSymbol: "alarm",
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
                paywall: .calm,
                discovery: .rings,
                captureFrame: .none,
                roadmap: .stepper
            )
        )
        theme.system = .premium
        // Bezahlseite auf demselben Grund wie die App; Bernstein ist als Schrift auf Weiß zu blass.
        theme.page = Palette.ground
        theme.accentInk = Palette.link
        return theme
    }()

    /// Neu berechnet je Sprache: Die Texte der Bezahlseite folgen der Sprachwahl in der App.
    static var config: AppConfig { AppConfig(
        id: appID,
        displayName: "Tintono",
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
        showsMedicalDisclaimer: false,
        texts: KernTexte.all
    ) }

    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: nil,
        benefits: [
            PaywallBenefit(systemImage: "chart.bar", text: T("paywall.b.history"), freeValue: T("trend.7"), premiumValue: "✓"),
            PaywallBenefit(systemImage: "arrow.left.arrow.right", text: T("paywall.b.compare")),
            PaywallBenefit(systemImage: "doc.text", text: T("paywall.b.pdf"))
        ],
        symbol: "cellularbars",
        freeNote: T("paywall.free")
    ) }
}

/// Persönlicher Plan aus dem Einstieg.
enum SleepPlan {
    static let needKey = "nacht.need"

    /// Empfohlene Zubettgehzeit (Minuten ab Mitternacht): Weckzeit minus Schlafbedarf minus 15 Minuten zum Einschlafen.
    static func bedtime(wakeMinutes: Int, needMinutes: Int) -> Int {
        ((wakeMinutes - needMinutes - 15) % 1440 + 1440) % 1440
    }

    /// Erinnerung 15 Minuten vor der Zubettgehzeit.
    static func reminder(bedtimeMinutes: Int) -> Int {
        ((bedtimeMinutes - 15) % 1440 + 1440) % 1440
    }

    /// Neue Erinnerungszeit, wenn Weckzeit oder Schlafbedarf nicht mehr zur eingestellten passen. `nil` = passt, oder zu
    /// diesem Vorschlag (`basis`) wurde schon entschieden.
    static func reminderOffer(alarm: Int, need: Int, reminder current: Int, basis: Int) -> Int? {
        let fitting = reminder(bedtimeMinutes: bedtime(wakeMinutes: alarm, needMinutes: need))
        return fitting != current && fitting != basis ? fitting : nil
    }

    /// Antworten des Einstiegs in die Einstellungen übernehmen. Die Erinnerung bleibt aus, bis man sie einschaltet.
    static func apply(hour: Int, minute: Int, window: Int, need: Int, defaults: UserDefaults = .standard) {
        defaults.set(hour, forKey: AlarmSettings.hourKey)
        defaults.set(minute, forKey: AlarmSettings.minuteKey)
        defaults.set(window, forKey: AlarmSettings.windowKey)
        defaults.set(need, forKey: needKey)
        defaults.set(true, forKey: AlarmSettings.enabledKey)
        let time = reminder(bedtimeMinutes: bedtime(wakeMinutes: hour * 60 + minute, needMinutes: need))
        defaults.set(time / 60, forKey: AlarmSettings.reminderHourKey)
        defaults.set(time % 60, forKey: AlarmSettings.reminderMinuteKey)
        defaults.set(time, forKey: AlarmSettings.reminderBasisKey)
    }
}
