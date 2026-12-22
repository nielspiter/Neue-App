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
    /// Kennung für den Kern (Speicher-Schlüssel, Bezahlseite). Kein KI-Dienst: Alles läuft auf dem iPhone.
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
        ),
        // Es gibt keine Gratis-Tage; der Standardsatz des Kerns verspräche welche.
        texts: ["paywall.calm.cancel": T("paywall.cancel")]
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

/// Grundstil „Klammer“ (überarbeitet 22.12.2026, design/Hausakte.md D3): kühler heller Grund, weiße Karten mit feinem
/// Rand. Violett steht nur für Klammer, Hauptknopf und aktiven Reiter, damit der Blick auf der Fundstelle landet.
/// Rot nur für dringende Fristen, Bernstein für Fehlendes. Alle Farben nur hier.
enum Palette {
    /// Grund jedes Bildschirms.
    static let paper = dynamic(0xF7F8FB, 0x0B0B0F)
    /// Kleine Flächen auf Karten und Grund (Etiketten, Chips).
    static let surface = dynamic(0xEDEFF4, 0x24262E)
    /// Karte mit Rand (`surfaceBox`).
    static let card = dynamic(0xFFFFFF, 0x16171C)
    static let ink = dynamic(0x16171C, 0xF2F3F5)
    static let onInk = dynamic(0xFFFFFF, 0x0B0B0F)
    static let sub = dynamic(0x646B79, 0x9CA3AF)
    /// Nebenaktionen und Zählungen („alle 5“, „3 von 7 vollständig“, „ändern“).
    static let quiet = dynamic(0x4A5060, 0xB9BFCC)
    static let hair = dynamic(0xE4E6EC, 0x2A2C33)
    /// Violett: nur Klammer, Hauptknopf und aktiver Reiter.
    static let tab = dynamic(0x7A2BC4, 0xB784EE)
    static let onTab = dynamic(0xFFFFFF, 0x1A0E24)
    /// Rot: nur für dringende Fristen und „Bitte eintragen“.
    static let warn = dynamic(0xD92D45, 0xFF6B7F)
    /// Bernstein: etwas fehlt noch in einer Mappe.
    static let missing = dynamic(0xB45F00, 0xF0A450)
    static let ok = dynamic(0x1E8A5A, 0x5BD69B)
    /// Ausgeschalteter Knopf.
    static let off = dynamic(0xE4E6EC, 0x24252B)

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
