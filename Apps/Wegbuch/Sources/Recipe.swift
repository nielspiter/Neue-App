import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen der Kern-Bausteine (Profil), Abos, Kern-Texte. Einstieg und Bezahlseite sind eigene Seiten
/// (`Views/StartView.swift`, `Views/PlusPage.swift`). Farben und Schriften zentral in `Views/WegStyle.swift`.
enum AppRecipe {
    /// Erster Stand ohne KI: die Kennung dient nur dem Kern (Speicher-Schlüssel, Bezahlseite).
    static let appID = "wegbuch"

    static let theme: Theme = {
        var theme = Theme(
            accent: W.ac,
            accentSecondary: W.ac,
            onAccent: W.onAc,
            fontDesign: .default,
            cornerRadius: W.radius,
            scanSymbol: "plus",
            surface: .outlined,
            buttonShape: .rounded,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .bold,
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
        theme.typeface = Theme.Typeface(regular: "SofiaSans-Regular", strong: "SofiaSans-Bold")
        theme.page = W.formBg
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

    /// Der Kern verlangt einen Inhalt; gezeigt wird die eigene Seite (`PlusPage`).
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("pay.title"),
            subheadline: T("core.noFree"),
            benefits: [T("pay.b1"), T("pay.b2"), T("pay.b3")].map { PaywallBenefit(systemImage: "car", text: $0) },
            symbol: "numbers.rectangle",
            freeNote: T("pay.b3")
        )
    }

    /// Arbeitszeiten zur Auswahl in der Einrichtung (`FirstSetupView`).
    static func workHours(_ choice: String) -> WorkHours {
        switch choice {
        case "long": return WorkHours(weekdays: [2, 3, 4, 5, 6, 7], startHour: 6, endHour: 20, enabled: true)
        case "none": return WorkHours(enabled: false)
        default: return WorkHours()
        }
    }
}
