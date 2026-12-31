import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Metriva (intern Handfest): Angebote und Rechnungen für Handwerker, mit E-Rechnung (XRechnung) und Positionen „Aus Foto“.
enum AppRecipe {
    /// Farben der Fassung „Maßband“ (hell/dunkel). Nur hier ändern. Limette heißt nur zweierlei: gemessen (Fläche)
    /// oder bezahlt. Laufende Fristen sind grau, Überfälliges rot. Limette steht nie auf Knöpfen, Schaltern oder als Schrift.
    enum Palette {
        static let canvas = dyn(0xFFFFFF, 0x0B0B0F)
        /// Grund der Skizze, hinter dem A4-Blatt, des Briefkopfs und des Umschalters.
        static let soft = dyn(0xF6F7F9, 0x17181D)
        /// Gewählter Teil des Umschalters: liegt hell und dunkel über `soft`.
        static let raised = dyn(0xFFFFFF, 0x3A3D46)
        static let ink = dyn(0x0B0B0F, 0xF3F4F6)
        static let muted = dyn(0x5F6672, 0x9CA3AF)
        static let faint = dyn(0xA1A7B0, 0x6B7280)
        static let line = dyn(0xE8EAEE, 0x26282E)
        /// Das Maßband links neben den Fälligkeiten und seine Tagesstriche.
        static let band = dyn(0xEEF0F3, 0x1C1E24)
        static let bandTick = dyn(0x8A919C, 0x6B7280)
        /// Teilstriche, Rand kleiner Knöpfe, Linie unter Feldern.
        static let tick = dyn(0xB9BEC7, 0x4B4F58)
        static let lime = dyn(0xA3E635, 0xA3E635)
        static let tickOnLime = dyn(0x5E8A12, 0x5E8A12)
        static let onLime = dyn(0x0B0B0F, 0x0B0B0F)
        static let alert = dyn(0xC9302B, 0xFF7A73)
        /// Dasselbe Rot auf dem immer weißen Papier und der Grund einer Lücke darauf, hell und dunkel gleich.
        static let alertOnPaper = dyn(0xC9302B, 0xC9302B)
        static let gapFill = dyn(0xFDF5F4, 0xFDF5F4)
        /// Laufende Frist auf der Skala, mit ihren Teilstrichen.
        static let term = dyn(0xDADEE4, 0x383B43)
        static let tickOnTerm = dyn(0x8A919C, 0x767C87)
        /// Hauptknopf, „Neu“ und „Heute“ mit ihrer Schrift.
        static let button = dyn(0x0B0B0F, 0xF3F4F6)
        static let onButton = dyn(0xFFFFFF, 0x0B0B0F)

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
        theme.onboardingAligned = true  // Fortschritt beginnt am Textrand, Rand 20 wie überall
        theme.page = Palette.canvas  // Fragebogen und Bezahlseite auf demselben Grund wie der Rest
        return theme
    }()

    private static let base = Theme(
        accent: Palette.button,  // weiß, schwarze Kapseln; Limette nur für Gemessenes und Bezahltes
        accentSecondary: Palette.button,  // kein Farbverlauf im Symbol von Bezahlseite und Fragebogen
        onAccent: Palette.onButton,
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
        texts: CoreTexts.texts(for: LanguageSettings.shared.effectiveCode),
        // Rat zu Sicherheit nie aus einer alten Antwort: Jede Auswertung fragt neu.
        reusesAnswers: false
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

    /// Die Gewerke zur Auswahl. Gefragt wird erst beim ersten „Aus Foto“ (`TradeGate`): Nur dort ändert die Antwort etwas.
    static let trades = ["plumbing", "electrical", "painting", "carpentry", "tiling", "construction", "other"]

    static var questions: [OnboardingQuestion] {
        [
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

    /// Der Kern merkt sich die Nummer der Frage. Früher stand das Gewerk davor: Wer mitten im Fragebogen aktualisiert, rückt einmal
    /// um eine Frage zurück, sonst fiele „Kleinunternehmer“ (§ 19) unbemerkt aus. Vor dem ersten Bild aufrufen.
    static func keepQuestionAfterUpdate(_ defaults: UserDefaults = .standard) {
        let done = "handfest.questions.withoutTrade"
        guard !defaults.bool(forKey: done) else { return }
        defaults.set(true, forKey: done)
        let index = defaults.integer(forKey: questionIndexKey)
        if index > 0 { defaults.set(index - 1, forKey: questionIndexKey) }
    }

    /// Hier legt der Kern ab, bei welcher Frage der Nutzer zuletzt war.
    static let questionIndexKey = "core.onboarding.index"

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
