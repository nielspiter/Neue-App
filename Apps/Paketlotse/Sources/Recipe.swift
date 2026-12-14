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
        fontDesign: .rounded,
        cornerRadius: 18,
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

/// Grunddesign „Kontrast-Violett“ (Empfehlung der Entwurfsseite, `entwuerfe/README.md`): fast schwarze Schrift auf hellem Grau,
/// sattes Violett (kein Paketdienst nutzt es), Bernstein nur für Fristen. Draußen bei Sonne gut lesbar.
enum Palette {
    static let accent = dynamic(0x5B2EE6, 0xA58CFF)
    static let accent2 = dynamic(0x7A52F0, 0x8C6CFF)
    static let onAccent = dynamic(0xFFFFFF, 0x140B33)
    static let signal = dynamic(0xA85800, 0xFFB547)
    static let good = dynamic(0x18804F, 0x4FD69A)
    static let bad = dynamic(0xC8283C, 0xFF6B7D)
    static let muted = dynamic(0x55566A, 0xA6A4BC)
    static let line = dynamic(0xDCDCE6, 0x2E2C3F)
    static let paper = dynamic(0xF4F4F8, 0x0F0E17)
    static let card = dynamic(0xFFFFFF, 0x1B1A26)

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
