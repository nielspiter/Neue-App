import SwiftUI
import StoreKit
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
        accent: Farbe.akzent,
        accentSecondary: Farbe.akzent,
        onAccent: Farbe.aufAkzent,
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
            sampleYearlyPrice: 24.99,
            sampleMonthlyPrice: 3.99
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

    /// Der Kern verlangt den Inhalt seiner eigenen Bezahlseite. Gezeigt wird sie nicht, sondern `VollSeite`.
    static var paywall: PaywallContent {
        PaywallContent(headline: T("paywall.headline"), subheadline: T("paywall.b.befund"), benefits: [], freeNote: T("paywall.free"))
    }

    /// Nur für Bildschirmfotos, wie die beiden Abo-Preise oben.
    static let beispielFuerImmer = 49.99

    /// Was nach „Käufe wiederherstellen“ zu sagen ist. Wer selbst abbricht, bekommt keine Meldung; ohne Verbindung steht nie „nichts gefunden“.
    static func wiederhergestellt(_ ausgang: Purchases.RestoreOutcome) -> String? {
        switch ausgang {
        case .restored: return T("profil.wiederhergestellt")
        case .notFound: return T("profil.nichtsGefunden")
        case .unreachable: return T("profil.offline")
        case .cancelled: return nil
        }
    }

    /// „Abo verwalten“ nur, wenn es eines geben kann: Nach dem Einmalkauf ohne laufendes Abo führt es ins Leere.
    static func zeigtAboVerwalten(einmalkauf: Bool, aboLaeuft: Bool) -> Bool { !einmalkauf || aboLaeuft }

    /// Läuft gerade ein Monats- oder Jahresabo? (Der Kern unterscheidet nur „frei“ und „Einmalkauf“.)
    static func aboLaeuft() async -> Bool {
        let abos = config.subscriptions.subscriptionIDs
        for await kauf in StoreKit.Transaction.currentEntitlements {
            if case .verified(let t) = kauf, t.revocationDate == nil, abos.contains(t.productID) { return true }
        }
        return false
    }

    /// Befunde pro Woche ohne Voll (SOLL.md Abschnitt 3).
    static let gratisProWoche = 5
    /// Beispielfoto auf dem Start und beim Ausprobieren: Hochformat, 2 Stufen zu dunkel, 2,5° schief.
    static let beispielFoto = "meer"
    /// Dasselbe Meer für die neue Gestaltung: ebenso dunkel, aber mit tiefen Schatten und kräftiger Farbe statt grau.
    static let beispielFotoNeu = "meer-satt"
    /// Was Start und „Mit Beispielfoto ausprobieren“ gerade zeigen: immer dasselbe Foto.
    static var beispielFotoGezeigt: String {
        LookVariant.shown(UserDefaults.standard.string(forKey: LookVariant.storageKey) ?? "") == .bold ? beispielFotoNeu : beispielFoto
    }
    /// Höchstzahl Fotos einer Serie.
    static let serieMax = 50
}
