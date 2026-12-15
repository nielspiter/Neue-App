import SwiftUI
import UIKit
import PhotoCore

/// Sichtbarer Name der App. „Folenda“ (blinde Einigung Claude + Astra, 14.12.2026).
/// Gegenstück: `APP_DISPLAY_NAME` in Config/Base.xcconfig (Name auf dem Home-Bildschirm). Sonst steht der Name nirgends.
enum AppBrand {
    static let displayName = "Folenda"
}

/// Rezept der App: Aussehen, Abo, Bezahlseite, Fragebogen.
/// Aufbau-Variante (APP.md): classic · counter · rows · links · straightToScan · calm · calm · portrait · stepper ·
/// filled · block/solid · grouped · serif/semibold.
enum AppRecipe {
    /// Kennung für den Kern (Speicher-Schlüssel, Bezahlseite). KI-Auslesen (Proxy-Rezept) kommt in einer späteren Runde.
    static let appID = "hausakte"

    static let theme: Theme = Theme(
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

    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "doc.on.doc", text: T("paywall.b.unlimited"),
                           freeValue: "\(DocStore.freeDocuments)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "calendar", text: T("paywall.b.deadlines")),
            PaywallBenefit(systemImage: "lock", text: T("paywall.b.local")),
            PaywallBenefit(systemImage: "nosign", text: T("paywall.b.nowatermark"))
        ],
        symbol: "archivebox",
        freeNote: T("paywall.free", DocStore.freeDocuments)
    ) }

    /// Kurz: Begrüßung und eine Frage, dann öffnet sich gleich die Kamera (Einstieg `straightToScan`).
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title", AppBrand.displayName), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "archivebox", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "first", title: T("q.first.title"),
                kind: .choice([
                    OnboardingOption("ids", title: T("q.first.ids"), systemImage: "person.text.rectangle"),
                    OnboardingOption("insurance", title: T("q.first.insurance"), systemImage: "doc.text"),
                    OnboardingOption("home", title: T("q.first.home"), systemImage: "house"),
                    OnboardingOption("receipt", title: T("q.first.receipt"), systemImage: "cart")
                ])
            )
        ]
    }
}

/// Grundstil „Klammer“ (Design Platz 1, Runde 2, `entwuerfe/claude-v2`, Stil K): weißer Grund, abgestufte graue Flächen
/// ohne Rahmen, Amethyst-Tönung nur für die eine Hauptkarte je Bildschirm, Amethyst als einzige Akzentfarbe,
/// Fristrot nur für dringende Fristen und „Bitte eintragen“. Alle Farben nur hier.
enum Palette {
    /// Grund jedes Bildschirms.
    static let paper = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Graue Fläche für Listen, Mappen und Felder (ohne Rahmen).
    static let surface = dynamic(0xF6F7F9, 0x16171C)
    /// Weiße Karte auf Flächen (z. B. Zitat in der Hauptkarte, Knopf auf Tönung).
    static let card = dynamic(0xFFFFFF, 0x1E1F25)
    static let ink = dynamic(0x16171C, 0xF2F3F5)
    static let onInk = dynamic(0xFFFFFF, 0x0B0B0F)
    static let sub = dynamic(0x6B7280, 0x9CA3AF)
    static let hair = dynamic(0xECEDF0, 0x2A2C33)
    /// Amethyst: einzige Akzentfarbe (Knöpfe, Klammer, aktive Stellen).
    static let tab = dynamic(0x9A3BD9, 0xC58BF2)
    static let onTab = dynamic(0xFFFFFF, 0x1A0E24)
    /// Fristrot: nur für dringende Fristen und „Bitte eintragen“.
    static let warn = dynamic(0xD92D45, 0xFF6B7F)
    static let ok = dynamic(0x1E8A5A, 0x5BD69B)
    /// Amethyst-Tönung: nur für die eine Hauptkarte je Bildschirm.
    static let tint = dynamic(0xF5ECFD, 0x2A1838)
    /// Ausgeschalteter Knopf.
    static let off = dynamic(0xECEDF0, 0x24252B)

    static let radius: CGFloat = 20
    static let rule: CGFloat = 1

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}
