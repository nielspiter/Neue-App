import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Jagd-Karte hat keine Foto-Auswertung: Der Kern liefert Fragebogen, Bezahlseite, Abo und Menüleiste.
enum AppRecipe {
    static let appID = "jagdkarte"

    /// Grundstil „Dein Geruch auf der Karte“ (Meisterentwurf 25.12.2026): Weiß, fast schwarze Schrift, Gelb heißt Büchsenlicht und sonst nichts.
    /// Farbe trägt sonst allein der Wind (passt, knapp, passt nicht), immer mit Zeichen oder Wort. Kein Grün als Grund.
    private static func tone(_ light: UInt32, _ dark: UInt32) -> Color {
        func color(_ hex: UInt32) -> UIColor {
            UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        }
        let day = color(light), night = color(dark)
        return Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? night : day })
    }

    /// Schrift, Linien und Hauptknopf.
    static let ink = tone(0x111214, 0xF2F4F5)
    /// Schrift auf `ink`-Flächen (Hauptknopf).
    static let onInk = tone(0xFFFFFF, 0x111214)
    /// Fläche von Hauptknopf und Plus. Nachts etwas gedämpft, damit sie auf dem Ansitz nicht blendet.
    static let action = tone(0x111214, 0xD2D6DB)
    /// Schrift auf `action`.
    static let onAction = tone(0xFFFFFF, 0x0B0B0F)
    /// Nebentext.
    static let muted = tone(0x5C6370, 0xA6ABB5)
    /// Feine Trennlinie.
    static let hairline = tone(0xE7E9ED, 0x26282F)
    /// Grund aller Seiten.
    static let page = tone(0xFFFFFF, 0x0B0B0F)
    /// Felder, die über der Karte schweben.
    static let card = tone(0xFFFFFF, 0x17181D)
    /// Ruhige Fläche: Auswahlpillen, zweiter Knopf, Kartenbild ohne Netz.
    static let soft = tone(0xF3F5F7, 0x1B1D23)
    /// Gewähltes Feld in einem grauen Streifen.
    static let segment = tone(0xFFFFFF, 0x363A43)
    /// Zweite Zeile eines Sitzes auf der Karte.
    static let caption = tone(0x3F4650, 0xC3C8D0)
    /// Kranz der Windrose, Rest des Lichtbands.
    static let ring = tone(0xDDE1E5, 0x33363E)
    /// Blasser Umriss und nicht gewählter Kreis.
    static let other = tone(0x9AA1AD, 0x7C8390)
    /// Büchsenlicht. Gelb nur als Fläche, nie als Schrift; nachts gedämpft.
    static let yellow = tone(0xFFC700, 0xD9A900)
    /// Marken auf Gelb, hell und dunkel gleich.
    static let onYellow = tone(0x111214, 0x111214)
    /// Nach dem Büchsenlicht.
    static let night = tone(0x3A3E49, 0x3A3E49)
    static let cardRadius: CGFloat = 24

    /// Zustand als Schrift und Zeichen, auch auf der Karte lesbar (mindestens 4,5:1).
    static let good = tone(0x086A44, 0x4FD69A)
    static let borderline = tone(0x8F3A00, 0xFFAA55)
    static let bad = tone(0xA81330, 0xFF7083)
    /// Zustand als Fläche und Fahne, mit weißem Zeichen darauf.
    static let flagGood = tone(0x0F8655, 0x2FB579)
    static let flagBorderline = tone(0xBE5800, 0xE88A2E)
    static let flagBad = tone(0xCF2440, 0xF0586D)

    /// Gesperrter Knopf: graue Fläche, dunkle Schrift (Kontrast über 4,5:1, siehe Tests).
    static let disabledFill = tone(0xDDDFE3, 0x2C2D31)
    static let disabledText = tone(0x50535A, 0xB0B2B8)

    static func flagColor(_ fit: WindFit) -> Color {
        switch fit {
        case .good: return flagGood
        case .borderline: return flagBorderline
        case .bad: return flagBad
        case .unknown: return ink
        }
    }

    static func color(_ fit: WindFit) -> Color {
        switch fit {
        case .good: return good
        case .borderline: return borderline
        case .bad: return bad
        case .unknown: return muted
        }
    }

    /// Aufbau: eigene feste Leiste mit Plus (`TabStrip`), eigene Begrüßung und eigene Bezahlseite. Der Kern zeichnet davon nichts mehr,
    /// liefert aber Kauf, Fragebogen-Stand und Texte. `system = .premium` wie alle neuen Apps (Handbuch Schritt 6).
    static let theme: Theme = {
        var theme = Theme(
            accent: AppRecipe.ink,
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
                // Die Seite selbst zeichnet `WelcomeView`; der Kern braucht nur den Eintrag.
                kind: .info(systemImage: "map", bullets: [])
            )
        ]
    }
}
