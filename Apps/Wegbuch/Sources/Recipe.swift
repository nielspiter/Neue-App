import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Bezahlseite, Fragebogen.
/// Aussehen nach dem Design-Standard des Inhabers (14.12.2026, Grundstil „Leicht“): weiß/kühles Grau, Kobaltblau,
/// Gelb nur sparsam für Frist, offen und Fehlendes, Systemschrift, Pillen-Knöpfe. Werte zentral in `Views/WegStyle.swift`.
/// Aufbau-Variante laut `SOLL.md` Abschnitt 6 (unverändert).
enum AppRecipe {
    /// Erster Stand ohne KI: die Kennung dient nur dem Kern (Speicher-Schlüssel, Bezahlseite).
    static let appID = "wegbuch"

    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.accent,
            accentSecondary: Palette.accent,
            onAccent: Palette.onAccent,
            fontDesign: .default,
            cornerRadius: W.radius,
            scanSymbol: "plus",
            surface: W.isLight ? .outlined : .filled,
            buttonShape: W.isLight ? .capsule : .block,
            buttonFill: .solid,
            backdrop: W.isLight ? .plain : .tinted,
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
        // Profil-Aufbau wie bisher (Karte), auch wenn der Hintergrund jetzt schlicht ist.
        theme.layout.profile = .card
        theme.system = .premium
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Kilovia",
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
        ),
        texts: coreTexts,
        // Keine KI: Das Profil zeigt keine Zustimmung zu einem KI-Dienst.
        usesAI: false
    )

    /// Eigene Wortlaute für Kern-Texte in der gerade gewählten Sprache: ohne Foto-Auswertungen, auf Deutsch mit „Sie“.
    static var coreTexts: [String: String] {
        var texts: [String: String] = [
            "settings.privacy.title": T("core.privacy.title"),
            "settings.privacy.body": T("core.privacy.body"),
            "settings.delete.message": T("core.delete.message"),
            "settings.noFree": T("core.noFree"),
            "settings.getPremium.card": T("core.getPremium")
        ]
        for key in formalKeys {
            let own = "kern.\(key)"
            texts[key] = T(own)
        }
        return texts
    }

    /// Kern-Texte, die auf Deutsch duzen; Fassungen in `werkzeuge/texte.py` (KERN_SIE).
    static let formalKeys: [String] = ["paywall.unavailable", "trial.reminder.detail", "trial.reminder.detail.ask",
                                       "trial.notification", "paywall.trialNote", "paywall.trialNote.ask",
                                       "settings.cancel.help", "settings.cancel.helpFree"]

    /// Kern-Texte auf die Sprachwahl der App stellen (beim Start und nach jedem Sprachwechsel).
    static func applyLanguage() {
        let code = WegLanguage.current
        CoreText.apply(language: code.isEmpty ? nil : code, overrides: coreTexts)
    }

    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "car", text: T("paywall.b.trips"), freeValue: "\(Rules.freeTripsPerMonth)", premiumValue: "∞"),
                PaywallBenefit(systemImage: "location", text: T("paywall.b.auto"), freeValue: "–", premiumValue: "✓"),
                PaywallBenefit(systemImage: "tray", text: T("paywall.b.inbox"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "lock.doc", text: T("paywall.b.chain"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "doc.richtext", text: T("paywall.b.report"), freeValue: "✓", premiumValue: "✓")
            ],
            symbol: "numbers.rectangle",
            freeNote: T("paywall.free")
        )
    }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "numbers.rectangle", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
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

/// Farben für die Kern-Bausteine (Fragebogen, Bezahlseite, Profil). Kommen aus den zentralen Stil-Werten
/// (`Views/WegStyle.swift`), damit ein Stilwechsel nur dort passiert. Gelb nur für Fristen und Lücken.
enum Palette {
    static var accent: Color { W.ac }
    static var onAccent: Color { W.onAc }
    static var card: Color { W.card }
    static var muted: Color { W.mute }
    static var line: Color { W.line }
    static var chip: Color { W.bg }
    static var signal: Color { W.ac2 }
    static var ink: Color { W.fg }
}
