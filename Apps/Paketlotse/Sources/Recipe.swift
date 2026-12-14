import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Bezahlseite, Fragebogen.
/// Aufbau-Variante (SOLL.md 10): floating · segments · tiles · links · straightToScan · timeline · calm · none · cards ·
/// outlined · block, gradient · grouped · rounded, heavy (Schrift „rounded“ aus dem Grunddesign „Kontrast-Violett“).
enum AppRecipe {
    /// Keine Foto-KI, kein Proxy-Rezept: die Kennung dient nur dem Kern (Speicher-Schlüssel, Bezahlseite).
    static let appID = "paketlotse"

    static let theme: Theme = Theme(
        accent: Palette.accent,
        accentSecondary: Palette.accent2,
        onAccent: Palette.onAccent,
        fontDesign: .default,
        cornerRadius: 14,
        scanSymbol: "plus",
        surface: .outlined,
        buttonShape: .block,
        buttonFill: .solid,
        backdrop: .grouped,
        headingWeight: .heavy,
        layout: LayoutVariants(
            shell: .floating,
            onboardingProgress: .segments,
            onboardingOptions: .tiles,
            onboardingCentered: false,
            entry: .straightToScan,
            paywall: .timeline,
            discovery: .calm,
            captureFrame: .none,
            roadmap: .cards
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Paketlotse",
        theme: theme,
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "paketlotse.plus.yearly",
            monthlyID: "paketlotse.plus.monthly",
            trialDays: 7,
            sampleYearlyPrice: 9.99,
            sampleMonthlyPrice: 1.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/paketlotse/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/paketlotse/support.html")
        )
    )

    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "shippingbox", text: T("paywall.b.unlimited"),
                           freeValue: "\(Ledger.freeOpenShipments)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "arrow.uturn.backward", text: T("paywall.b.returns"),
                           freeValue: "\(Ledger.freeOpenReturns)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "bell", text: T("paywall.b.reminders")),
            PaywallBenefit(systemImage: "hand.raised", text: T("paywall.b.noads"))
        ],
        symbol: "shippingbox",
        freeNote: T("paywall.free", Ledger.freeOpenShipments)
    ) }

    /// Kurz: Begrüßung und eine Frage, dann geht es direkt zum Hinzufügen (Einstieg `straightToScan`).
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "shippingbox", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "focus", title: T("q.focus.title"),
                kind: .choice([
                    OnboardingOption("incoming", title: T("q.focus.incoming"), systemImage: "shippingbox"),
                    OnboardingOption("pickup", title: T("q.focus.pickup"), systemImage: "building.2"),
                    OnboardingOption("returns", title: T("q.focus.returns"), systemImage: "arrow.uturn.backward"),
                    OnboardingOption("all", title: T("q.focus.all"), systemImage: "square.grid.2x2")
                ])
            )
        ]
    }
}

/// Grundstil „Briefmarke“ (Platz 1 nach Runde 2 und blinder Gegenprobe, `entwuerfe/stil2/`): Weiß und Tintenblau,
/// Zinnober als einzige Signalfarbe, Zackenrand oben, Wertziffern groß. Alle Farben nur hier; andere Stile siehe
/// `entwuerfe/stil2/gen_stil2.py` (gleiche Rollen), damit ein Wechsel ohne Umbau der Bildschirme geht.
enum Palette {
    static let accent = dynamic(0xE5482D, 0xFF7A5C)
    static let accent2 = dynamic(0x1B1F3B, 0xC9CCF0)
    static let onAccent = dynamic(0xFFFFFF, 0x1B0A05)
    static let ink = dynamic(0x1B1F3B, 0xF1F1FA)
    static let signal = dynamic(0xB3361E, 0xFF9A7A)
    static let good = dynamic(0x1E7A55, 0x5BD69B)
    static let bad = dynamic(0xB3261E, 0xFF8A80)
    static let muted = dynamic(0x4E5270, 0xB0B3CC)
    static let line = dynamic(0xF0D9D3, 0x343850)
    static let tint = dynamic(0xFDE7E1, 0x3A2420)
    static let paper = dynamic(0xFFFFFF, 0x12142A)
    static let card = dynamic(0xFFF4F1, 0x1D2040)
    /// Ecken und Linien des Stils.
    static let radius: CGFloat = 14
    static let rule: CGFloat = 1.5

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }

    static func hex(_ v: UInt32) -> Color {
        Color(red: Double((v >> 16) & 0xFF) / 255, green: Double((v >> 8) & 0xFF) / 255, blue: Double(v & 0xFF) / 255)
    }
}
