import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Metriva (intern Handfest): Angebote und Rechnungen für Handwerker, mit E-Rechnung (XRechnung) und Positionen „Aus Foto“.
enum AppRecipe {
    /// Projektstandard Design 23:25 („leicht“): Hauptknopf und Text-Akzent Schwarz (hell) bzw. Limette (dunkel);
    /// Limette #A3E635 nur als Fläche/Markierung, nie als Schrift auf Weiß. Stilregister: „Metriva leicht“.
    static let ink = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0.639, green: 0.902, blue: 0.208, alpha: 1) : UIColor(red: 0.067, green: 0.071, blue: 0.078, alpha: 1) })
    /// Schrift auf der Hauptfarbe: hell = Weiß auf Schwarz, dunkel = Schwarz auf Limette.
    static let onInk = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0.067, green: 0.071, blue: 0.078, alpha: 1) : .white })
    static let lime = Color(hex: 0xA3E635)

    /// Farben der Schlussfassung v2 (entwuerfe/v2/metriva-v2.html), hell/dunkel. Nur hier ändern.
    enum Palette {
        static let canvas = dyn(0xF4F5F1, 0x0B0C0E)
        /// Unterlage, auf der ein Blatt liegt (Schreiben, Senden).
        static let desk = dyn(0xE9EBE4, 0x0B0C0E)
        static let card = dyn(0xFFFFFF, 0x1A1B1F)
        static let line = dyn(0xE1E4DB, 0x2B2D32)
        static let muted = dyn(0x5F6672, 0x9CA3AF)
        static let faint = dyn(0xA1A7B0, 0x6B7280)
        static let alert = dyn(0xC9302B, 0xF87171)
        /// Obere Linie fester Bereiche (Menüleiste, Summenleiste).
        static let edge = dyn(0xDDE0D6, 0x2B2D32)
        /// Fläche des Suchfelds.
        static let field = dyn(0xE6E9E0, 0x1F2125)
        /// Zollstock-Grün (Strich unter der Summe) und „noch im Zahlungsziel“ auf der Mengenleiste.
        static let ruler = dyn(0x8FD400, 0x8FD400)
        /// Maßband: Limette mit schwarzem Druck; überfällig Rot mit weißem, bezahlt Dunkel mit hellem Druck; Haken aus Metall.
        static let tape = dyn(0xA3E635, 0xA3E635)
        static let tapeInk = dyn(0x101418, 0x101418)
        static let tapeOverdue = dyn(0xC9302B, 0xC9302B)
        static let tapePaid = dyn(0x101418, 0x3A3F37)
        static let hook = dyn(0x5F6672, 0x9CA3AF)
        /// Erledigt (Pflichtangaben vollständig, bezahlt).
        static let ok = dyn(0x376F00, 0xA3E635)
        static let stamp = dyn(0x4B5563, 0xB4BAC4)
        static let alertSoft = dyn(0xFCEDED, 0x3A1C1D)
        static let limeSoft = dyn(0xEFF9DD, 0x22301A)
        static let limeInk = dyn(0x3F6212, 0xBEF264)
        /// Schwarz der Zahlen und Mengenleiste (dunkel: fast Weiß).
        static let ink = dyn(0x0B0B0F, 0xF3F4F6)

        private static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
            func ui(_ v: UInt32) -> UIColor {
                UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: 1)
            }
            return Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? ui(dark) : ui(light) })
        }
    }

    /// Kennung beim Proxy: „Aus Foto“ nutzt die Auswertung `repair` (Arbeit und Kostenposten aus einem Foto).
    static let appID = "repair"

    static let theme: Theme = {
        var theme = base
        theme.typeface = Theme.Typeface(regular: AppFont.regular, strong: AppFont.semibold)
        theme.page = Palette.canvas  // Fragebogen und Bezahlseite auf demselben Grund wie der Rest
        return theme
    }()

    private static let base = Theme(
        accent: ink,  // Projektstandard 23:25: weiß/kühles Grau, feine Karten, schwarze Pillenknöpfe, Akzent Limette
        accentSecondary: ink,  // kein Farbverlauf im Symbol von Bezahlseite und Fragebogen
        onAccent: onInk,
        fontDesign: .default,
        cornerRadius: 20,
        scanSymbol: "plus",
        surface: .elevated,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .grouped,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .dock,
            onboardingProgress: .bar,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .calm,
            discovery: .beam,
            captureFrame: .corners,
            roadmap: .stepper
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Metriva",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "handfest.premium.yearly",
            monthlyID: "handfest.premium.monthly",
            trialDays: 7,
            sampleYearlyPrice: 134.99, sampleMonthlyPrice: 12.99  // geplante Preise, nur für Bildschirmfotos (STORE.md)
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/handfest/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/handfest/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        // Höfliche Form, „Plus“ und die eigenen Datenschutz-Sätze; `CoreTexts.apply` hält sie beim Sprachwechsel aktuell.
        texts: CoreTexts.texts(for: LanguageSettings.shared.effectiveCode)
    )

    /// Inhalt für den Kern; gezeigt wird die eigene Seite `MetrivaPaywall`. Immer frisch gelesen, damit die Bezahlseite nach einem Sprachwechsel die neue Sprache zeigt.
    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "doc.text.fill", text: T("paywall.b.docs"), freeValue: "3", premiumValue: "∞"),
            PaywallBenefit(systemImage: "camera.viewfinder", text: T("paywall.b.photo"), freeValue: "3×", premiumValue: "∞")
        ],
        symbol: "",  // ruhig: nur Text und die Leistungen
        freeNote: T("paywall.free")
    ) }

    /// „Aus Foto“: Foto der Arbeit → Vorschläge für Positionen (bitte prüfen).
    static func photoItemsConfig(answers: OnboardingAnswers = OnboardingStore.load()) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("photo.scan.title"),
            tips: [T("photo.tip.1"), T("photo.tip.2"), T("photo.tip.3")],
            analyzingSteps: [T("photo.step.1"), T("photo.step.2"), T("photo.step.3")],
            descriptionPrompt: T("photo.describe"),
            extraShots: [
                ExtraShot(title: T("photo.extra.close"), hint: T("photo.extra.close.hint")),
                ExtraShot(title: T("photo.extra.wide"), hint: T("photo.extra.wide.hint"))
            ],
            context: { context(answers: answers) }
        )
    }

    /// Was die KI über den Betrieb wissen soll (nur Antworten aus dem Fragebogen, nichts Persönliches,
    /// keine Kunden- oder Rechnungsdaten).
    static func context(answers: OnboardingAnswers) -> [String: String] {
        var context: [String: String] = ["skill": "professional craftsman who prepares a quote or invoice for this job"]
        switch answers["trade"] {
        case "plumbing": context["tools"] = "plumbing and heating workshop"
        case "electrical": context["tools"] = "electrical installation workshop"
        case "painting": context["tools"] = "painting and decorating workshop"
        case "carpentry": context["tools"] = "carpentry workshop"
        case "tiling": context["tools"] = "tiling and flooring workshop"
        case "construction": context["tools"] = "construction and renovation business"
        case "other": context["tools"] = "general trade business"
        default: break
        }
        return context
    }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"),
                // Das Bild (`WelcomeSheet`) zeigt das Ergebnis; mehr braucht die erste Seite nicht.
                kind: .info(systemImage: "ruler", bullets: [])
            ),
            OnboardingQuestion(
                id: "trade", title: T("q.trade.title"), subtitle: T("q.trade.sub"),
                kind: .choice([
                    OnboardingOption("plumbing", title: T("q.trade.plumbing")),
                    OnboardingOption("electrical", title: T("q.trade.electrical")),
                    OnboardingOption("painting", title: T("q.trade.painting")),
                    OnboardingOption("carpentry", title: T("q.trade.carpentry")),
                    OnboardingOption("tiling", title: T("q.trade.tiling")),
                    OnboardingOption("construction", title: T("q.trade.construction")),
                    OnboardingOption("other", title: T("q.trade.other"))
                ])
            ),
            OnboardingQuestion(
                id: "smallBusiness", title: T("q.small.title"), subtitle: T("q.small.sub"),
                kind: .choice([
                    OnboardingOption("no", title: T("q.small.no"), subtitle: T("q.small.no.sub")),
                    OnboardingOption("yes", title: T("q.small.yes"), subtitle: T("q.small.yes.sub")),
                    OnboardingOption("unsure", title: T("q.small.unsure"), subtitle: T("q.small.unsure.sub"))
                ])
            ),
            OnboardingQuestion(
                id: "clients", title: T("q.clients.title"), subtitle: T("q.clients.sub"),
                kind: .choice([
                    OnboardingOption("private", title: T("q.clients.private")),
                    OnboardingOption("business", title: T("q.clients.business")),
                    OnboardingOption("mixed", title: T("q.clients.mixed"), subtitle: T("q.clients.mixed.sub"))
                ])
            )
        ]
    }

    /// Antworten des Fragebogens in die Firmendaten übernehmen: Kleinunternehmer nur bei klarem Ja; wer nur für Firmen
    /// arbeitet, bekommt die XRechnung bei neuen Rechnungen gleich dazu (abschaltbar unter „Mehr“).
    @MainActor
    static func apply(_ answers: OnboardingAnswers, to store: BillingStore) {
        var company = store.company
        if answers["smallBusiness"] == "yes" { company.isSmallBusiness = true }
        if answers["clients"] == "business" { company.prefersEInvoice = true }
        if company != store.company { store.saveCompany(company) }
    }
}
