import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Kauf, Bezahlseite, Fragebogen, Typenschild-Foto.
/// Aufbau-Variante (Vorschlag, Zeile bei der Steuerung erbeten): quiet · counter · rows · links · planThenMain · calm (eigene Seite: FullView) ·
/// checklist · corners · stepper · outlined · capsule, solid · plain · default, semibold. Die Menüleiste ist eigen (Leiste mit Punkt).
enum AppRecipe {
    /// Kennung = Proxy-Rezept `proxy/src/recipes/schaltpult.ts` (Typenschild lesen).
    static let appID = "schaltpult"

    static let theme: Theme = Theme(
        accent: Palette.accent,
        accentSecondary: Palette.accent,
        onAccent: Palette.onAccent,
        fontDesign: .default,
        cornerRadius: Palette.radius,
        scanSymbol: "camera.viewfinder",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .quiet,
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .calm,
            discovery: .checklist,
            captureFrame: .corners,
            roadmap: .stepper,
            profile: .card
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Zapuno",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "schaltpult.voll.yearly",
            trialDays: 0,
            oneTime: OneTimeOffers(lifetimeID: "schaltpult.voll.lifetime", listedFirst: true),
            sampleYearlyPrice: 4.99,
            sampleMonthlyPrice: 0.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/schaltpult/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/schaltpult/support.html")
        ),
        texts: Dictionary(uniqueKeysWithValues: coreTexts.map { ($0, T("core.\($0)")) })
    )

    /// Sätze des Kerns, die in Zapuno anders lauten: durchgehend „Sie“, und der Kauf heißt überall „Zapuno Voll“.
    static let coreTexts = [
        "capture.denied", "capture.unavailable", "capture.loadFailed", "error.server", "error.consentMissing",
        "paywall.unavailable", "paywall.pending.message", "paywall.calm.free", "paywall.calm.cancel", "paywall.col.premium",
        "settings.premiumActive", "settings.getPremium", "settings.getPremium.card", "settings.delete.message",
        "settings.cancel.help", "settings.cancel.helpFree", "settings.consent.none", "settings.noFree",
        "onboarding.price", "onboarding.price.free"
    ]

    /// Preistafel (Platz 1): erst was gratis bleibt, dann nur, was „Voll“ wirklich dazugibt (Tafel, Tastatur und Apps sind gratis). Einmalkauf zuerst, kein Wochenabo.
    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("plus.free"),
        benefits: [
            PaywallBenefit(systemImage: "tv", text: T("paywall.b.devices"),
                           freeValue: "\(TVStore.freeDevices)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "camera.viewfinder", text: T("paywall.b.label"),
                           freeValue: "3", premiumValue: "∞")
        ],
        symbol: "dial.medium",
        freeNote: T("paywall.free")
    ) }

    /// Kurz: Begrüßung und eine Frage (Marke), dann direkt zum Pult.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "dial.medium", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "brand", title: T("q.brand.title"),
                kind: .choice([
                    OnboardingOption("samsung", title: "Samsung"),
                    OnboardingOption("lg", title: "LG"),
                    OnboardingOption("roku", title: "Roku"),
                    OnboardingOption("sony", title: "Sony"),
                    OnboardingOption("philips", title: "Philips"),
                    OnboardingOption("unknown", title: T("q.brand.unknown"), systemImage: "camera.viewfinder")
                ])
            )
        ]
    }

    /// Foto vom Typenschild, Menü-Bildschirm oder der alten Fernbedienung.
    static var labelScan: ScanFlowConfig {
        ScanFlowConfig(
            title: T("label.title"),
            tips: [T("label.tip1"), T("label.tip2"), T("label.tip3")],
            analyzingSteps: [T("label.step1"), T("label.step2"), T("label.step3")],
            capturePrivacyLine: T("label.privacy")
        )
    }
}

/// Grundstil „Bereitschaftslicht“ nach dem Projektstandard Design (koordination/DESIGN_STANDARD.md, 14.12.2026):
/// weißer Grund, hellgraue Tasten mit Haarlinie, keine Schatten, Systemschrift, grüner Pillenknopf,
/// EIN Akzent Signalgrün (Bereitschafts-LED, nur Lampe/OK/verbunden). Hell und dunkel. Alle Farben und Schriften nur hier.
enum Palette {
    /// Derselbe Grund wie Begrüßung, Fragebogen und Menüleiste: überall ein Ton.
    static let bg = dyn(0xFFFFFF, 0x000000)
    /// Tasten und Karten.
    static let card = dyn(0xF3F5F6, 0x1C1C1E)
    /// Gedrückte Taste.
    static let tint = dyn(0xE4E8EB, 0x2E2E33)
    static let ink = dyn(0x0B0B0F, 0xF5F5F7)
    /// Nebentexte (Blindtest e): neutrales Grau, nie kleiner als 13 pt.
    static let sub = dyn(0x62656B, 0x9CA3AF)
    static let hair = dyn(0xE3E7E9, 0x2C2C2E)
    /// Trennlinie direkt auf dem Grund (ohne Karte).
    static let line = dyn(0xDCDFE4, 0x2C2C2E)
    /// Grund der Lautstärke-Schiene.
    static let rail = dyn(0xE4E8EB, 0x26262A)
    /// Symbol der Ein/Aus-Taste.
    static let power = dyn(0xC9302C, 0xF97066)
    /// Akzent: Signalgrün (Tönung für Flächen dahinter: `accentTint`).
    static let accent = dyn(0x0B7F52, 0x34D399)
    static let accentTint = dyn(0xE7F6EF, 0x0F2A20)
    static let onAccent = dyn(0xFFFFFF, 0x0B0B0F)
    static let warn = dyn(0xD92D20, 0xF97066)
    static let caution = dyn(0xD97706, 0xFBBF24)
    static let ok = accent
    /// OK-Taste, solange der Fernseher nicht antwortet.
    static let idle = dyn(0xC9CED1, 0x4A4D52)
    static let radius: CGFloat = 20
    static let keyRadius: CGFloat = 16
    static let rule: CGFloat = 2

    static func hex(_ v: UInt32) -> Color { Color(uiColor: ui(v)) }

    private static func ui(_ v: UInt32) -> UIColor {
        UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: 1)
    }

    /// Farbe für hell und dunkel.
    static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        let l = ui(light), d = ui(dark)
        return Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? d : l })
    }
}

/// Schriften: iOS-Systemschrift (SF Pro), Ziffern in SF Pro Rounded. Größen wachsen mit der Textgröße des iPhones.
enum StyleFont {
    private static func scaled(_ size: CGFloat, _ style: UIFont.TextStyle) -> CGFloat {
        UIFontMetrics(forTextStyle: style).scaledValue(for: size)
    }
    /// Überschriften wachsen wie bei Apple langsamer als Fließtext, sonst passt bei der größten Schrift kein Wort in die Zeile.
    static func label(_ size: CGFloat) -> Font {
        .system(size: scaled(size, size >= 28 ? .largeTitle : (size >= 20 ? .title1 : .headline)), weight: .semibold)
    }
    /// Beschriftung von Tasten: Die Taste behält ihren Platz, ihr Text wächst höchstens um ein Drittel.
    static func key(_ size: CGFloat) -> Font { .system(size: min(scaled(size, .headline), size * 1.35), weight: .semibold) }
    /// Hauptknopf: höchstens anderthalbfach, damit er in einer oder zwei Zeilen bleibt.
    static func button(_ size: CGFloat) -> Font { .system(size: min(scaled(size, .headline), size * 1.5), weight: .semibold) }
    /// Menüleiste: wie bei Apple fast fest, sonst stoßen die Wörter aneinander.
    static func tab(_ on: Bool) -> Font { .system(size: min(scaled(13, .footnote), 15), weight: on ? .semibold : .regular) }
    static func keyNumber(_ size: CGFloat) -> Font { .system(size: min(scaled(size, .title1), size * 1.35), weight: .regular, design: .rounded) }
    static func text(_ size: CGFloat = 16, bold: Bool = false) -> Font {
        .system(size: scaled(size, .body), weight: bold ? .semibold : .regular)
    }
    static func number(_ size: CGFloat) -> Font { .system(size: scaled(size, .title1), weight: .regular, design: .rounded) }
}
