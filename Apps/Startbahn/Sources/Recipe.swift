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

/// Grundstil „Höhenluft“ (Entwürfe Runde 2, SOLL.md 22:55 „leicht und modern“ und 23:00 „kein Beige“): reines Weiß, kühles Hellgrau
/// für Flächen, Kobaltblau als einziger Akzent, Korallrot nur für Verspätung und Geld. Alle Farben nur hier (gleiche Rollen wie
/// `entwuerfe/gen2.py`), damit ein Stilwechsel ohne Umbau geht. Runde 1 („Bordkarte“) liegt in `entwuerfe/alt/`.
enum Palette {
    static let accent = dynamic(0x2459FF, 0x6E8FFF)
    static let onAccent = dynamic(0xFFFFFF, 0xFFFFFF)
    static let ink = dynamic(0x0B1220, 0xEEF1F6)
    static let signal = dynamic(0xF0483E, 0xFF6B62)
    static let good = dynamic(0x12A06B, 0x3BC98F)
    static let muted = dynamic(0x6B7385, 0x9AA3B5)
    static let hair = dynamic(0xE4E8EF, 0x262C38)
    static let tint = dynamic(0xEDF2FF, 0x1C2640)
    static let signalTint = dynamic(0xFFECEB, 0x3A1C1C)
    static let surface = dynamic(0xF3F5F9, 0x161A22)
    static let paper = dynamic(0xFFFFFF, 0x0C0F14)
    static let card = dynamic(0xFFFFFF, 0x12161D)
    /// Ecken und Linien des Stils.
    static let radius: CGFloat = 18
    static let rule: CGFloat = 1
    /// Dezenter Schatten statt dicker Rahmen.
    static let shadow = Color.black.opacity(0.06)

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}
