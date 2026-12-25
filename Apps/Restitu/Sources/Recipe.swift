import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Bezahlseite, Fragebogen.
/// Grundstil „Tinte“ (Blindtest 2 bestanden, entwuerfe/v2/blindtest-2.md): Weiß, Flächen #F6F7F9, SF Pro, Radius 20, keine Schatten,
/// EINE Akzentfarbe Tintenblau #1D3C8F; Grün nur für „ausgezahlt“.
enum AppRecipe {
    /// Keine Foto-KI: die Bordkarte wird auf dem iPhone gelesen. Die Kennung dient nur dem Kern (Speicher-Schlüssel, Bezahlseite).
    static let appID = "restitu"

    static let theme: Theme = Theme(
        accent: Palette.accent,
        accentSecondary: Palette.ink,
        onAccent: Palette.onAccent,
        fontDesign: .default,
        cornerRadius: Palette.radius,
        scanSymbol: "plus",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .grouped,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .floating,
            onboardingProgress: .segments,
            onboardingOptions: .tiles,
            onboardingCentered: false,
            entry: .straightToScan,
            // Restitu-D5: ruhige Bezahlseite ohne Verlaufs-Kästchen; beide Tarife ganz sichtbar.
            paywall: .calm,
            discovery: .calm,
            captureFrame: .none,
            roadmap: .cards
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Restitu",
        theme: theme,
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "restitu.plus.yearly",
            monthlyID: "restitu.plus.monthly",
            trialDays: 7,
            sampleYearlyPrice: 19.99,
            sampleMonthlyPrice: 2.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/restitu/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/restitu/support.html")
        ),
        // Kern-Texte in Du-Form förmlich („Sie“ usw.); `CoreTextsFormal.apply` hält sie bei einem Sprachwechsel aktuell.
        texts: CoreTextsFormal.texts(),
        // Restitu rechnet ohne KI: keine Zeilen zu einem KI-Dienst im Profil.
        usesAI: false
    )

    /// Werte der Bezahlseite „Gratis zuerst“ (gezeigt von `RestituPlusView`). Jeder Punkt hat eine Stelle im Code: beliebig viele Akten (`Ledger.canAdd`), Brief und Fristen
    /// je Akte (LetterBuilder, ReminderPlanner). Prüfen und eine offene Akte samt Erinnerungen bleiben gratis.
    /// Restitu-D5: statt eines Symbols zwei Balken: was von 400 € bei 30 % Provision bliebe und was ohne Provision bleibt.
    static var paywall: PaywallContent {
        let example = 400.0
        let kept = example - Commission.saved(on: example)
        var content = PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "folder", text: T("paywall.b.cases"), freeValue: "\(Ledger.freeOpenCases)", premiumValue: "∞"),
                PaywallBenefit(systemImage: "envelope", text: T("paywall.b.letters")),
                PaywallBenefit(systemImage: "person.3", text: T("paywall.b.lists"))
            ],
            symbol: "",
            freeNote: T("paywall.free") + " " + T("paywall.source")
        )
        content.bars = [
            PaywallBar(label: T("paywall.bar.portal"), value: kept.money(), fraction: kept / example),
            PaywallBar(label: T("paywall.bar.self"), value: example.money(), fraction: 1, highlighted: true)
        ]
        return content
    }
}

/// Alle Farben nur hier (Stilregister „Tinte“).
enum Palette {
    static let accent = dynamic(0x1D3C8F, 0x8FA8F0)
    static let onAccent = dynamic(0xFFFFFF, 0x0B1430)
    /// Helle Tönung des Akzents: Antwortknöpfe.
    static let tint = dynamic(0xEEF3FA, 0x1B2033)
    static let ink = dynamic(0x111318, 0xF2F3F5)
    /// Nebentext (≥ 4,5:1 auf #F6F7F9, Auflage 4 Blindtest).
    static let muted = dynamic(0x4B5260, 0xA3A9B5)
    /// Nur für „ausgezahlt“.
    static let paid = dynamic(0x15803D, 0x4ADE80)
    static let bad = dynamic(0xB91C1C, 0xF87171)
    static let line = dynamic(0xECEDF0, 0x26272E)
    /// Zeichen und Pfeile neben Text, DESIGN_STANDARD #6B7280.
    static let subtle = dynamic(0x6B7280, 0x9CA3AF)
    /// Offener Teil einer Bahn (≥ 3:1 auf dem Grund und gegen den gefüllten Teil).
    static let bandOpen = dynamic(0x7F93CC, 0x5F6DA3)
    /// Die beiden inneren Bahnen auf „Prüfen“, innen am hellsten (≥ 3:1).
    static let accent2 = dynamic(0x5C74B9, 0x788DD4)
    static let accent3 = dynamic(0x7F93CC, 0x5F6DA3)
    /// Platzhalter in Eingabefeldern (≥ 3:1 auf Weiß).
    static let placeholder = dynamic(0x8E8E93, 0x8E8E93)  // ≥3:1 auf Weiß (3,3:1) und auf Dunkel
    static let paper = dynamic(0xFFFFFF, 0x0B0B0F)
    static let card = dynamic(0xF6F7F9, 0x16171C)
    static let radius: CGFloat = 20

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}
