import SwiftUI
import PhotoCore

/// Das „Rezept“ dieser App: alles, was sie vom Kern unterscheidet. Depotlupe liest Wertpapier-Abrechnungen auf dem Gerät
/// (Apple Vision) und erklärt das eigene Depot: Kosten, Freibetrag, Ausschüttungen, Streuung. Keine Anlage- oder Steuerberatung.
enum AppRecipe {
    static let appID = "depot"

    /// Strenge Gestaltung (`system = .premium`). Aufbau-Variante (Vorschlag, siehe `APP.md`):
    /// dock · segments · rows · links · planThenMain · calm · beam · portrait · stepper · filled · capsule/solid · grouped · rounded/semibold.
    static let theme: Theme = {
        var theme = baseTheme
        theme.system = .premium
        return theme
    }()

    private static let baseTheme = Theme(
        accent: stil.taste,
        accentSecondary: stil.messing,
        onAccent: stil.aufTaste,
        fontDesign: .rounded,
        cornerRadius: stil.radiusKarte,
        scanSymbol: "doc.viewfinder",
        surface: .filled,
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
            discovery: .beam,
            captureFrame: .portrait,
            roadmap: .stepper
        )
    )

    /// So viele Dokumente liest die App ohne Plus.
    static let gratisDokumente = 3
    /// So viele Positionen sind ohne Plus möglich.
    static let gratisPositionen = 10

    static let config = AppConfig(
        id: appID,
        displayName: "Depotlupe",
        theme: theme,
        freeScans: gratisDokumente,
        subscriptions: SubscriptionConfig(
            yearlyID: "depotlupe.plus.yearly",
            monthlyID: "depotlupe.plus.monthly",
            // Kein Wochenabo (Messlatte Nr. 23).
            weeklyID: nil,
            trialDays: 7,
            // Nur Beispielpreise für Bildschirmfotos (Annahme SOLL.md §5: 2,99 €/Monat, 19,99 €/Jahr).
            sampleYearlyPrice: 19.99,
            sampleMonthlyPrice: 2.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/depotlupe/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/depotlupe/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    /// Ehrliche Bezahlseite: was gratis bleibt, steht in der ersten Spalte.
    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "pencil", text: T("paywall.b.manual"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "book", text: T("paywall.b.glossary"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "list.bullet", text: T("paywall.b.positions"), freeValue: "10", premiumValue: "∞"),
            PaywallBenefit(systemImage: "doc.viewfinder", text: T("paywall.b.documents"), freeValue: "3", premiumValue: "∞"),
            PaywallBenefit(systemImage: "eurosign", text: T("paywall.b.costs")),
            PaywallBenefit(systemImage: "gauge.with.needle", text: T("paywall.b.allowance")),
            PaywallBenefit(systemImage: "calendar", text: T("paywall.b.calendar")),
            PaywallBenefit(systemImage: "square.and.arrow.up", text: T("paywall.b.export"))
        ],
        symbol: "doc.text.magnifyingglass",
        freeNote: T("paywall.free")
    )

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("disclaimer.first"),
                kind: .info(systemImage: "doc.text.magnifyingglass", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "land", title: T("q.land.title"), subtitle: T("q.land.sub"),
                kind: .choice([
                    OnboardingOption("de", title: T("land.de")),
                    OnboardingOption("at", title: T("land.at")),
                    OnboardingOption("ch", title: T("land.ch"))
                ])
            ),
            OnboardingQuestion(
                id: "erfahrung", title: T("q.exp.title"),
                kind: .choice([
                    OnboardingOption("neu", title: T("q.exp.new"), systemImage: "leaf"),
                    OnboardingOption("einige", title: T("q.exp.some"), systemImage: "calendar"),
                    OnboardingOption("lange", title: T("q.exp.long"), systemImage: "clock")
                ])
            ),
            OnboardingQuestion(
                id: "ziel", title: T("q.goal.title"), subtitle: T("q.goal.sub"),
                kind: .choice([
                    OnboardingOption("kosten", title: T("q.goal.costs"), systemImage: "eurosign"),
                    OnboardingOption("freibetrag", title: T("q.goal.allowance"), systemImage: "gauge.with.needle"),
                    OnboardingOption("ausschuettungen", title: T("q.goal.payouts"), systemImage: "calendar"),
                    OnboardingOption("ueberblick", title: T("q.goal.overview"), systemImage: "list.bullet.rectangle")
                ])
            )
        ]
    }

    /// Antworten des Fragebogens speichern (nur auf diesem iPhone).
    static func apply(_ answers: OnboardingAnswers, defaults: UserDefaults = .standard) {
        let land = Steuerland(rawValue: answers["land"] ?? "") ?? .de
        defaults.set(land.rawValue, forKey: Steuerland.key)
        defaults.set(answers["erfahrung"] ?? "", forKey: DepotEinstellung.erfahrungKey)
        defaults.set(answers["ziel"] ?? "", forKey: DepotEinstellung.zielKey)
    }
}

/// Wer darf Plus-Bereiche sehen? Abo, oder Beispiel-Depot für Bildschirmfotos (`-seedDemo YES`).
enum Zugang {
    @MainActor
    static func plus(_ core: CoreServices) -> Bool {
        core.purchases.hasAccess || UserDefaults.standard.bool(forKey: "seedDemo")
    }
}
