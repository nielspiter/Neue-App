import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Bezahlseite, Fragebogen.
/// Aufbau-Variante (SOLL.md 10): classic · counter · rows · links · planThenMain · comparison · checklist · none · stepper ·
/// outlined · block, solid · plain · default, bold.
enum AppRecipe {
    /// Keine Foto-KI, kein Proxy-Rezept: die Kennung dient nur dem Kern (Speicher-Schlüssel, Bezahlseite).
    static let appID = "startbahn"

    static let theme: Theme = Theme(
        accent: Palette.accent,
        accentSecondary: Palette.signal,
        onAccent: Palette.onAccent,
        fontDesign: .default,
        cornerRadius: Palette.radius,
        scanSymbol: "plus",
        surface: .outlined,
        buttonShape: .block,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .bold,
        layout: LayoutVariants(
            shell: .classic,
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .comparison,
            discovery: .checklist,
            captureFrame: .none,
            roadmap: .stepper
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Startbahn",
        theme: theme,
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "startbahn.plus.yearly",
            monthlyID: "startbahn.plus.monthly",
            trialDays: 7,
            sampleYearlyPrice: 19.99,
            sampleMonthlyPrice: 2.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/startbahn/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/startbahn/support.html")
        )
    )

    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "airplane", text: T("paywall.b.unlimited"),
                           freeValue: "\(Plan.freeUpcoming)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "bell", text: T("paywall.b.reminders")),
            PaywallBenefit(systemImage: "square.and.arrow.up", text: T("paywall.b.export")),
            PaywallBenefit(systemImage: "scalemass", text: T("paywall.b.rights"), freeValue: "✓", premiumValue: "✓")
        ],
        symbol: "airplane",
        freeNote: T("paywall.free", Plan.freeUpcoming)
    ) }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "airplane", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "often", title: T("q.often.title"),
                kind: .choice([
                    OnboardingOption("rare", title: T("q.often.rare"), systemImage: "sun.max"),
                    OnboardingOption("some", title: T("q.often.some"), systemImage: "suitcase"),
                    OnboardingOption("often", title: T("q.often.often"), systemImage: "briefcase")
                ])
            )
        ]
    }
}

/// Grundstil „Bordkarte“ (Platz 1, `entwuerfe/bewertung.md`): altweißes Papier, Marineblau, Signalrot nur für Verspätung
/// und Geld. Alle Farben nur hier (gleiche Rollen wie `entwuerfe/gen.py`), damit ein Stilwechsel ohne Umbau geht.
enum Palette {
    static let accent = dynamic(0x0F2347, 0xEDE8DC)
    static let onAccent = dynamic(0xF6F3EC, 0x0E1626)
    static let ink = dynamic(0x0F2347, 0xEDE8DC)
    static let signal = dynamic(0xD7261E, 0xFF6B5E)
    static let good = dynamic(0x1D7A4A, 0x5CCB8E)
    static let muted = dynamic(0x5B6478, 0xA3AABB)
    static let hair = dynamic(0xDCD6C8, 0x2A3550)
    static let tint = dynamic(0xECE6D8, 0x1D2944)
    static let paper = dynamic(0xF6F3EC, 0x0E1626)
    static let card = dynamic(0xFFFDF8, 0x16203A)
    /// Ecken und Linien des Stils.
    static let radius: CGFloat = 3
    static let rule: CGFloat = 1.5

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}
