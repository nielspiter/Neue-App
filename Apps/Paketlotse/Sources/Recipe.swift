import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Bezahlseite. Die App zeigt eigene Seiten; `theme` gilt nur, wo der Kern selbst zeichnet.
enum AppRecipe {
    /// Keine Foto-KI, kein Proxy-Rezept: die Kennung dient nur dem Kern (Speicher-Schlüssel, Bezahlseite).
    static let appID = "paketlotse"

    static let theme: Theme = Theme(
        accent: Palette.text,
        accentSecondary: Palette.text,
        onAccent: Palette.grund,
        fontDesign: .default,
        cornerRadius: 28,
        scanSymbol: "plus",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .semibold,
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
                           freeValue: "\(Ledger.freeOpenShipments)", premiumValue: T("pay.unlimited")),
            PaywallBenefit(systemImage: "arrow.uturn.backward", text: T("paywall.b.returns"),
                           freeValue: "\(Ledger.freeOpenReturns)", premiumValue: T("pay.unlimited")),
            PaywallBenefit(systemImage: "bell", text: T("paywall.b.reminders"), freeValue: T("pay.yes"), premiumValue: T("pay.yes")),
            PaywallBenefit(systemImage: "hand.raised", text: T("paywall.b.noads"), freeValue: T("pay.yes"), premiumValue: T("pay.yes"))
        ],
        symbol: "shippingbox",
        freeNote: T("paywall.free", Ledger.freeOpenShipments)
    ) }
}

/// Farben der Oberfläche „Pakete“ (hell, dunkel). Alle Farben stehen nur hier.
/// Blau und Koralle gehören der Paketzeichnung; Rot steht nur an Problemwörtern, nie eine Farbe ohne Wort.
enum Palette {
    static let grund = dynamic(0xFFFFFF, 0x0D1118)
    /// Text, Knopf, Plus.
    static let text = dynamic(0x10151F, 0xF3F6FB)
    static let neben = dynamic(0x586273, 0xA0ACBE)
    static let linie = dynamic(0xE8ECF2, 0x232B38)
    /// Schalter an: dunkel nicht fast weiß, sonst verschwände der weiße Knopf des Schalters.
    static let schalter = dynamic(0x10151F, 0x6F8FC9)
    /// Problem, Verzögert, Zustellversuch, Überfällig.
    static let problem = dynamic(0xB3261E, 0xFF8A7A)
    /// Frist mit null bis drei Tagen.
    static let knapp = dynamic(0xC93A17, 0xFF8A70)

    // Paketzeichnung
    static let deckel = dynamic(0xE9F1FC, 0xA9C1EC)
    static let vorn = dynamic(0xCFDFF5, 0x6F8FC9)
    static let seite = dynamic(0xB6CCEB, 0x4F6FAB)
    static let boden = dynamic(0x6F8FBD, 0x22345A)
    static let wand = dynamic(0x8FAAD0, 0x33497A)
    static let kante = dynamic(0x34507E, 0xD6E4FF)
    static let band = dynamic(0xFF6A4D, 0xFF6A4D)
    static let bandVorn = dynamic(0xF0552F, 0xE8512F)
    static let etikett = dynamic(0xFFFFFF, 0xFFFFFF)
    static let etikettStrich = dynamic(0x93A6C3, 0x4F6FAB)
    static let leer = dynamic(0x6F84A5, 0x7F95B8)

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}
