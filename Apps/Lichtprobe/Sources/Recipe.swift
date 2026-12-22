import SwiftUI
import PhotoCore

/// Das „Rezept“ dieser App: alles, was sie vom Kern unterscheidet. Lichtprobe prüft Fotos auf dem Gerät
/// (Vision + Core Image) und richtet sie. Es wird nichts übertragen, kein KI-Server, kein Konto.
enum AppRecipe {
    static let appID = "lichtprobe"
    /// Anzeigename an einer Stelle (Name wird nach SOLL.md Nachtrag 19:50 mit Astra geprüft, ggf. ersetzt).
    static let displayName = "Gradino"

    /// Grundstil „Stufenlicht“ v2 (Projektstandard leicht); Aufbau-Variante siehe APP.md.
    static let theme: Theme = {
        var theme = baseTheme
        theme.system = .premium
        return theme
    }()

    private static let baseTheme = Theme(
        accent: Farbe.knopf,
        accentSecondary: Farbe.cyan,
        onAccent: Farbe.aufKnopf,
        fontDesign: .default,
        cornerRadius: 20,
        scanSymbol: "viewfinder",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .quiet,
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .straightToScan,
            paywall: .calm,
            discovery: .checklist,
            captureFrame: .none,
            roadmap: .stepper,
            privacyLine: .belowTitle
        )
    )

    /// Wird beim Sprachwechsel neu gebaut, darum keine feste Größe.
    static var config: AppConfig { AppConfig(
        id: appID,
        displayName: displayName,
        theme: theme,
        // Die Wochen-Grenze (5 Befunde) führt die App selbst (Wochenkontingent), der Kern zählt nicht mit.
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "lichtprobe.voll.yearly",
            monthlyID: "lichtprobe.voll.monthly",
            weeklyID: nil,
            trialDays: 0,
            oneTime: OneTimeOffers(lifetimeID: "lichtprobe.voll.lifetime", listedFirst: false),
            // NUR Platzhalter für Bildschirmfotos, keine Preis-Entscheidung (echte Preise liefert Apple, Entwurf in docs/store-texte.md).
            // Der Kern zeigt „Für immer“ im Beispiel fest mit 19,99 €; Jahr und Monat stehen hier im selben Verhältnis wie im Entwurf,
            // damit der Einmalkauf auf dem Bild nicht billiger aussieht als ein Jahr.
            sampleYearlyPrice: 9.99,
            sampleMonthlyPrice: 1.59
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/lichtprobe/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/lichtprobe/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        texts: kernTexte
    ) }

    /// Texte des Kerns in der gewählten Sprache. Der Kern selbst folgt nur der Sprache, mit der die App gestartet wurde;
    /// darum liest die App dessen Übersetzung direkt und gibt sie als eigenen Wortlaut mit. Dazu kommen Sätze, die hier anders lauten müssen.
    static var kernTexte: [String: String] {
        var alle = kernUebersetzung(AppSprache.code)
        alle["onboarding.counter"] = " " // nur eine Seite: „1 von 1“ sagt nichts
        alle["onboarding.price.nofree"] = T("kern.preis")
        alle["onboarding.price.nofree.unknown"] = T("kern.preis.offen")
        alle["paywall.restore"] = T("kern.wiederherstellen")
        alle["paywall.terms"] = T("kern.bedingungen")
        alle["paywall.privacy"] = T("kern.datenschutz")
        alle["paywall.calm.cancel"] = T("kern.kuendigen")
        alle["paywall.pending.message"] = T("kern.wartet")
        alle["plan.perWeek"] = T("kern.proWoche")
        alle["plan.cheaperPerMonth"] = T("kern.guenstiger")
        return alle
    }

    static func kernUebersetzung(_ sprache: String) -> [String: String] {
        guard let kern = Bundle.main.url(forResource: "PhotoCore_PhotoCore", withExtension: "bundle").flatMap({ Bundle(url: $0) }),
              let datei = kern.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: sprache),
              let texte = NSDictionary(contentsOf: datei) as? [String: String] else { return [:] }
        return texte
    }

    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "viewfinder", text: T("paywall.b.befund"), freeValue: T("paywall.b.befund.free"), premiumValue: "∞"),
            PaywallBenefit(systemImage: "square.and.arrow.down", text: T("paywall.b.export"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "film", text: T("paywall.b.serie")),
            PaywallBenefit(systemImage: "archivebox", text: T("paywall.b.archiv"), freeValue: "✓", premiumValue: "✓")
        ],
        symbol: "viewfinder",
        freeNote: T("paywall.free")
    ) }

    /// Befunde pro Woche ohne Voll (SOLL.md Abschnitt 3).
    static let gratisProWoche = 5
    /// Höchstzahl Fotos einer Serie.
    static let serieMax = 50

    static var questions: [OnboardingQuestion] {
        [
            // Eine Seite mit einem echten Ergebnis der App (links Original, rechts gerichtet). Keine Frage: Die Antwort hätte nichts geändert.
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .showcase(imageName: "begruessung.jpg", lines: [
                    ShowcaseLine(T("befund.horizont"), detail: T("q.welcome.horizont", 2.5.oneDecimal), systemImage: "water.waves"),
                    ShowcaseLine(T("befund.dunkel"), detail: T("q.welcome.dunkel"), systemImage: "sun.max"),
                    ShowcaseLine(T("q.welcome.stufen"), detail: T("q.welcome.stufen.text"), systemImage: "rectangle.split.3x1")
                ], footnote: T("q.welcome.b3"))
            )
        ]
    }
}
