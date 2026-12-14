import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Aussehen nach der Empfehlung der Entwurfsseite (`entwuerfe/auswahl.html`): Grunddesign „Graphit“.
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

    /// Farben der Welt „Graphit“: kühles Hellgrau, fast schwarze Schrift, Korallenrot nur für Aufnehmen,
    /// Marker-Gelb für das gespielte Wort. Im Dunkeln: fast schwarzer Grund mit warmem Weiß.
    /// (Namen der Farben aus der ersten Fassung beibehalten, damit sich wenig ändert.)
    enum Palette {
        /// Hintergrund der Seiten.
        static let paper = AppRecipe.dynamic(0xF2F3F5, 0x0E0F13)
        /// Karten und Listenzeilen.
        static let card = AppRecipe.dynamic(0xFFFFFF, 0x1A1C22)
        /// Schrift.
        static let ink = AppRecipe.dynamic(0x14161B, 0xF3F1EB)
        /// Nebensächliche Schrift.
        static let muted = AppRecipe.dynamic(0x5B606B, 0xA3A6AE)
        /// Feine Linien und Ränder.
        static let line = AppRecipe.dynamic(0xE3E5EA, 0x2A2D35)
        /// Koralle: nur für Aufnehmen und Wichtiges (Markierungen).
        static let brick = AppRecipe.dynamic(0xEE4B3B, 0xFF5A4C)
        /// Graphit: Fläche für Hauptknöpfe und die Vertrauens-Karte, immer mit heller Schrift (`onFir`).
        static let fir = AppRecipe.dynamic(0x14161B, 0x2A2D35)
        /// Schrift auf Graphit.
        static let onFir = AppRecipe.dynamic(0xFFFFFF, 0xF3F1EB)
        /// Marker-Gelb: gespieltes Wort, Fundstelle.
        static let marker = AppRecipe.dynamic(0xFFE38A, 0x5A4A12)
    }

    /// Ecken aller Karten und Knöpfe.
    static let radius: CGFloat = 14

    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.brick,
            accentSecondary: Palette.fir,
            onAccent: .white,
            fontDesign: .default,
            cornerRadius: 14,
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
                // Bezahl-Empfehlung (Variante 3): Gratis und Plus Zeile für Zeile nebeneinander.
                paywall: .comparison,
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

    /// Bezahlseite nach Bezahl-Empfehlung (Variante 3): Gratis und Plus Zeile für Zeile nebeneinander.
    /// Die Gratis-Spalte muss stimmen: 3 Gespräche je Woche (`Allowance`), 2 eigene Ordner (`FoldersView`),
    /// PDF, Untertitel und Zusammenfassung nur mit Plus (`TranscriptView`).
    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "mic", text: T("paywall.b.unlimited"), freeValue: T("paywall.free.week"), premiumValue: T("paywall.all")),
            PaywallBenefit(systemImage: "clock", text: T("paywall.b.length"), freeValue: T("paywall.any"), premiumValue: T("paywall.any")),
            PaywallBenefit(systemImage: "magnifyingglass", text: T("paywall.b.search"), freeValue: "✓"),
            PaywallBenefit(systemImage: "doc.richtext", text: T("paywall.b.export")),
            PaywallBenefit(systemImage: "folder", text: T("paywall.b.folders"), freeValue: "2", premiumValue: T("paywall.all")),
            PaywallBenefit(systemImage: "sparkles", text: T("paywall.b.summary"))
        ],
        symbol: "text.bubble",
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

/// Bausteine der Welt „Graphit“ (Namen aus der ersten Fassung beibehalten): Systemschrift ohne Serifen,
/// Überschriften halbfett, Karten weiß mit feinem Rand und Ecken 14.
extension View {
    /// Große Seitenüberschrift.
    func paperTitle() -> some View {
        font(.system(.largeTitle, design: .default, weight: .semibold)).foregroundStyle(AppRecipe.Palette.ink)
    }

    func paperHeading() -> some View {
        font(.system(.title3, design: .default, weight: .semibold)).foregroundStyle(AppRecipe.Palette.ink)
    }

    /// Karte: helle Fläche, feiner Rand.
    func paperCard(padding: CGFloat = 14) -> some View {
        self.padding(padding)
            .background(AppRecipe.Palette.card, in: RoundedRectangle(cornerRadius: AppRecipe.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: AppRecipe.radius, style: .continuous).stroke(AppRecipe.Palette.line, lineWidth: 1))
    }
}
