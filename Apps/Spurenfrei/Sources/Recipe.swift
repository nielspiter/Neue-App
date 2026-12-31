import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "allergy"

    /// Grundstil Lauf 5, Entwurf „Beleg“ (Wahl 27.12., Punkt 4): kühlgrauer Grund, weißes Papier, eine flache
    /// Aktionsfarbe Petrol nur für Knöpfe und Verweise. Violett fällt weg (wirkte wie ein KI-Standardton, Nachprüfung
    /// Lauf 4). Farbe heißt sonst nur Urteil (Rot = Treffer, Gelb = Spuren, Blaugrau = kein Treffer; nie Grün).
    /// Lauf 9 (Küchenbeleg, Verbesserungen 2 und 7): hell Petrol #1F5A66 (Weiß darauf 7,7:1), dunkel Sand #E9CFA6
    /// (Schrift #1B1714 darauf 11,8:1) – kein Hellcyan mehr im Dunkeln (Mangel F15).
    /// Lauf 26 (AG12): dunkel gedämpftes, aufgehelltes Petrol #78AEB8 statt Sand – derselbe Markenton wie hell (der
    /// Hauptknopf wechselte im Dunkeln die Farbe). Schrift #1B1714 darauf 7,3:1, auf Leinen dunkel 7,0:1, auf Papier
    /// dunkel 5,7:1; Sättigung 0,35 (kein Hellcyan wie #62B8CC mit 0,52).
    static let petrolUI = PaletteValues.dynamic(0x1F5A66, darkPetrol)
    /// Lauf 26 (AG12): Petrol im Dunkelmodus (getestet).
    static let darkPetrol: UInt32 = 0x78AEB8
    static let petrol = Color(uiColor: petrolUI)

    /// Schrift auf dem Akzent: hell Weiß, dunkel warmes Fast-Schwarz.
    static let onPetrolUI = PaletteValues.dynamic(0xFFFFFF, 0x1B1714)
    static let onPetrol = Color(uiColor: onPetrolUI)

    /// Lauf 28 (AK14): Hauptknopf im Dunkeln kräftig gefüllt wie im Hellen – Petrol #237A89 mit weißer Schrift
    /// (5,0:1; Knopffläche zum dunklen Leinen #1E1A17 3,5:1). Das helle #78AEB8 mit dunkler Schrift wirkte wie
    /// deaktiviert (Bilder 8-ergebnis-dunkel y 828, 8-karte-dunkel y 265). Verweise und Symbole bleiben im hellen
    /// Petrol (`petrolUI`), das auf dunklem Grund lesbar ist; nur die großen Knöpfe tragen dieses Petrol.
    static let buttonPetrolUI = PaletteValues.dynamic(0x1F5A66, darkButtonPetrol)
    static let darkButtonPetrol: UInt32 = 0x237A89
    /// Lauf 28 (AK14): Schrift auf dem Hauptknopf – hell und dunkel Weiß.
    static let onButtonUI = PaletteValues.dynamic(0xFFFFFF, 0xFFFFFF)

    /// Lauf 28 (AK14): Gestaltung nur für die großen Knöpfe der App (`mainButtonStyle()`).
    static var buttonTheme: Theme {
        var copy = theme
        copy.accent = Color(uiColor: buttonPetrolUI)
        copy.accentSecondary = Color(uiColor: buttonPetrolUI)
        copy.onAccent = Color(uiColor: onButtonUI)
        return copy
    }

    static let theme = Theme(
        accent: petrol,
        accentSecondary: petrol,
        onAccent: onPetrol,
        // Monoschrift nur in app-eigenen Ansichten (Beleg-Kopf, Abgleich, Fuß): Der Kern kennt nur eine Schriftart.
        fontDesign: .default,
        cornerRadius: 14,
        scanSymbol: "text.viewfinder",
        surface: .outlined,
        // Knopf 56 hoch, Ecke 14 (Entwurf B) statt Kapsel.
        buttonShape: .rounded,
        buttonFill: .solid,
        // Kühlgrauer Grund wie im Entwurf (Kern: systemGroupedBackground #F2F2F7 statt #F4F6F8, siehe UEBERGABE).
        backdrop: .grouped,
        headingWeight: .bold,
        layout: LayoutVariants(
            // Flache Leiste mit Namen; die Kamera öffnet der Sucher auf „Prüfen“, kein Zusatzknopf.
            shell: .classic,
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .planThenPaywall,
            // Ruhige Bezahlseite (D9): ohne farbigen Kopf, mit Abbuchungstag und „was gratis bleibt“. Laut
            // docs/VARIANTEN.md (cznay1) mit eigener Farbe, Menüleiste und eigenem Einstieg erlaubt (anders als Wiederwert).
            paywall: .calm,
            // Foto der Packung, darüber wandert eine feine Linie Zeile für Zeile.
            discovery: .beam,
            captureFrame: .corners,
            roadmap: .timeline
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Spurenfrei",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "spurenfrei.premium.yearly",
            monthlyID: "spurenfrei.premium.monthly",
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/spurenfrei/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/spurenfrei/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: true,
        // Rückfrage bei „Alle Daten löschen“ nennt, was hier wirklich gelöscht wird (Prüfrunde 26.12., P7).
        texts: coreTexts
    )

    /// Eigene Wortlaute für Kern-Bildschirme (`CoreText.overrides`).
    /// Lauf 7 (D55, D48): „Prüfungen“ statt „Analysen“/„Auswertungen“ im Profil und unter dem Fragebogen.
    /// Lauf 7 (D40): Der Satz „Beispielpreise, nur für Bildschirmfotos.“ erscheint nur, wenn die Bezahlseite für
    /// Bildschirmfotos Beispielpreise zeigt (`-showPaywall YES` im Testbuild, nie im App Store). Leer kann der Kern-Text
    /// nicht gesetzt werden (leer = Standard), darum ein unsichtbarer Wortverbinder U+2060.
    static var coreTexts: [String: String] {
        [
            "settings.delete.message": T("delete.message"),
            "settings.freeLeft": T("core.freeLeft"),
            "onboarding.price": T("core.price"),
            "onboarding.price.trial": T("core.price.trial"),
            "onboarding.price.free": T("core.price.free"),
            "paywall.fine.sample": hiddenSampleNote
        ]
    }

    /// Unsichtbarer, nicht leerer Text (U+2060 WORD JOINER) für den Beispielpreis-Hinweis.
    static let hiddenSampleNote = "\u{2060}"

    /// Lauf 22 (Y2, Sicherheit): Zeichen oben auf der Bezahlseite – Zutatenliste im Sucher wie der Reiter „Prüfen“
    /// (vorher Schild mit Häkchen, las sich als Freigabe).
    static let paywallSymbol = "text.viewfinder"

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "text.viewfinder", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "person.text.rectangle.fill", text: T("paywall.b.card"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "arrow.triangle.2.circlepath", text: T("paywall.b.recheck"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "plus.circle.fill", text: T("paywall.b.custom"), freeValue: "✓", premiumValue: "✓")
        ],
        // Lauf 22 (Y2, Sicherheit): Zeichen der Bezahlseite wie der Reiter „Prüfen“, kein Schild mit Häkchen.
        symbol: AppRecipe.paywallSymbol,
        // Ruhige Bezahlseite (D9): „was gratis bleibt“ als eigener Satz über den Abos, der Untertitel bleibt kurz.
        freeNote: T("paywall.free", config.freeScans)
    )

    /// Angaben, die mit dem Foto an den Dienst gehen: nur die gewählte Art (Zutatenliste, Gericht, Speisekarte).
    /// Das Allergenprofil wird nicht mitgeschickt: Die KI liest nur den Text, der Abgleich läuft auf dem iPhone.
    static func scanContext(mode: CheckKind) -> [String: String] {
        switch mode {
        case .dish: return ["mode": "dish"]
        case .menu: return ["mode": "menu"]
        default: return ["mode": "label"]
        }
    }

    /// Ablauf je Art: eigener Titel, eigene Tipps und die Art als Hinweis an die KI. Kein Freitextfeld (es würde
    /// gesendet, aber nicht genutzt). Kleingedrucktes wird schärfer hochgeladen.
    static func scanConfig(mode: CheckKind = .label) -> ScanFlowConfig {
        let tips: [String]
        let title: String
        let steps: [String]
        switch mode {
        case .dish:
            title = T("scan.title.dish")
            tips = [T("scan.tip.dish.1"), T("scan.tip.dish.2")]
            steps = [T("scan.step.dish.1"), T("scan.step.dish.2"), T("scan.step.4")]
        case .menu:
            title = T("scan.title.menu")
            tips = [T("scan.tip.menu.1"), T("scan.tip.menu.2")]
            steps = [T("scan.step.menu.1"), T("scan.step.2"), T("scan.step.4")]
        default:
            title = T("scan.title")
            tips = [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")]
            steps = [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")]
        }
        let extras: [ExtraShot] = mode == .menu
            ? [ExtraShot(title: T("scan.extra.more"), hint: T("scan.extra.more.hint"))]
            : [ExtraShot(title: T("scan.extra.back"), hint: T("scan.extra.back.hint"))]
        return ScanFlowConfig(
            title: title,
            tips: tips,
            analyzingSteps: steps,
            extraShots: extras,
            consentNote: T("consent.note"),
            sendsFineDetail: mode != .dish,
            // FM1: Packung sofort nach dem ersten Foto auswerten. Ein zweites Foto wählt man vorher über „Weitere Fotos“
            // (Hinweis `scan.tip.3`); eine unvollständige Liste bleibt „unklar“ mit „Besseres Foto machen“.
            autoAnalyzeAfterFirstShot: mode == .label,
            context: { scanContext(mode: mode) }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_check", title: T("badge.first_check"), detail: T("badge.first_check.d"), systemImage: "text.viewfinder"),
        Badge(id: "checks_10", title: T("badge.checks_10"), detail: T("badge.checks_10.d"), systemImage: "list.bullet.clipboard.fill"),
        Badge(id: "checks_50", title: T("badge.checks_50"), detail: T("badge.checks_50.d"), systemImage: "checkmark.shield.fill"),
        Badge(id: "card", title: T("badge.card"), detail: T("badge.card.d"), systemImage: "person.text.rectangle.fill"),
        Badge(id: "recheck", title: T("badge.recheck"), detail: T("badge.recheck.d"), systemImage: "arrow.triangle.2.circlepath"),
        Badge(id: "abroad", title: T("badge.abroad"), detail: T("badge.abroad.d"), systemImage: "globe.europe.africa.fill"),
        Badge(id: "menu", title: T("badge.menu"), detail: T("badge.menu.d"), systemImage: "menucard.fill")
    ]

    /// Kurz vor dem ersten Foto: Begrüßung, eigene Allergene, Stärke (drei Seiten).
    static var questions: [OnboardingQuestion] {
        [
            // Begrüßung mit dem Markenzeichen statt Schild und Häkchen (Prüfrunde 26.12., Lauf 2, D7): ein angestrichenes
            // Etikett (Bild `welcome_label`, gezeichnet wie der Prüfbericht), zwei Ergebniszeilen, eine Fußzeile.
            // Der Datenschutz-Satz steht in der Zustimmung vor dem ersten Foto, nicht mehr hier.
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .showcase(imageName: "welcome_label", lines: [
                    ShowcaseLine(T("q.welcome.l1"), detail: T("q.welcome.l1.d"), systemImage: "highlighter"),
                    // Lauf 5 (Beleg): Spuren gestrichelt unterstrichen, bei schwerer Allergie rot, sonst gelb.
                    ShowcaseLine(T("q.welcome.l2"), detail: T("q.welcome.l2.d"), systemImage: "exclamationmark.triangle.fill")
                ], footnote: T("q.welcome.foot"))
            ),
            OnboardingQuestion(
                id: "allergens", title: T("q.allergens.title"), subtitle: T("q.allergens.sub"),
                kind: .multiChoice(Allergen.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title, subtitle: $0.examples, systemImage: $0.symbol)
                } + [OnboardingOption("none", title: T("q.allergens.none"), systemImage: "questionmark.circle")])
            ),
            OnboardingQuestion(
                id: "severity", title: T("q.severity.title"), subtitle: T("q.severity.sub"),
                // D10: ohne die mehrdeutigen Bildchen. Lauf 7 (D48): Stufen-Symbol (Zeiger steigt mit der Stärke).
                kind: .choice(Severity.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title, subtitle: $0.subtitle, systemImage: $0.levelSymbol)
                })
            )
        ]
    }
}

extension View {
    /// Lauf 28 (AK14): großer Hauptknopf der App – Stil des Kerns (`.primary`) mit dem Knopf-Petrol
    /// (`AppRecipe.buttonTheme`), im Dunkeln kräftig gefüllt mit weißer Schrift.
    func mainButtonStyle() -> some View {
        buttonStyle(.primary).environment(\.theme, AppRecipe.buttonTheme)
    }
}
