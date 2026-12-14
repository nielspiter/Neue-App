import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Bezahlseite, Fragebogen.
/// Aussehen nach Platz 1 der Entwurfsseite („Papier & Tinte“, Gesamtbild-B1): Cremepapier, Tannengrün,
/// Gold nur für Serie und Rückstand, Serifenschrift zum Lesen (`entwuerfe/README.md`).
enum AppRecipe {
    /// Keine KI, kein Proxy-Rezept: die Kennung dient nur dem Kern (Speicher-Schlüssel, Bezahlseite).
    static let appID = "bibelglaube"

    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.accent,
            accentSecondary: Palette.accent,
            onAccent: Palette.onAccent,
            fontDesign: .serif,
            cornerRadius: 8,
            scanSymbol: "book.fill",
            surface: .outlined,
            buttonShape: .rounded,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .classic,
                onboardingProgress: .segments,
                onboardingOptions: .rows,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .none,
                roadmap: .timeline,
                consent: .rows,
                privacyLine: .belowTitle
            )
        )
        theme.system = .premium
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Bibel & Glaube",
        theme: theme,
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "bibelglaube.premium.yearly",
            monthlyID: "bibelglaube.premium.monthly",
            trialDays: 7,
            sampleYearlyPrice: 24.99,
            sampleMonthlyPrice: 3.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/bibelglaube/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/bibelglaube/support.html")
        )
    )

    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "book", text: T("paywall.b.read"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "calendar", text: T("paywall.b.plans"), freeValue: "1", premiumValue: "∞"),
            PaywallBenefit(systemImage: "note.text", text: T("paywall.b.notes"), freeValue: "\(FreeLimits.notes)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "hands.sparkles", text: T("paywall.b.prayers")),
            PaywallBenefit(systemImage: "square.and.arrow.up", text: T("paywall.b.export"))
        ],
        symbol: "book.closed",
        freeNote: T("paywall.free")
    ) }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "book.closed", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "experience", title: T("q.experience.title"),
                kind: .choice([
                    OnboardingOption("new", title: T("q.experience.new"), systemImage: "leaf"),
                    OnboardingOption("sometimes", title: T("q.experience.sometimes"), systemImage: "book"),
                    OnboardingOption("daily", title: T("q.experience.daily"), systemImage: "sun.max")
                ])
            ),
            OnboardingQuestion(
                id: "minutes", title: T("q.minutes.title"),
                kind: .choice([
                    OnboardingOption("5", title: T("q.minutes.5")),
                    OnboardingOption("10", title: T("q.minutes.10")),
                    OnboardingOption("20", title: T("q.minutes.20"))
                ])
            ),
            OnboardingQuestion(
                id: "time", title: T("q.time.title"), subtitle: T("q.time.sub"),
                kind: .choice([
                    OnboardingOption("morning", title: T("q.time.morning"), systemImage: "sunrise"),
                    OnboardingOption("noon", title: T("q.time.noon"), systemImage: "sun.max"),
                    OnboardingOption("evening", title: T("q.time.evening"), systemImage: "moon"),
                    OnboardingOption("none", title: T("q.time.none"))
                ])
            )
        ]
    }

    /// Vorschlag für den ersten Plan aus dem Fragebogen.
    static func suggestedPlan(_ answers: OnboardingAnswers) -> ReadingPlan {
        let id: String
        switch (answers["experience"], answers["minutes"]) {
        case ("new", _): id = "anfang5"
        case (_, "20"): id = "nt90"
        case ("daily", _): id = "evangelien40"
        default: id = "psalmen30"
        }
        return PlanCatalog.plan(id) ?? PlanCatalog.all[0]
    }

    /// Erinnerungszeit aus dem Fragebogen (`nil` = keine Erinnerung).
    static func reminderTime(_ answers: OnboardingAnswers) -> (hour: Int, minute: Int)? {
        switch answers["time"] {
        case "morning": return (7, 0)
        case "noon": return (12, 30)
        case "evening": return (20, 30)
        default: return nil
        }
    }
}

/// Farben „Papier & Tinte“, hell und dunkel.
enum Palette {
    static let paper = dynamic(0xF6F1E6, 0x141816)
    static let card = dynamic(0xFFFCF5, 0x1D2320)
    static let ink = dynamic(0x1D2A27, 0xEDE8DC)
    static let muted = dynamic(0x59645F, 0xA9B2AD)
    static let line = dynamic(0xD9D1BD, 0x333B37)
    static let track = dynamic(0xE3DCC8, 0x2A312D)
    static let accent = dynamic(0x1D5A4A, 0x7FC4AC)
    static let onAccent = dynamic(0xFFFDF6, 0x0F1A16)
    static let gold = dynamic(0x8A5E10, 0xE0B45E)
    static let selection = dynamic(0xDCEBE4, 0x23362F)

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}

/// Markierfarben (hell auf Papier, gedämpft im Dunkeln).
enum MarkColor {
    static let all: [Color] = [
        Palette.dynamic(0xF4E3A1, 0x5C4E1E),
        Palette.dynamic(0xCFE6C4, 0x2E4A2B),
        Palette.dynamic(0xC9DDF2, 0x24394F),
        Palette.dynamic(0xF2CFD8, 0x4F2A35),
        Palette.dynamic(0xDCD0F0, 0x3A2F52)
    ]
    static let nameKeys = ["color.yellow", "color.green", "color.blue", "color.pink", "color.violet"]
}
