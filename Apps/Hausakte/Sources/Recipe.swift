import SwiftUI
import UIKit
import PhotoCore

/// Sichtbarer Name der App. „Folenda“ (blinde Einigung Claude + Astra, 14.12.2026).
/// Gegenstück: `APP_DISPLAY_NAME` in Config/Base.xcconfig (Name auf dem Home-Bildschirm). Sonst steht der Name nirgends.
enum AppBrand {
    static let displayName = "Folenda"
}

/// Rezept der App: Aussehen, Abo, Bezahlseite, Fragebogen.
/// Begrüßung, Bezahlseite und „Ich“ sind eigene Ansichten (`WelcomeView`, `FullAccessView`, `MeView`): Der Kern zeigt seine
/// Texte dort in der iPhone-Sprache und beschreibt Foto-Auswertungen durch einen KI-Dienst, die es in Folenda nicht gibt.
enum AppRecipe {
    /// Kennung für den Kern (Speicher-Schlüssel, Bezahlseite). Kein KI-Dienst: Alles läuft auf dem iPhone.
    static let appID = "hausakte"

    /// Kaufstand und Bezahlseite, einmal je App-Start.
    @MainActor static func core() -> CoreServices { CoreServices(config: config, paywall: paywall) }

    /// Schrift und Seitenfarbe gelten auch für alles, was der Kern zeichnet.
    static let theme: Theme = {
        var theme = base
        theme.typeface = Theme.Typeface(regular: "HankenGrotesk-Regular", strong: "HankenGrotesk-SemiBold")
        theme.page = Palette.paper
        return theme
    }()

    private static let base: Theme = Theme(
        accent: Palette.tab,
        accentSecondary: Palette.ink,
        onAccent: Palette.onTab,
        fontDesign: .default,
        cornerRadius: Palette.radius,
        scanSymbol: "doc.viewfinder",
        surface: .elevated,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .grouped,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .classic,
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .straightToScan,
            paywall: .calm,
            discovery: .calm,
            captureFrame: .portrait,
            roadmap: .stepper
        )
    )

    /// Gratis 15 Papiere und die Notfallmappe; „Voll“ als Jahresabo (9,99 €) oder einmalig (19,99 €, Einmalkauf kann der Kern).
    /// Kein Wochenabo, kein Monatsabo, kein Wasserzeichen (SOLL.md 11).
    static let config = AppConfig(
        id: appID,
        displayName: AppBrand.displayName,
        theme: theme,
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "hausakte.voll.yearly",
            monthlyID: nil,
            trialDays: 0,
            oneTime: OneTimeOffers(lifetimeID: "hausakte.voll.lifetime", listedFirst: false),
            sampleYearlyPrice: 9.99,
            sampleMonthlyPrice: 0
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/hausakte/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/hausakte/support.html")
        )
    )

    /// Der Kern verlangt einen Inhalt für seine Bezahlseite; gezeigt wird die eigene (`FullAccessView`).
    static var paywall: PaywallContent { PaywallContent(headline: T("paywall.headline"), benefits: []) }
}

/// Grundstil „Klammer“ (Entwurf 25.12.2026, BAU.md): kühler heller Grund, darauf nur echte Papiere. Violett heißt „lesen“:
/// Klammer und Scannen in der Leiste, dazu kleine Textknöpfe ohne Fläche (`textLink`), sonst nichts; Hauptknöpfe sind überall dunkel (Ausnahme: der Platz für „Voll“ auf der Bezahlseite). Rot nur für Fristen, die fehlen,
/// abgelaufen sind oder in höchstens sieben Tagen enden. Alle Farben nur hier.
enum Palette {
    /// Grund jedes Bildschirms.
    static let paper = dynamic(0xF6F7F9, 0x0B0B0F)
    /// Suchfeld.
    static let surface = dynamic(0xECEEF2, 0x23252C)
    /// Leiste, Gruppen, helle Pillen.
    static let card = dynamic(0xFFFFFF, 0x16171C)
    /// Text, Hauptknopf, Schalter an.
    static let ink = dynamic(0x16171C, 0xF2F3F5)
    static let onInk = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Nebentext, Suchtext, Nebenaktionen.
    static let quiet = dynamic(0x4A5060, 0xB9BFCC)
    /// Beschriftung von Zeilen.
    static let sub = dynamic(0x5F6675, 0x9CA3AF)
    static let hair = dynamic(0xE3E5EA, 0x2A2C33)
    /// Scannen in der Leiste.
    static let tab = dynamic(0x9A3BD9, 0xC58BF2)
    static let onTab = dynamic(0xFFFFFF, 0x1A0E24)
    /// Klammer.
    static let mark = dynamic(0x9A3BD9, 0xC58BF2)
    /// Grund der Klammer und gedrückter Antwortzeilen.
    static let tint = dynamic(0xF5ECFD, 0x2A1C38)
    static let warn = dynamic(0xCB2340, 0xFF6B7F)
    /// Gesperrter Hauptknopf.
    static let off = dynamic(0xE3E5EA, 0x23252C)
    static let onOff = dynamic(0x5A6070, 0x9CA3AF)
    /// Rand leerer Plätze und nicht gewählter Kreise.
    static let empty = dynamic(0x8B92A1, 0x8B92A1)
    static let radius: CGFloat = 20

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}
