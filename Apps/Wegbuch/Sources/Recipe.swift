import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Bezahlseite, Fragebogen.
/// Aussehen nach Platz 1 der Entwurfsseite (`entwuerfe/index.html`): Asphalt-Blaugrau, Signalgelb nur für Fristen,
/// tabellarische Ziffern. Aufbau-Variante laut `SOLL.md` Abschnitt 6.
enum AppRecipe {
    /// Erster Stand ohne KI: die Kennung dient nur dem Kern (Speicher-Schlüssel, Bezahlseite).
    static let appID = "wegbuch"

    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.accent,
            accentSecondary: Palette.accent,
            onAccent: Palette.onAccent,
            fontDesign: .default,
            cornerRadius: 8,
            scanSymbol: "plus",
            surface: .filled,
            buttonShape: .block,
            buttonFill: .solid,
            backdrop: .tinted,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .dock,
                onboardingProgress: .bar,
                onboardingOptions: .tiles,
                entry: .planThenMain,
                paywall: .timeline,
                discovery: .calm,
                captureFrame: .none,
                roadmap: .cards,
                consent: .rows,
                privacyLine: .belowTitle
            )
        )
        theme.system = .premium
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Wegbuch",
        theme: theme,
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "wegbuch.premium.yearly",
            monthlyID: "wegbuch.premium.monthly",
            trialDays: 7,
            sampleYearlyPrice: 44.99,
            sampleMonthlyPrice: 5.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/wegbuch/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/wegbuch/support.html")
        )
    )

    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "car", text: T("paywall.b.trips"), freeValue: "\(Rules.freeTripsPerMonth)", premiumValue: "∞"),
                PaywallBenefit(systemImage: "tray", text: T("paywall.b.inbox"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "lock.doc", text: T("paywall.b.chain"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "doc.richtext", text: T("paywall.b.report"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "car.2", text: T("paywall.b.vehicles"), freeValue: "1", premiumValue: "∞")
            ],
            symbol: "road.lanes",
            freeNote: T("paywall.free")
        )
    }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "road.lanes", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "role", title: T("q.role.title"),
                kind: .choice([
                    OnboardingOption("self", title: T("q.role.self"), systemImage: "briefcase"),
                    OnboardingOption("employee", title: T("q.role.employee"), systemImage: "building.2"),
                    OnboardingOption("other", title: T("q.role.other"), systemImage: "car")
                ])
            ),
            OnboardingQuestion(
                id: "hours", title: T("q.hours.title"), subtitle: T("q.hours.sub"),
                kind: .choice([
                    OnboardingOption("office", title: T("q.hours.office")),
                    OnboardingOption("long", title: T("q.hours.long")),
                    OnboardingOption("none", title: T("q.hours.none"))
                ])
            )
        ]
    }

    /// Arbeitszeiten aus dem Fragebogen.
    static func workHours(_ answers: OnboardingAnswers) -> WorkHours {
        switch answers["hours"] {
        case "long": return WorkHours(weekdays: [2, 3, 4, 5, 6, 7], startHour: 6, endHour: 20, enabled: true)
        case "none": return WorkHours(enabled: false)
        default: return WorkHours()
        }
    }
}

/// Farben „Asphalt“, hell und dunkel. Gelb nur für Fristen und Warnungen.
enum Palette {
    static let accent = dynamic(0x33414E, 0x9FB3C4)
    static let onAccent = dynamic(0xFFFFFF, 0x11161B)
    static let card = dynamic(0xFFFFFF, 0x1D252C)
    static let muted = dynamic(0x5B6773, 0x9AA6B1)
    static let line = dynamic(0xDDE3E9, 0x2A343D)
    static let chip = dynamic(0xDDE3E9, 0x2A343D)
    static let signal = Color(red: 0xF4 / 255, green: 0xB4 / 255, blue: 0)
    static let signalSoft = dynamic(0xFFF8E1, 0x3A3115)
    static let signalText = dynamic(0x7A5B00, 0xF4C94A)
    static let ink = dynamic(0x1D252C, 0xE7EDF2)

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}
