import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Jagd-Karte hat keine Foto-Auswertung: Der Kern liefert Fragebogen, Bezahlseite, Abo und Menüleiste.
enum AppRecipe {
    static let appID = "jagdkarte"

    /// Grundstil „Windkarte“ (25.12.2026): das Revier als gezeichnetes Bild mit Witterungsfahnen trägt jede Seite. Kühles Kartengrün als Grund,
    /// Fichten-Tinte für Text und den einen Hauptknopf je Seite, Ampelfarben nur für den Wind, Gelb nur für Büchsenlicht.
    ///
    /// Tinte für Knöpfe, Zeichen und Linien: hell fast schwarzes Fichtengrün, dunkel gedämpftes Weiß, das in der Dämmerung nicht blendet.
    static let ink = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0xDC / 255, green: 0xE5 / 255, blue: 0xDF / 255, alpha: 1)
        : UIColor(red: 0x13 / 255, green: 0x20 / 255, blue: 0x1A / 255, alpha: 1) })
    /// Schrift auf `ink`-Flächen (Hauptknopf).
    static let onInk = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x12 / 255, green: 0x1A / 255, blue: 0x16 / 255, alpha: 1)
        : UIColor(red: 0xFF / 255, green: 0xFF / 255, blue: 0xFF / 255, alpha: 1) })
    /// Feine Trennlinie.
    static let hairline = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x2A / 255, green: 0x36 / 255, blue: 0x30 / 255, alpha: 1)
        : UIColor(red: 0xDB / 255, green: 0xE4 / 255, blue: 0xDE / 255, alpha: 1) })
    /// Grund aller Seiten, kühl wie eine gedruckte Wanderkarte.
    static let page = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x0D / 255, green: 0x13 / 255, blue: 0x11 / 255, alpha: 1)
        : UIColor(red: 0xF2 / 255, green: 0xF6 / 255, blue: 0xF3 / 255, alpha: 1) })
    /// Felder, die auf der Karte oder dem Grund liegen.
    static let card = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x17 / 255, green: 0x20 / 255, blue: 0x1C / 255, alpha: 1)
        : UIColor(red: 0xFF / 255, green: 0xFF / 255, blue: 0xFF / 255, alpha: 1) })
    /// Gelände außerhalb des Reviers.
    static let ground = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x12 / 255, green: 0x1A / 255, blue: 0x17 / 255, alpha: 1)
        : UIColor(red: 0xE6 / 255, green: 0xEF / 255, blue: 0xE9 / 255, alpha: 1) })
    /// Fläche des Reviers.
    static let land = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x1F / 255, green: 0x35 / 255, blue: 0x29 / 255, alpha: 1)
        : UIColor(red: 0xD3 / 255, green: 0xE6 / 255, blue: 0xD6 / 255, alpha: 1) })
    /// Windfäden über dem Gelände.
    static let windLine = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x3A / 255, green: 0x4C / 255, blue: 0x42 / 255, alpha: 1)
        : UIColor(red: 0xB9 / 255, green: 0xCB / 255, blue: 0xC0 / 255, alpha: 1) })
    /// Nacht im Lichtband.
    static let night = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x26 / 255, green: 0x33 / 255, blue: 0x2D / 255, alpha: 1)
        : UIColor(red: 0x22 / 255, green: 0x33 / 255, blue: 0x2B / 255, alpha: 1) })
    /// Dämmerung im Lichtband.
    static let twilight = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x6B / 255, green: 0x53 / 255, blue: 0x12 / 255, alpha: 1)
        : UIColor(red: 0xC9 / 255, green: 0x9A / 255, blue: 0x2E / 255, alpha: 1) })
    static let cardRadius: CGFloat = 20
    static let good = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0.44, green: 0.85, blue: 0.62, alpha: 1) : UIColor(red: 0x00 / 255, green: 0x47 / 255, blue: 0x2E / 255, alpha: 1) })
    static let borderline = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0.98, green: 0.78, blue: 0.33, alpha: 1) : UIColor(red: 0xA2 / 255, green: 0x68 / 255, blue: 0x00 / 255, alpha: 1) })
    static let bad = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 1.0, green: 0.45, blue: 0.47, alpha: 1) : UIColor(red: 0xAD / 255, green: 0x0A / 255, blue: 0x22 / 255, alpha: 1) })

    /// Feine Linie unausgewählter Auswahl-Knöpfe (Designprüfung D6).
    static let chipLine = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x45 / 255, green: 0x55 / 255, blue: 0x4C / 255, alpha: 1) : UIColor(red: 0xC3 / 255, green: 0xD0 / 255, blue: 0xC8 / 255, alpha: 1) })

    /// Gesperrter Knopf: graue Fläche, dunkle Schrift (Kontrast hell 5,5:1, dunkel 6:1).
    static let disabledFill = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x2C / 255, green: 0x2D / 255, blue: 0x31 / 255, alpha: 1) : UIColor(red: 0xDD / 255, green: 0xDF / 255, blue: 0xE3 / 255, alpha: 1) })
    static let disabledText = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0xB0 / 255, green: 0xB2 / 255, blue: 0xB8 / 255, alpha: 1) : UIColor(red: 0x50 / 255, green: 0x53 / 255, blue: 0x5A / 255, alpha: 1) })
    /// Büchsenlicht im Lichtband, die einzige gelbe Fläche der App.
    static let light = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0xC9 / 255, green: 0x9A / 255, blue: 0x1A / 255, alpha: 1)
        : UIColor(red: 0xFF / 255, green: 0xC4 / 255, blue: 0x00 / 255, alpha: 1) })

    /// Farben der Witterungsfahne, dunkel aufgehellt, damit sie auf der Nachtkarte sichtbar bleiben.
    static let flagGood = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x70 / 255, green: 0xD9 / 255, blue: 0x9E / 255, alpha: 1)
        : UIColor(red: 0x1F / 255, green: 0x6B / 255, blue: 0x4A / 255, alpha: 1) })
    /// Knapp.
    static let flagBorderline = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0xFA / 255, green: 0xC7 / 255, blue: 0x54 / 255, alpha: 1)
        : UIColor(red: 0xB2 / 255, green: 0x72 / 255, blue: 0x00 / 255, alpha: 1) })
    /// Passt nicht.
    static let flagBad = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0xFF / 255, green: 0x73 / 255, blue: 0x78 / 255, alpha: 1)
        : UIColor(red: 0xC6 / 255, green: 0x28 / 255, blue: 0x28 / 255, alpha: 1) })

    static func flagColor(_ fit: WindFit) -> Color {
        switch fit {
        case .good: return flagGood
        case .borderline: return flagBorderline
        case .bad: return flagBad
        case .unknown: return .readableSecondary
        }
    }

    static func color(_ fit: WindFit) -> Color {
        switch fit {
        case .good: return good
        case .borderline: return borderline
        case .bad: return bad
        case .unknown: return .readableSecondary
        }
    }

    /// Aufbau-Variante (Vorschlag für `docs/VARIANTEN.md`, Abstand 8 von 15 zu jeder vergebenen Zeile):
    /// dock · segments · tiles · mittig · planThenMain · comparison · calm · none · cards · outlined · capsule, solid · grouped · default, bold
    /// (Knopf-Form/-Füllung am 14.12. auf Projektstandard Design umgestellt; Abstand zu `docs/VARIANTEN.md` neu prüfen).
    /// Strenge Gestaltung (`system = .premium`) wie alle neuen Apps (Handbuch Schritt 6).
    static let theme: Theme = {
        var theme = Theme(
            accent: AppRecipe.ink,
            // Gleiche Tinte statt Gelb: der Kern zeichnet Kopf und Symbol sonst als Verlauf von Schwarz nach Gold.
            accentSecondary: AppRecipe.ink,
            onAccent: AppRecipe.onInk,
            fontDesign: .default,
            cornerRadius: 20,
            scanSymbol: "plus",
            surface: .outlined,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .grouped,
            headingWeight: .bold,
            layout: LayoutVariants(
                shell: .dock,
                onboardingProgress: .segments,
                onboardingOptions: .tiles,
                onboardingCentered: false,
                entry: .planThenMain,
                // Tabelle „Gratis gegen Premium“: die App ist gratis nutzbar, der Unterschied muss genau dastehen.
                paywall: .comparison,
                discovery: .calm,
                captureFrame: .none,
                roadmap: .cards
            )
        )
        theme.system = .premium
        theme.page = AppRecipe.page
        theme.typeface = Theme.Typeface(regular: JKFont.regular, strong: JKFont.strong)
        return theme
    }()

    /// Gratis bleibt: ein Revier und so viele Einrichtungen; Strecke und Sichtungen sind nie begrenzt.
    static let freeReviere = 1
    static let freeFacilities = 8

    /// Eigene Wortlaute für Kern-Texte: Hier gibt es keine „Auswertungen“, der Satz unter dem Knopf nennt darum, was gratis ist.
    static var coreTexts: [String: String] {
        [
            "onboarding.price.nofree": T("core.price"),
            "onboarding.price.nofree.trial": T("core.price.trial"),
            "onboarding.price.nofree.unknown": T("core.price.unknown")
        ]
    }

    /// Berechnet statt gespeichert: Texte folgen der Sprachwahl.
    static var config: AppConfig { AppConfig(
        id: appID,
        displayName: "VentoMap",
        theme: theme,
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "jagdkarte.premium.yearly",
            monthlyID: "jagdkarte.premium.monthly",
            // Kein Wochenabo (Messlatte Nr. 23).
            weeklyID: nil,
            trialDays: 7,
            // Nur für Bildschirmfotos im Simulator; echte Preise kommen von Apple (APP.md).
            sampleYearlyPrice: 22.99,
            sampleMonthlyPrice: 2.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/jagdkarte/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/jagdkarte/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        texts: coreTexts,
        usesAI: false
    ) }

    /// Inhalt für `PremiumView` (eigene Bezahlseite der App); der Kern verlangt ihn beim Start.
    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "map", text: T("paywall.b.unlimited")),
            PaywallBenefit(systemImage: "chart.bar", text: T("paywall.b.wind")),
            PaywallBenefit(systemImage: "square.and.arrow.up", text: T("paywall.b.export"))
        ],
        symbol: "map",
        freeNote: T("paywall.free")
    ) }

    /// Fragebogen nur Begrüßung: Bundesland- und Rollen-Frage hatten keine Wirkung (Prüfung P6, Nachprüfung R2) und kommen erst mit geprüften Jagdzeiten zurück.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                // Statt Häkchen das Ergebnis selbst: `WelcomeHero` zeigt ein Beispiel-Revier mit Wind.
                kind: .info(systemImage: "map", bullets: [])
            )
        ]
    }
}
