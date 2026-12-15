import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Bezahlseite, Fragebogen.
/// Aussehen nach dem empfohlenen Grundstil „Laudes – Morgenlicht“ (`entwuerfe/frage-entwuerfe.json`): kühler heller Grund,
/// Nachtblau als Schrift, Indigo als Akzent, Gold nur für Serie und Markierung, fast eckige Formen (2 pt), Haarlinien,
/// keine Schatten; Lesetext Literata, Titel Familjen Grotesk (`AppFont`).
enum AppRecipe {
    /// Keine KI, kein Proxy-Rezept: die Kennung dient nur dem Kern (Speicher-Schlüssel, Bezahlseite).
    static let appID = "bibelglaube"

    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.accent,
            accentSecondary: Palette.accent,
            onAccent: Palette.onAccent,
            fontDesign: .serif,
            cornerRadius: 16,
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

/// Farben nach Projektstandard Design (14.12. 23:25): weißer bzw. echt dunkler Grund, feine Linien, Indigo als einziger Akzent,
/// Gold nur klein für die Serie. Frühere Laudes-Werte: entwuerfe/frage-entwuerfe.json. Kontrast nach WCAG, gerechnet:
/// hell ink/paper 16,3:1, muted/paper 8,2:1, accent/paper 8,7:1; dunkel ink/paper 15,5:1, muted/paper 8,9:1, accent/paper 7,4:1.
enum Palette {
    /// Grund (--bg).
    static let paper = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Flächen wie Menüleiste und Kalenderblatt (--card).
    static let card = dynamic(0xF6F7F9, 0x16171C)
    /// Schrift (--fg).
    static let ink = dynamic(0x111318, 0xF2F3F5)
    /// Nebentext (--mute).
    static let muted = dynamic(0x5B6170, 0xA1A6B3)
    /// Haarlinien (--line).
    static let line = dynamic(0xECEDF0, 0x26272E)
    /// Leerer Teil von Balken (Schrift 14 % auf Grund).
    static let track = dynamic(0xE5E7EB, 0x2A2B33)
    /// Indigo (--ac).
    static let accent = dynamic(0x2D3A9E, 0x8E9BFF)
    /// Schrift auf Indigo (--onac).
    static let onAccent = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Sonnengold (--ac2): nur Serie und Markierung, nie für Text.
    static let gold = dynamic(0xE2A23B, 0xE9B45A)
    /// Gewählter Vers (Indigo 16 % auf Grund).
    static let selection = dynamic(0xE4E7F6, 0x23264A)
    /// Zeile „Weiterlesen“ und Plan-Hinweis (Indigo 10 % auf Grund).
    static let tint = dynamic(0xEEF0FA, 0x1A1C33)
    /// Hinweis auf offene Tage (Gold 22 % auf Grund).
    static let goldTint = dynamic(0xEFE0C3, 0x2E2A24)

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}

/// Markierfarben: kühle, helle Töne auf dem hellen Grund, gedämpft im Dunkeln (Schrift darauf jeweils über 8:1).
enum MarkColor {
    static let all: [Color] = [
        Palette.dynamic(0xF0DDB5, 0x4D3D1A),
        Palette.dynamic(0xD3E6D9, 0x223A2E),
        Palette.dynamic(0xCDD3EE, 0x28305E),
        Palette.dynamic(0xF1D5DE, 0x4B2837),
        Palette.dynamic(0xDDD5F0, 0x3A2E58)
    ]
    static let nameKeys = ["color.yellow", "color.green", "color.blue", "color.pink", "color.violet"]
}
