import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Aussehen nach Platz 1 der Entwurfsseite („Tinte & Papier“, Gesamt-B1), vorläufig bis zur Wahl des Inhabers.
enum AppRecipe {
    /// Kein Proxy-Rezept: Wortlaut schickt nichts an einen KI-Dienst.
    static let appID = "wortlaut"

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    /// Farben der Welt „Tinte & Papier“ (im Dunkeln: Nacht mit warmem Papierweiß).
    enum Palette {
        static let paper = AppRecipe.dynamic(0xF6F0E4, 0x15171C)
        static let card = AppRecipe.dynamic(0xFFFBF2, 0x1F2229)
        static let ink = AppRecipe.dynamic(0x1F2A26, 0xF2EEE6)
        static let muted = AppRecipe.dynamic(0x5C625C, 0xB9B4AA)
        static let line = AppRecipe.dynamic(0xE4DACA, 0x2E3138)
        /// Ziegelrot: nur für Aufnehmen und Wichtiges.
        static let brick = AppRecipe.dynamic(0xB8452A, 0xE0714F)
        /// Tanne: „bleibt auf dem Gerät“, Sprecher „Ich“.
        static let fir = AppRecipe.dynamic(0x2F5D50, 0x6CC3B2)
        static let marker = AppRecipe.dynamic(0xF3D9CF, 0x4A2A22)
    }

    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.brick,
            accentSecondary: Palette.fir,
            onAccent: .white,
            fontDesign: .serif,
            cornerRadius: 16,
            scanSymbol: "mic.fill",
            surface: .outlined,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .dock,
                onboardingProgress: .counter,
                onboardingOptions: .tiles,
                entry: .straightToScan,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .none,
                roadmap: .stepper,
                privacyLine: .belowTitle
            )
        )
        theme.system = .premium
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Wortlaut",
        theme: theme,
        freeScans: Allowance.freePerWeek,
        subscriptions: SubscriptionConfig(
            yearlyID: "wortlaut.premium.yearly",
            monthlyID: "wortlaut.premium.monthly",
            // Bewusst kein Wochenabo (Messlatte Nr. 23).
            weeklyID: nil,
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/wortlaut/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/wortlaut/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        // Kern-Texte, die von „Auswertungen“ sprechen oder duzen, in der Sprache dieser App.
        texts: [
            "paywall.calm.free": T("kern.paywall.calm.free"),
            "paywall.calm.charge": T("kern.paywall.calm.charge"),
            "paywall.calm.cancel": T("kern.paywall.calm.cancel"),
            "paywall.trialNote": T("kern.paywall.trialNote"),
            "paywall.trialNote.ask": T("kern.paywall.trialNote.ask")
        ]
    )

    /// Bezahlseite nach Bezahl-B1: was gratis bleibt, steht zuerst.
    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "mic.fill", text: T("paywall.b.unlimited"), freeValue: T("paywall.free.week"), premiumValue: "∞"),
            PaywallBenefit(systemImage: "text.alignleft", text: T("paywall.b.length"), freeValue: "✓"),
            PaywallBenefit(systemImage: "magnifyingglass", text: T("paywall.b.search"), freeValue: "✓"),
            PaywallBenefit(systemImage: "folder.fill", text: T("paywall.b.folders")),
            PaywallBenefit(systemImage: "square.and.arrow.up", text: T("paywall.b.export")),
            PaywallBenefit(systemImage: "sparkles", text: T("paywall.b.summary"))
        ],
        symbol: "text.bubble.fill",
        freeNote: T("paywall.freeNote")
    )

    /// Kurzer Einstieg (`.straightToScan`): Begrüßung, Hinweis zur Einwilligung, dann sofort die erste Aufnahme.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "text.bubble.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "use", title: T("q.use.title"),
                kind: .choice([
                    OnboardingOption("health", title: T("q.use.health"), systemImage: "stethoscope"),
                    OnboardingOption("school", title: T("q.use.school"), systemImage: "graduationcap.fill"),
                    OnboardingOption("work", title: T("q.use.work"), systemImage: "briefcase.fill"),
                    OnboardingOption("other", title: T("q.use.other"), systemImage: "ellipsis.bubble.fill")
                ])
            ),
            OnboardingQuestion(
                id: "consent", title: T("q.consent.title"), subtitle: T("q.consent.sub"),
                kind: .info(systemImage: "person.2.wave.2.fill", bullets: [T("q.consent.b1"), T("q.consent.b2")])
            )
        ]
    }

    /// Ordner, die nach dem Einstieg passend zur Antwort angelegt werden.
    static func starterFolders(for use: String?) -> [String] {
        switch use {
        case "health": return [T("folder.health"), T("folder.work")]
        case "school": return [T("folder.school"), T("folder.study")]
        case "work": return [T("folder.work"), T("folder.health")]
        default: return [T("folder.health"), T("folder.work")]
        }
    }
}

/// Serifen-Überschrift der Welt „Tinte & Papier“.
extension View {
    func paperTitle() -> some View {
        font(.system(.largeTitle, design: .serif, weight: .semibold)).foregroundStyle(AppRecipe.Palette.ink)
    }

    func paperHeading() -> some View {
        font(.system(.title3, design: .serif, weight: .semibold)).foregroundStyle(AppRecipe.Palette.ink)
    }

    /// Karte auf Papier: helle Fläche, feiner Rand.
    func paperCard(padding: CGFloat = 14) -> some View {
        self.padding(padding)
            .background(AppRecipe.Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(AppRecipe.Palette.line, lineWidth: 1))
    }
}
