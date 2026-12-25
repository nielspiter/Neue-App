import SwiftUI
import PhotoCore

/// Rezept der App: Kauf, Texte und das Aussehen der Kern-Ansichten (Kamera, Wartebild).
/// Begrüßung, „Ich“, Bezahlseite und Zustimmung sind eigene Ansichten; eine Menüleiste gibt es nicht.
enum AppRecipe {
    /// Kennung = Proxy-Rezept `proxy/src/recipes/schaltpult.ts` (Typenschild lesen).
    static let appID = "schaltpult"

    static let theme: Theme = Theme(
        accent: Palette.blue,
        accentSecondary: Palette.blue,
        onAccent: Palette.onBlue,
        fontDesign: .default,
        cornerRadius: 24,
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

    /// Berechnet, damit die Texte der gewählten Sprache folgen.
    static var config: AppConfig { AppConfig(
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
        texts: chosenCoreTexts.merging(coreTexts.map { ($0, T("core.\($0)")) }) { $1 }
    ) }

    /// Der Kern richtet sich nach der Sprache des iPhones. Ist in „Ich“ eine andere gewählt, bekommt er alle seine Sätze in dieser.
    private static var chosenCoreTexts: [String: String] {
        guard !AppLang.choice.isEmpty, let core = Bundle.main.url(forResource: "PhotoCore_PhotoCore", withExtension: "bundle").flatMap(Bundle.init(url:)),
              let table = core.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: AppLang.current)
        else { return [:] }
        return NSDictionary(contentsOf: table) as? [String: String] ?? [:]
    }

    /// Dienste des Kerns mit den Texten der gewählten Sprache.
    @MainActor
    static func services() -> CoreServices {
        let demo = Bundle.main.url(forResource: "DemoLabel", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        return CoreServices(config: config, paywall: paywall, demoResult: demo)
    }

    /// Sätze des Kerns, die in Zapuno anders lauten: durchgehend „Sie“, und der Kauf heißt überall „Zapuno Voll“.
    static let coreTexts = [
        "capture.denied", "capture.unavailable", "capture.loadFailed", "capture.freeLeft", "error.server", "error.consentMissing",
        "error.offline", "error.rateLimited", "error.unreadable", "error.paused", "quality.dark.tip", "quality.blurry.tip",
        "paywall.unavailable", "paywall.pending.message", "paywall.calm.free", "paywall.calm.cancel", "paywall.col.premium",
        "settings.cancel.help"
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
        symbol: "tv",
        freeNote: T("paywall.free")
    ) }

    /// Foto vom Typenschild, Menü-Bildschirm oder der alten Fernbedienung.
    static var labelScan: ScanFlowConfig {
        ScanFlowConfig(
            title: T("label.title"),
            // Genau ein Satz: wo das Schild ist und was hilft, wenn der Fernseher an der Wand hängt.
            tips: [T("label.tip")],
            analyzingSteps: [T("label.step1"), T("label.step2"), T("label.step3")],
            // Das prüft `LabelScanView` selbst, bevor der Kern das Foto bekommt: Sonst öffnete „Neues Foto“ die Kamera des Kerns.
            checksPhotoQuality: false,
            capturePrivacyLine: T("label.privacy")
        )
    }
}
