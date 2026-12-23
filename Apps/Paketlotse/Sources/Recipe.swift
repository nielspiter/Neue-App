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
        cornerRadius: 20,
        scanSymbol: "plus",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .plain,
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
        displayName: "Pakuno",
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
            PaywallBenefit(systemImage: "bell", text: T("paywall.b.reminders"), freeValue: "✓"),
            PaywallBenefit(systemImage: "hand.raised", text: T("paywall.b.noads"), freeValue: "✓")
        ],
        symbol: "shippingbox",
        freeNote: T("paywall.free", Ledger.freeOpenShipments)
    ) }

    /// Keine Fragen: Nach der Begrüßung geht es direkt zum Hinzufügen.
    static let fragen: [OnboardingQuestion] = []
}

/// Grundstil „Leicht“ nach koordination/DESIGN_STANDARD.md (Inhaber 14.12.2026 23:25): Weiß, feine Flächen und Linien,
/// Systemschrift, EINE Akzentfarbe „Pakuno-Pink“ (#C41E6E, Stilregister). Alle Farben nur hier.
enum Palette {
    static let accent = dynamic(0xC21F6E, 0xFF5FA2)
    static let accent2 = dynamic(0x111318, 0xF2F3F5)
    static let onAccent = dynamic(0xFFFFFF, 0x1A0610)
    static let ink = dynamic(0x111318, 0xF2F3F5)
    /// Dringlichkeit ohne zweite Akzentfarbe (Astra Runde 2): dunkle Schrift, Hervorhebung über Gewicht und Text.
    static let signal = dynamic(0x111318, 0xF2F3F5)
    static let good = dynamic(0x15803D, 0x4ADE80)
    static let bad = dynamic(0xB91C1C, 0xF87171)
    static let muted = dynamic(0x4B5563, 0x9CA3AF)
    static let line = dynamic(0xECEDF0, 0x26272E)
    /// Feine Umrandung von Flächen (statt dicker dunkler Rahmen).
    static let frame = dynamic(0xECEDF0, 0x2A2B33)
    static let tint = dynamic(0xFCE7F1, 0x3A1628)
    /// Rand und Lochreihe des Abholscheins.
    /// Vergangener Tag auf der Lochlinie (3:1).
    static let hole = dynamic(0x8A93A0, 0x6B7280)
    static let slipEdge = dynamic(0xD9DEE5, 0x3A3D47)
    /// Pakete an späteren Tagen im Wochenstreifen.
    static let later = dynamic(0xF3A9CB, 0x8A3A60)
    static let paper = dynamic(0xFFFFFF, 0x0B0B0F)
    static let card = dynamic(0xF6F7F9, 0x16171C)
    static let radius: CGFloat = 20
    static let rule: CGFloat = 1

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
