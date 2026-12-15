import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Kauf, Bezahlseite, Fragebogen, Typenschild-Foto.
/// Aufbau-Variante (Vorschlag, Zeile bei der Steuerung erbeten): quiet · counter · tiles · links · planThenMain · comparison ·
/// checklist · corners · stepper · filled · capsule, solid · tinted · default, semibold. Die Menüleiste ist eigen (Leiste mit Punkt).
enum AppRecipe {
    /// Kennung = Proxy-Rezept `proxy/src/recipes/schaltpult.ts` (Typenschild lesen).
    static let appID = "schaltpult"

    static let theme: Theme = Theme(
        accent: Palette.accent,
        accentSecondary: Palette.primary,
        onAccent: Palette.onAccent,
        fontDesign: .default,
        cornerRadius: Palette.radius,
        scanSymbol: "camera.viewfinder",
        surface: .filled,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .tinted,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .quiet,
            onboardingProgress: .counter,
            onboardingOptions: .tiles,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .comparison,
            discovery: .checklist,
            captureFrame: .corners,
            roadmap: .stepper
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
        )
    )

    /// Preistafel (Platz 1): erst was gratis bleibt, dann was „Voll“ dazugibt. Einmalkauf zuerst, kein Wochenabo.
    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "tv", text: T("paywall.b.devices"),
                           freeValue: "\(TVStore.freeDevices)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "rectangle.grid.2x2", text: T("paywall.b.tafel")),
            PaywallBenefit(systemImage: "keyboard", text: T("paywall.b.keyboard")),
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
                    OnboardingOption("samsung", title: "Samsung", systemImage: "tv"),
                    OnboardingOption("lg", title: "LG", systemImage: "tv"),
                    OnboardingOption("roku", title: "Roku", systemImage: "tv"),
                    OnboardingOption("sony", title: "Sony", systemImage: "tv"),
                    OnboardingOption("philips", title: "Philips", systemImage: "tv"),
                    OnboardingOption("unknown", title: T("q.brand.unknown"), systemImage: "questionmark.square")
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
/// weißer bzw. kühl-heller Grund, weiße Karten mit sehr leichtem Schatten, Systemschrift, schwarzer Pillenknopf,
/// EIN Akzent Signalgrün (Bereitschafts-LED, nur Lampe/OK/verbunden). Hell und dunkel. Alle Farben und Schriften nur hier.
enum Palette {
    static let bg = dyn(0xF6F7F9, 0x0B0B0F)
    static let card = dyn(0xFFFFFF, 0x1C1C1E)
    static let tint = dyn(0xEEF0F3, 0x26262A)
    static let ink = dyn(0x0B0B0F, 0xF5F5F7)
    /// Nebentexte (Blindtest e): neutrales Grau, nie kleiner als 13 pt.
    static let sub = dyn(0x6B6B70, 0x9CA3AF)
    static let hair = dyn(0xECEDF0, 0x2C2C2E)
    /// Skalenstriche am Lautstärke-Rad (kräftiger als `hair`).
    static let tick = dyn(0xC7C9CF, 0x4A4A50)
    /// Akzent: Signalgrün (Tönung für Flächen dahinter: `accentTint`).
    static let accent = dyn(0x087F55, 0x34D399)
    static let accentTint = dyn(0xE7F6EF, 0x0F2A20)
    static let onAccent = dyn(0xFFFFFF, 0x0B0B0F)
    /// Hauptknopf: Schwarz (dunkel: Weiß).
    static let primary = dyn(0x0B0B0F, 0xF5F5F7)
    static let onPrimary = dyn(0xFFFFFF, 0x0B0B0F)
    static let warn = dyn(0xD92D20, 0xF97066)
    static let caution = dyn(0xD97706, 0xFBBF24)
    static let ok = accent
    static let shadow = Color.black.opacity(0.05)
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
    static func label(_ size: CGFloat) -> Font { .system(size: scaled(size, .headline), weight: .semibold) }
    static func text(_ size: CGFloat = 16, bold: Bool = false) -> Font {
        .system(size: scaled(size, .body), weight: bold ? .semibold : .regular)
    }
    static func number(_ size: CGFloat) -> Font { .system(size: scaled(size, .title1), weight: .regular, design: .rounded) }
}
