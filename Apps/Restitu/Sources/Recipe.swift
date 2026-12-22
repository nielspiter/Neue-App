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
        // Kern-Texte in Du-Form förmlich („Sie“ usw.) in der Sprache, in der der Kern zeigt (Nachprüfung Lauf 3).
        texts: CoreTextsFormal.texts()
    )

    /// Bezahlseite V2 „Gratis zuerst“: Prüfen und eine Akte bleiben gratis; Plus ohne Provision auf das Geld.
    /// Restitu-D5: kein Symbol oben, stattdessen der Vergleich „400 € – Portal behielte 120 €, Restitu 0 €“ (der Kern bietet
    /// keinen eigenen Kopf-Baustein; die Balken stehen deshalb als Satz, siehe VERLAUF).
    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.compare", Double(400).money(), Commission.saved(on: 400).money(), Double(0).money()) + "\n" + T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "checkmark.seal", text: T("paywall.b.check"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "folder", text: T("paywall.b.cases"),
                           freeValue: "\(Ledger.freeOpenCases)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "bell", text: T("paywall.b.reminders")),
            PaywallBenefit(systemImage: "percent", text: T("paywall.b.nocommission"))
        ],
        symbol: "",
        freeNote: T("paywall.free")
    ) }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "arrow.uturn.backward", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "focus", title: T("q.focus.title"),
                kind: .choice([
                    OnboardingOption("flight", title: T("q.focus.flight"), systemImage: "airplane"),
                    OnboardingOption("rail", title: T("q.focus.rail"), systemImage: "tram"),
                    OnboardingOption("proceeding", title: T("q.focus.proceeding"), systemImage: "person.3"),
                    OnboardingOption("all", title: T("q.focus.all"), systemImage: "square.grid.2x2")
                ])
            )
        ]
    }
}

/// Alle Farben nur hier (Stilregister „Tinte“).
enum Palette {
    static let accent = dynamic(0x1D3C8F, 0x8FA8F0)
    static let onAccent = dynamic(0xFFFFFF, 0x0B1430)
    /// Helle Tönung des Akzents (Restitu-D2/D3: Kamerafeld, „betrifft Sie“).
    static let tint = dynamic(0xEEF3FA, 0x2A2F45)
    static let ink = dynamic(0x111318, 0xF2F3F5)
    /// Nebentext (≥ 4,5:1 auf #F6F7F9, Auflage 4 Blindtest).
    static let muted = dynamic(0x4B5260, 0xA3A9B5)
    /// Nur für „ausgezahlt“.
    static let paid = dynamic(0x15803D, 0x4ADE80)
    static let bad = dynamic(0xB91C1C, 0xF87171)
    static let line = dynamic(0xECEDF0, 0x26272E)
    /// Nebentext klein (Fristband-Beschriftung, Kopfzeilen), DESIGN_STANDARD #6B7280.
    static let subtle = dynamic(0x6B7280, 0x9CA3AF)
    /// Fristband: verstrichene Tage / offene Tage (Lauf 5 D1).
    static let bandDone = dynamic(0x1D3C8F, 0x8FA4E8)
    static let bandOpen = dynamic(0xEAEEF8, 0x1E2330)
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
