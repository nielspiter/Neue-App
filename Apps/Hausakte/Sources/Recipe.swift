import SwiftUI
import UIKit
import PhotoCore

/// Sichtbarer Name der App. Vorläufig „Clasio“ (Abstimmung mit dem zweiten Modell läuft).
/// Gegenstück: `APP_DISPLAY_NAME` in Config/Base.xcconfig (Name auf dem Home-Bildschirm). Sonst steht der Name nirgends.
enum AppBrand {
    static let displayName = "Clasio"
}

/// Rezept der App: Aussehen, Abo, Bezahlseite, Fragebogen.
/// Aufbau-Variante (APP.md): classic · counter · rows · links · straightToScan · calm · calm · portrait · stepper ·
/// filled · block/solid · grouped · serif/semibold.
enum AppRecipe {
    /// Kennung für den Kern (Speicher-Schlüssel, Bezahlseite). KI-Auslesen (Proxy-Rezept) kommt in einer späteren Runde.
    static let appID = "hausakte"

    static let theme: Theme = Theme(
        accent: Palette.ink,
        accentSecondary: Palette.tab,
        onAccent: Palette.onInk,
        fontDesign: .serif,
        cornerRadius: Palette.radius,
        scanSymbol: "doc.viewfinder",
        surface: .filled,
        buttonShape: .block,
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

/// Grundstil „Registratur“ (Platz 1, `entwuerfe/entwuerfe.json`): Stahlgrau und Graphit, Zinnober nur für Reiter und
/// Markierungen, Fristrot nur für Fristen. Harte 2-px-Linien statt Schatten, Ecken 3 px. Alle Farben nur hier.
enum Palette {
    static let paper = dynamic(0xE8EAED, 0x121418)
    static let card = dynamic(0xFFFFFF, 0x1C1F25)
    static let ink = dynamic(0x1B1E24, 0xE9EBEF)
    static let onInk = dynamic(0xFFFFFF, 0x121418)
    static let sub = dynamic(0x525966, 0xA3AAB6)
    static let hair = dynamic(0xC9CED5, 0x3A3F48)
    /// Zinnober: Reiter und Markierungen.
    static let tab = dynamic(0xE0562A, 0xFF7A4D)
    static let onTab = dynamic(0xFFFFFF, 0x1B0A05)
    /// Fristrot: nur für Fristen und „fehlt“.
    static let warn = dynamic(0xC21F3A, 0xFF6B7F)
    static let ok = dynamic(0x1E7A55, 0x5BD69B)
    static let tint = dynamic(0xFBE6DD, 0x3A231B)

    static let radius: CGFloat = 3
    static let rule: CGFloat = 2

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}
