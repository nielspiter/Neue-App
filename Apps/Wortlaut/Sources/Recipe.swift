import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Aussehen nach Platz 1 der Entwurfsseite (`entwuerfe/auswahl.html`): Grundstil „Hellzeile“ v10.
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

    /// Farben der Welt „Hellzeile“ (Fassung v10, entwuerfe/abstimmung.md): fast weiß, Haarlinien statt Schatten,
    /// fast schwarze Schrift, EINE Akzentfarbe „Kopiertinte“ (Purpur) für Aufnahme, Hauptknöpfe, Zeitspalte und Sprecherspur.
    /// Im Dunkeln echtes Dunkel. (Namen der Farben aus der ersten Fassung beibehalten, damit sich wenig ändert.)
    enum Palette {
        /// Hintergrund der Seiten.
        static let paper = AppRecipe.dynamic(0xFAFAFB, 0x0B0B0F)
        /// Karten und Listenzeilen.
        static let card = AppRecipe.dynamic(0xFFFFFF, 0x16171C)
        /// Schrift.
        static let ink = AppRecipe.dynamic(0x111827, 0xF3F4F6)
        /// Nebensächliche Schrift (mindestens 4,5 : 1 auf dem Grund).
        static let muted = AppRecipe.dynamic(0x5B6270, 0xA1A6B0)
        /// Feine Linien und Ränder (Haarlinie statt Schatten).
        static let line = AppRecipe.dynamic(0xE6E7EB, 0x2A2D35)
        /// Kopiertinte: Aufnehmen, Hauptknöpfe, Zeitspalte, Sprecherspur, Markierungen.
        static let brick = AppRecipe.dynamic(0x8C1C9A, 0xD37BE0)
        /// Schrift und Zeichen auf Kopiertinte (im Dunkeln ist sie hell).
        static let onBrick = AppRecipe.dynamic(0xFFFFFF, 0x1B0A1F)
        /// Fast schwarz: Nebenknöpfe, immer mit heller Schrift (`onFir`).
        static let fir = AppRecipe.dynamic(0x111827, 0x2A2D35)
        /// Schrift auf `fir`.
        static let onFir = AppRecipe.dynamic(0xFFFFFF, 0xF3F4F6)
        /// Helle Tönung der Kopiertinte: gespieltes Wort, Fundstelle.
        static let marker = AppRecipe.dynamic(0xF6E3F8, 0x4A1F52)
        /// Zweite Stimme in der Sprecherspur (die erste ist Kopiertinte), dritte und unbekannte Stimme grau.
        static let voice2 = AppRecipe.dynamic(0x111827, 0xF3F4F6)
        static let voice3 = AppRecipe.dynamic(0xC3C7CF, 0x5B6270)
        /// Dritte benannte Stimme: helle Kopiertinte.
        static let voiceThird = AppRecipe.dynamic(0xD9A3E0, 0x8A4A95)
        /// Ältere Zeilen der Live-Abschrift.
        static let faded = AppRecipe.dynamic(0x8B93A0, 0x7C828E)
        /// Löschen: Rot, nie Kopiertinte.
        static let danger = AppRecipe.dynamic(0xD92D20, 0xFF6B5E)
    }

    /// Eigene Schrift Gantari (OFL, Resources/Fonts, `UIAppFonts` in project.yml). Wächst mit der Textgröße mit.
    enum Typo {
        static func gantari(_ size: CGFloat, _ weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
            let name: String
            switch weight {
            case .light, .thin, .ultraLight: name = "Gantari-Light"
            case .medium: name = "Gantari-Medium"
            case .semibold, .bold, .heavy, .black: name = "Gantari-SemiBold"
            default: name = "Gantari-Regular"
            }
            return Font.custom(name, size: size, relativeTo: style)
        }
    }

    /// Ecken aller Karten und Knöpfe.
    static let radius: CGFloat = 18
    /// Seitenrand aller Seiten.
    static let margin: CGFloat = 20

    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.brick,
            // Dieselbe Farbe: Verläufe des Kerns werden so zu einer ruhigen Fläche.
            accentSecondary: Palette.brick,
            onAccent: Palette.onBrick,
            fontDesign: .default,
            cornerRadius: 18,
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
                // Bezahl-Platz 1 (Entwurf v5): ruhig, ohne Farbverlauf, Preis und „was gratis bleibt“ oben, kurze Vorteil-Liste.
                // .spotlight hätte die Preise nebeneinander, aber ein dunkles Farbband (Design-Standard: verboten).
                // Alternativen bereit: .comparison (Gratis/Plus Zeile für Zeile, Entwurf v2), .timeline.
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
        displayName: "Fonotinta",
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
            "onboarding.price": T("kern.onboarding.price"),
            "onboarding.price.trial": T("kern.onboarding.price.trial"),
            "onboarding.price.free": T("kern.onboarding.price.free"),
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

/// Bausteine der Welt „Hellzeile“ (Namen aus der ersten Fassung beibehalten): Gantari für Überschriften,
/// Systemschrift für Fließtext, Karten weiß mit Haarlinie und Ecken 18.
extension View {
    /// Große Seitenüberschrift.
    func paperTitle() -> some View {
        font(AppRecipe.Typo.gantari(34, .semibold, relativeTo: .largeTitle)).foregroundStyle(AppRecipe.Palette.ink)
    }

    func paperHeading() -> some View {
        font(AppRecipe.Typo.gantari(20, .semibold, relativeTo: .title3)).foregroundStyle(AppRecipe.Palette.ink)
    }

    /// Karte: helle Fläche, feiner Rand.
    func paperCard(padding: CGFloat = 14) -> some View {
        self.padding(padding)
            .background(AppRecipe.Palette.card, in: RoundedRectangle(cornerRadius: AppRecipe.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: AppRecipe.radius, style: .continuous).stroke(AppRecipe.Palette.line, lineWidth: 1))
    }
}
