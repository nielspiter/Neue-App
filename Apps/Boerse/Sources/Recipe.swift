import SwiftUI
import PhotoCore

/// Das „Rezept“ dieser App: alles, was sie vom Kern unterscheidet. Belego liest Wertpapier-Abrechnungen auf dem Gerät
/// (Apple Vision) und erklärt das eigene Depot: Kosten, Freibetrag, Ausschüttungen, Streuung. Keine Anlage- oder Steuerberatung.
enum AppRecipe {
    static let appID = "depot"

    /// Strenge Gestaltung (`system = .premium`). Aufbau-Variante (Vorschlag, siehe `APP.md`):
    /// quiet · segments · rows · links · planThenMain · calm · beam · portrait · stepper · filled · capsule/solid · grouped · rounded/semibold.
    static let theme: Theme = {
        var theme = baseTheme
        theme.system = .premium
        return theme
    }()

    private static let baseTheme = Theme(
        accent: stil.taste,
        accentSecondary: stil.pruefen,
        onAccent: stil.aufTaste,
        fontDesign: .default,
        cornerRadius: stil.radiusKarte,
        scanSymbol: "doc.viewfinder",
        surface: .filled,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .semibold,
        layout: LayoutVariants(
            // Leiste ohne Überstand: Der Knopf „Erfassen“ verdeckt keinen Inhalt.
            shell: .quiet,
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
        displayName: "Belego",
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
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/belego/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/belego/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    /// Ehrliche Bezahlseite: was gratis bleibt, steht in der ersten Spalte.
    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "doc.viewfinder", text: T("paywall.b.documents"), freeValue: String(gratisDokumente), premiumValue: T("paywall.unlimited")),
            PaywallBenefit(systemImage: "list.bullet", text: T("paywall.b.positions"), freeValue: String(gratisPositionen), premiumValue: T("paywall.unlimited")),
            PaywallBenefit(systemImage: "eurosign", text: T("paywall.b.taxes")),
            PaywallBenefit(systemImage: "calendar", text: T("paywall.b.extra")),
            PaywallBenefit(systemImage: "pencil", text: T("paywall.b.hand"), freeValue: haken)
        ],
        symbol: "doc.text.magnifyingglass"
    ) }

    /// Steht in der Tabelle für „enthalten“ und wird dort als Haken gezeichnet.
    static let haken = "✓"

    /// Die eine Frage nach der Begrüßung; alles Weitere erklärt die App dort, wo es gebraucht wird.
    static var fragen: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "land", title: T("q.land.title"), subtitle: T("q.land.sub"),
                kind: .choice([
                    OnboardingOption("de", title: T("land.de")),
                    OnboardingOption("at", title: T("land.at")),
                    OnboardingOption("ch", title: T("land.ch"))
                ])
            )
        ]
    }

    /// Antworten des Fragebogens speichern (nur auf diesem iPhone).
    static func apply(_ answers: OnboardingAnswers, defaults: UserDefaults = .standard) {
        let land = Steuerland(rawValue: answers["land"] ?? "") ?? .de
        defaults.set(land.rawValue, forKey: Steuerland.key)
    }
}

/// Wer darf Plus-Bereiche sehen? Abo, oder Beispiel-Depot für Bildschirmfotos (`-seedDemo YES`).
enum Zugang {
    @MainActor
    static func plus(_ core: CoreServices) -> Bool {
        if Foto.schalter("shotOhnePlus") { return false }
        return core.purchases.hasAccess || UserDefaults.standard.bool(forKey: "seedDemo")
    }

    /// Das Beispieldepot zeigt, was Plus kann; mit dem ersten eigenen Beleg endet das.
    @MainActor
    static func plus(_ core: CoreServices, _ positionen: [Position]) -> Bool {
        plus(core) || positionen.contains(where: \.beispiel)
    }
}
