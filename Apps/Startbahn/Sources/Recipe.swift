import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Bezahlseite, Fragebogen.
/// Aufbau-Variante (SOLL.md 10): classic · counter · rows · links · planThenMain · comparison · checklist · none · stepper ·
/// outlined · block, solid · plain · default, bold.
enum AppRecipe {
    /// Keine Foto-KI, kein Proxy-Rezept: die Kennung dient nur dem Kern (Speicher-Schlüssel, Bezahlseite).
    static let appID = "avinota"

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
            roadmap: .stepper,
            profile: .list
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Avinota",
        theme: theme,
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "avinota.plus.yearly",
            monthlyID: "avinota.plus.monthly",
            trialDays: 7,
            sampleYearlyPrice: 19.99,
            sampleMonthlyPrice: 2.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/avinota/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/avinota/support.html")
        ),
        texts: plusTexts
    )

    /// Das Abo heißt überall „Plus“: Kern-Texte mit „Premium“ in der Sprache des iPhones umschreiben.
    static var plusTexts: [String: String] {
        let keys = ["settings.premiumActive", "settings.getPremium", "paywall.col.premium", "paywall.pending.message", "settings.cancel.help",
                    "onboarding.price", "onboarding.price.trial", "onboarding.price.free", "onboarding.price.nofree", "onboarding.price.nofree.trial",
                    "onboarding.price.nofree.unknown", "settings.noFree", "settings.getPremium.card"]
        return Dictionary(uniqueKeysWithValues: keys.map { ($0, CoreText.current($0).replacingOccurrences(of: "Premium", with: "Plus")
            .replacingOccurrences(of: "premium", with: "Plus")) })
    }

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

    /// Keine Fragen: Was jemand selten oder oft fliegt, ändert in der App nichts.
    static let fragen: [OnboardingQuestion] = []
}

/// Grundstil „Taktlinie“ (gemeinsamer Platz 1 Claude + Astra, Runde 2; `entwuerfe/abstimmung.md`): fast weißes kühles Grau,
/// Dämmerungs-Orchidee als einziger Akzent (15.12.: Himbeere ersetzt, weil Pulsbuch/Pakuno dieselbe Farbfamilie tragen), Dunkelgrün nur für gute Zustände; Zeit als Markenzeichen (große leichte Ziffern, Zweistrich-Doppelpunkt,
/// maßstäbliche Zeitachse). Alle Farben nur hier, damit ein Stilwechsel ohne Umbau geht. Ältere Stile: `entwuerfe/alt/`, `entwuerfe/auswahl.html`.
enum Palette {
    // Rollfeld-Grün (15.12., 3. Blindprüfung): größte freie Farbton-Lücke im Stilregister (83–137°), 5,4:1 auf Weiß.
    static let accent = dynamic(0x2A7D11, 0x8EDB6B)
    static let onAccent = dynamic(0xFFFFFF, 0x0B1A06)
    static let ink = dynamic(0x142338, 0xEEF2F8)
    /// Verspätung und Geld: eigene Warnfarbe Bernstein, immer mit Wort daneben (Blindprüfung 2, 15.12.:
    /// Orchidee nur für Bedienung – Knöpfe, Auswahl, Reiter, Doppelpunkt).
    // Blindprüfung 3: nur noch EIN Akzent – Verspätung und Geld neutral in Tinte, die Bedeutung trägt das Wort.
    static let signal = dynamic(0x142338, 0xEEF2F8)
    static let good = dynamic(0x2A7D11, 0x8EDB6B)
    static let muted = dynamic(0x55617A, 0x9AA8BB)
    static let danger = dynamic(0xB3261E, 0xFF8A80)
    static let hair = dynamic(0xDCE3EC, 0x253041)
    static let tint = dynamic(0xEEF6E9, 0x1B2A14)
    static let signalTint = dynamic(0xEEF2F7, 0x161C26)
    static let surface = dynamic(0xEEF2F7, 0x161C26)
    static let paper = dynamic(0xF8FAFD, 0x0B0E14)
    /// Startbahn: hinter und vor dem Flugzeug.
    static let runwayPast = dynamic(0x142033, 0xF2F5FA)
    static let runwayAhead = dynamic(0xC3CBD8, 0x465267)
    /// Noch leere Kürzel, nur Zier.
    static let ghost = dynamic(0xA9B4C6, 0x5B6980)
    /// Gesperrter Knopf (4,7:1).
    static let disabled = dynamic(0xE1E4ED, 0x222B38)
    static let disabledInk = dynamic(0x56637A, 0xA9B5C6)
    static let card = dynamic(0xFFFFFF, 0x121821)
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
