import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Bezahlseite, Fragebogen.
/// Aufbau-Variante (SOLL.md 10): floating · segments · tiles · links · straightToScan · timeline · calm · none · cards ·
/// outlined · block, gradient · grouped · default, heavy.
enum AppRecipe {
    /// Keine Foto-KI, kein Proxy-Rezept: die Kennung dient nur dem Kern (Speicher-Schlüssel, Bezahlseite).
    static let appID = "paketlotse"

    static let theme: Theme = Theme(
        accent: Palette.accent,
        accentSecondary: Palette.accent2,
        onAccent: .white,
        fontDesign: .default,
        cornerRadius: 14,
        scanSymbol: "plus",
        surface: .outlined,
        buttonShape: .block,
        buttonFill: .gradient,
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

/// Farben nach Platz 1 der Entwurfsseite (Satz A1 „Sand und Petrol“): Petrol als Hauptfarbe, Bernstein nur für
/// Fristen und Abholen, Karten mit feinem Rand auf Sandpapier.
enum Palette {
    static let accent = dynamic(0x0F6A6E, 0x5CC2C4)
    static let accent2 = dynamic(0x128A8F, 0x3FA9AC)
    static let signal = dynamic(0x9A5B00, 0xF2B45A)
    static let good = dynamic(0x2F7D4A, 0x6FD39A)
    static let bad = dynamic(0xB3261E, 0xF2877E)
    static let muted = dynamic(0x5E6B70, 0xA3AFB4)
    static let line = dynamic(0xE2DBD0, 0x2C3539)
    static let paper = dynamic(0xF5F1EA, 0x12181B)
    static let card = dynamic(0xFFFFFF, 0x1B2327)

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
