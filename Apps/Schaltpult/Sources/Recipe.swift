import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Kauf, Bezahlseite, Fragebogen, Typenschild-Foto.
/// Aufbau-Variante (Vorschlag, Zeile bei der Steuerung erbeten): quiet · counter · tiles · links · planThenMain · comparison ·
/// checklist · corners · stepper · filled · block, solid · tinted · monospaced, semibold. Die Menüleiste ist eigen (Stelltisch-Leiste).
enum AppRecipe {
    /// Kennung = Proxy-Rezept `proxy/src/recipes/schaltpult.ts` (Typenschild lesen).
    static let appID = "schaltpult"

    static let theme: Theme = Theme(
        accent: Palette.accent,
        accentSecondary: Palette.ink,
        onAccent: Palette.onAccent,
        fontDesign: .monospaced,
        cornerRadius: Palette.radius,
        scanSymbol: "camera.viewfinder",
        surface: .filled,
        buttonShape: .block,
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
        displayName: "Schaltpult",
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

/// Grundstil „Stellwerk“ (Platz 1, `entwuerfe/stile.json`): mattes Grüngrau, eine gelbe Meldelampe, weiße Gleislinien,
/// Ecken 2 px, Linien statt Schatten. Alle Farben und Schriften nur hier, damit ein Stilwechsel ohne Umbau geht.
enum Palette {
    static let bg = hex(0x2E3330)
    static let card = hex(0x3B423E)
    static let tint = hex(0x434A45)
    static let ink = hex(0xF1F3EC)
    static let sub = hex(0xA8B1AA)
    static let hair = hex(0x56605A)
    static let accent = hex(0xFFC61A)
    static let onAccent = hex(0x191B19)
    static let warn = hex(0xF0553A)
    static let ok = hex(0x4FD27E)
    static let radius: CGFloat = 2
    static let rule: CGFloat = 3

    static func hex(_ v: UInt32) -> Color {
        Color(red: Double((v >> 16) & 0xFF) / 255, green: Double((v >> 8) & 0xFF) / 255, blue: Double(v & 0xFF) / 255)
    }
}

/// Schriften des Stils: Oswald (Beschriftung), Titillium Web (Text), Sometype Mono (Zählwerk-Ziffern).
enum StyleFont {
    static func label(_ size: CGFloat) -> Font { .custom("Oswald", size: size, relativeTo: .headline).weight(.semibold) }
    static func text(_ size: CGFloat = 16, bold: Bool = false) -> Font {
        .custom(bold ? "TitilliumWeb-SemiBold" : "TitilliumWeb-Regular", size: size, relativeTo: .body)
    }
    static func number(_ size: CGFloat) -> Font { .custom("Sometype Mono", size: size, relativeTo: .title).weight(.bold) }
}
