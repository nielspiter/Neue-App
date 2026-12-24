import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Lichtung nutzt keinen Proxy und keine Kamera: Die Kennung "lichtung" ist nur vorgeschrieben, sie wird nie aufgerufen.
enum AppRecipe {
    static let appID = "lichtung"

    /// Kern-Gestaltung „premium“ mit Azur #1069DB als einziger Akzentfarbe (Grundstil „Saldo Karten“, DESIGN_STANDARD).
    static let theme: Theme = {
        var theme = Theme.premium(accent: Color(hex: 0x1069DB), onAccent: .white, scanSymbol: "hand.draw", layout: layout)
        // Pillen wie in der ganzen App, auch auf den Seiten des Kerns (Fragebogen, Bezahlseite).
        theme.buttonShape = .capsule
        // Schrift, Seitengrund und Blau für Text wie auf den eigenen Seiten.
        theme.typeface = LType.core
        theme.page = LStyle.bg
        theme.accentInk = LStyle.link
        return theme
    }()

    private static let layout = LayoutVariants(
        shell: .dock,
        onboardingProgress: .counter,
        onboardingOptions: .rows,
        onboardingCentered: false,
        entry: .planThenMain,
        paywall: .calm,
        discovery: .calm,
        captureFrame: .none,
        roadmap: .timeline,
        consent: .rows,
        privacyLine: .belowTitle,
        profile: .list
    )

    /// Bilderkennung von Apple auf dem iPhone (nicht übers Internet). Wird im Profil beim Datenschutz genannt.
    static let onDevice = AIService(name: "Apple", privacy: URL(string: "https://www.apple.com/legal/privacy/")!)

    /// Wird bei jedem Sprachwechsel neu gebildet, damit auch die Kern-Texte sofort mitwechseln.
    static var config: AppConfig { AppConfig(
        id: appID,
        displayName: "FotoSaldo",
        theme: theme,
        // Lichtung zählt keine Auswertungen, sondern Löschungen (150 im Monat gratis, siehe FreeAllowance).
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "lichtung.premium.yearly",
            monthlyID: "lichtung.premium.monthly",
            trialDays: 7,
            sampleYearlyPrice: 19.99,
            sampleMonthlyPrice: 2.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/lichtung/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/lichtung/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        proxy: ProxyConfig(baseURL: nil, sharedSecret: ""),
        aiService: onDevice,
        texts: texts
    ) }

    /// Kern-Texte in der App-Sprache, darüber die eigenen Wortlaute. Der Kern sagt „Premium“, die App „FotoSaldo Voll“: hier einheitlich.
    static var texts: [String: String] {
        let full = T("paywall.headline")
        var result = CoreStrings.table(LichtLanguage.current).mapValues { $0.replacingOccurrences(of: "Premium", with: full) }
        let own = [
            "settings.privacy.title": T("kern.privacy.title"),
            "settings.privacy.body": T("kern.privacy.body"),
            "settings.consent.none": T("kern.consent.none"),
            "settings.noFree": T("kern.noFree"),
            "settings.demoMode": T("kern.demoMode"),
            "settings.delete.message": T("kern.delete.message"),
            // Die Sprache wählt man oben in „Ich“; dieser Verweis öffnet die iOS-Seite der App (Fotozugriff, Mitteilungen).
            "settings.language": T("kern.settings.ios"),
            "paywall.calm.free": T("kern.paywall.free"),
            // Kurze Verweise, damit alle drei unter dem Kaufknopf in eine Zeile passen (Lichtung-D6).
            "paywall.restore": T("kern.paywall.restore"),
            "paywall.terms": T("kern.paywall.terms"),
            "paywall.privacy": T("kern.paywall.privacy"),
            // Der Kern siezt auf Französisch und Portugiesisch, die App duzt: hier einheitlich.
            "paywall.unavailable": T("kern.du.unavailable"),
            "paywall.restore.unreachable": T("kern.du.unreachable"),
            "trial.notification": T("kern.du.trialEnds"),
            "paywall.trialNote.ask": T("kern.du.remind.ask"),
            "paywall.trialNote": T("kern.du.remind"),
            "paywall.calm.cancel": T("kern.du.cancel"),
            "paywall.fine.trialDate": T("kern.du.fine"),
            "settings.cancel.help": T("kern.du.cancelHelp"),
            "settings.cancel.helpFree": T("kern.du.cancelHelpFree"),
            // Hier gehören keine „Auswertungen“ zum Abo: Durchsehen ist gratis, nur Löschen über 150 im Monat kostet.
            "onboarding.price.nofree": T("kern.price"),
            "onboarding.price.nofree.trial": T("kern.price.trial"),
            "onboarding.price.nofree.unknown": T("kern.price.unknown")
        ]
        result.merge(own) { _, new in new }
        if CoreStrings.isMixed {
            // Der Kern setzt den Abbuchungstag in der iPhone-Sprache ein; darum hier ohne Datum, aber mit derselben Aussage.
            result["paywall.calm.charge"] = T("kern.paywall.charge")
            result["paywall.fine.trialDate"] = T("kern.paywall.fine")
        }
        return result
    }

    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "trash", text: T("paywall.b.delete"), freeValue: T("paywall.b.delete.free"), premiumValue: "∞"),
                PaywallBenefit(systemImage: "text.viewfinder", text: T("paywall.b.reasons"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "hand.draw", text: T("paywall.b.pass"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "chart.bar", text: T("paywall.b.balance"), freeValue: "✓", premiumValue: "✓")
            ],
            symbol: "chart.bar.doc.horizontal",
            freeNote: T("paywall.free")
        )
    }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "chart.bar", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"),
                kind: .choice([
                    OnboardingOption("space", title: T("q.goal.space"), systemImage: "externaldrive"),
                    OnboardingOption("screenshots", title: T("q.goal.screenshots"), systemImage: "doc.text.viewfinder"),
                    OnboardingOption("series", title: T("q.goal.series"), systemImage: "square.stack"),
                    OnboardingOption("videos", title: T("q.goal.videos"), systemImage: "film")
                ])
            )
        ]
    }
}
