import SwiftUI
import PhotoCore

/// Das „Rezept“ dieser App: alles, was sie vom Kern unterscheidet.
/// Hausrunde ist ein privates Lauf- und Rad-Tagebuch: GPS-Aufzeichnung auf dem Gerät, keine Foto-Auswertung, keine KI.
/// Aussehen: Grundstil „Leicht“ (SOLL 22:55, ersetzt „Startnummer“), Werte zentral in `Views/Style.swift`.
enum AppRecipe {
    static let appID = "hausrunde"

    /// Aufbau-Variante (APP.md): classic · counter · rows · planThenMain · timeline · beam · none · stepper · outlined · block, solid · plain · default, heavy.
    static let theme: Theme = {
        var theme = Theme(
            accent: S.ac,
            accentSecondary: S.ac,
            onAccent: .white,
            fontDesign: .default,
            cornerRadius: S.radius,
            scanSymbol: "play.fill",
            surface: .elevated,
            buttonShape: .block,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .classic,
                onboardingProgress: .counter,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .planThenMain,
                paywall: .timeline,
                discovery: .beam,
                captureFrame: .none,
                roadmap: .stepper,
                privacyLine: .belowTitle
            )
        )
        theme.system = .premium
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Lapio",
        theme: theme,
        // Keine Foto-Auswertungen: Aufzeichnen ist immer gratis.
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "hausrunde.premium.yearly",
            monthlyID: "hausrunde.premium.monthly",
            // Bewusst kein Wochenabo (Messlatte Nr. 23).
            weeklyID: nil,
            trialDays: 7,
            sampleYearlyPrice: 24.99,
            sampleMonthlyPrice: 3.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/hausrunde/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/hausrunde/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        texts: CoreTexts.all
    )

    /// Ehrliche Bezahlseite: Aufzeichnen, Verlauf, Hausrunden-Liste und Export bleiben gratis.
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "record.circle", text: T("paywall.b.record"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "point.topleft.down.to.point.bottomright.curvepath", text: T("paywall.b.routes"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "stopwatch", text: T("paywall.b.live"), premiumValue: "✓"),
                PaywallBenefit(systemImage: "chart.bar.xaxis", text: T("paywall.b.splits"), premiumValue: "✓"),
                PaywallBenefit(systemImage: "calendar", text: T("paywall.b.year"), premiumValue: "✓")
            ],
            symbol: "figure.run",
            freeNote: T("paywall.free")
        )
    }

    /// Antworten aus dem Fragebogen (`StartFragen`): die Sportart. Ein Wochenziel aus einer älteren Fassung gilt weiter.
    static func apply(_ answers: OnboardingAnswers) {
        if let g = answers.values["goal"], let v = Double(g) { Prefs.weekGoalKm = v }
        if let s = answers.values["sport"] { UserDefaults.standard.set(s, forKey: Prefs.sportsKey) }
    }

    /// Bevorzugte Sportart für den Start-Knopf.
    static var mainSport: Sport {
        UserDefaults.standard.string(forKey: Prefs.sportsKey) == "ride" ? .ride : .run
    }
}
