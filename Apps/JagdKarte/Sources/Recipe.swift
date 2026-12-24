import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Jagd-Karte hat keine Foto-Auswertung: Der Kern liefert Fragebogen, Bezahlseite, Abo und Menüleiste.
enum AppRecipe {
    static let appID = "jagdkarte"

    /// Grundstil „Warnlicht“ nach Projektstandard Design 23:25 (`koordination/DESIGN_STANDARD.md`, Stilregister): weiße/kühl-helle Grundlage,
    /// feine Karten, SF Pro; EIN Akzent Warnwesten-Gelb nur als Fläche (Markierung, Balken, Schild), nie als Schrift. Hauptknopf Schwarz.
    /// Frühere Fassung „Drückjagd-Signal“ (Orange, Anton, harte Rahmen) bleibt in `entwuerfe/v3/` erhalten.
    static let signal = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0xFF / 255, green: 0xD2 / 255, blue: 0x3F / 255, alpha: 1)
            : UIColor(red: 0xFF / 255, green: 0xC7 / 255, blue: 0x00 / 255, alpha: 1)
    })
    /// Helle Tönung des Akzents für Hintergründe von Markierungen.
    static let signalTint = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x2A / 255, green: 0x24 / 255, blue: 0x0C / 255, alpha: 1) : UIColor(red: 0xFF / 255, green: 0xF7 / 255, blue: 0xD6 / 255, alpha: 1) })
    /// Schrift auf Gelb: immer fast Schwarz (Kontrast über 12:1).
    static let onSignal = Color(red: 0x11 / 255, green: 0x12 / 255, blue: 0x14 / 255)
    /// Haupt-Tinte für Knöpfe, Zeichen und Linien: hell fast Schwarz, dunkel fast Weiß.
    static let ink = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0xF2 / 255, green: 0xF3 / 255, blue: 0xF5 / 255, alpha: 1)
            : UIColor(red: 0x11 / 255, green: 0x12 / 255, blue: 0x14 / 255, alpha: 1)
    })
    /// Schrift auf `ink`-Flächen (Hauptknopf).
    static let onInk = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(red: 0x11 / 255, green: 0x12 / 255, blue: 0x14 / 255, alpha: 1) : .white })
    /// Feine Linie #ECEDF0 (dunkel #26272C) und Kartenradius 20 nach Standard.
    static let hairline = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x26 / 255, green: 0x27 / 255, blue: 0x2C / 255, alpha: 1) : UIColor(red: 0xEC / 255, green: 0xED / 255, blue: 0xF0 / 255, alpha: 1) })
    static let cardRadius: CGFloat = 20
    static let good = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0.44, green: 0.85, blue: 0.62, alpha: 1) : UIColor(red: 0x00 / 255, green: 0x47 / 255, blue: 0x2E / 255, alpha: 1) })
    static let borderline = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0.98, green: 0.78, blue: 0.33, alpha: 1) : UIColor(red: 0xA2 / 255, green: 0x68 / 255, blue: 0x00 / 255, alpha: 1) })
    static let bad = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 1.0, green: 0.45, blue: 0.47, alpha: 1) : UIColor(red: 0xAD / 255, green: 0x0A / 255, blue: 0x22 / 255, alpha: 1) })

    /// Revierfläche in Vorschauen #E6F0E9 (dunkel #1E2B23) und deren Grund #F2F4F3 – Designprüfung D16, kein Creme.
    static let revierFill = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x1E / 255, green: 0x2B / 255, blue: 0x23 / 255, alpha: 1) : UIColor(red: 0xE6 / 255, green: 0xF0 / 255, blue: 0xE9 / 255, alpha: 1) })
    static let previewGround = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x1C / 255, green: 0x1C / 255, blue: 0x1E / 255, alpha: 1) : UIColor(red: 0xF2 / 255, green: 0xF4 / 255, blue: 0xF3 / 255, alpha: 1) })

    /// Feine Linie unausgewählter Auswahl-Knöpfe #D5DADD (Designprüfung D6).
    static let chipLine = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x3A / 255, green: 0x3C / 255, blue: 0x42 / 255, alpha: 1) : UIColor(red: 0xD5 / 255, green: 0xDA / 255, blue: 0xDD / 255, alpha: 1) })

    /// Gesperrter Knopf: graue Fläche, dunkle Schrift (Kontrast hell 5,5:1, dunkel 6:1).
    static let disabledFill = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x2C / 255, green: 0x2D / 255, blue: 0x31 / 255, alpha: 1) : UIColor(red: 0xDD / 255, green: 0xDF / 255, blue: 0xE3 / 255, alpha: 1) })
    static let disabledText = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0xB0 / 255, green: 0xB2 / 255, blue: 0xB8 / 255, alpha: 1) : UIColor(red: 0x50 / 255, green: 0x53 / 255, blue: 0x5A / 255, alpha: 1) })
    /// Büchsenlicht-Bogen und sein Punkt in der Erklärung.
    static let light = Color(red: 1, green: 0xC4 / 255, blue: 0)

    /// Farben der Geruchsfahne (Designprüfung D2): passt #1F6B4A, knapp #C98200, passt nicht #C62828.
    static func flagColor(_ fit: WindFit) -> Color {
        switch fit {
        case .good: return Color(red: 0x1F / 255, green: 0x6B / 255, blue: 0x4A / 255)
        case .borderline: return Color(red: 0xC9 / 255, green: 0x82 / 255, blue: 0x00 / 255)
        case .bad: return Color(red: 0xC6 / 255, green: 0x28 / 255, blue: 0x28 / 255)
        case .unknown: return Color.gray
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
                onboardingCentered: true,
                entry: .planThenMain,
                // Tabelle „Gratis gegen Premium“: die App ist gratis nutzbar, der Unterschied muss genau dastehen.
                paywall: .comparison,
                discovery: .calm,
                captureFrame: .none,
                roadmap: .cards
            )
        )
        theme.system = .premium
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

    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "map", text: T("paywall.b.reviere"), freeValue: "1", premiumValue: "∞"),
            PaywallBenefit(systemImage: "chair.lounge", text: T("paywall.b.facilities"), freeValue: "\(freeFacilities)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "chart.bar", text: T("paywall.b.wind")),
            PaywallBenefit(systemImage: "square.and.arrow.up", text: T("paywall.b.export")),
            PaywallBenefit(systemImage: "list.bullet", text: T("paywall.b.log"), freeValue: "∞", premiumValue: "∞")
        ],
        symbol: "map",
        freeNote: T("paywall.free")
    ) }

    /// Fragebogen nur Begrüßung: Bundesland- und Rollen-Frage hatten keine Wirkung (Prüfung P6, Nachprüfung R2) und kommen erst mit geprüften Jagdzeiten zurück.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "map", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            )
        ]
    }
}
