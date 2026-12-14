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

    /// Kennung beim Proxy: „Aus Foto“ nutzt die Auswertung `repair` (Arbeit und Kostenposten aus einem Foto).
    static let appID = "repair"

    static let theme = Theme(
        accent: ink,  // Projektstandard 23:25: weiß/kühles Grau, feine Karten, SF Pro, schwarze Pillenknöpfe, Akzent Limette
        accentSecondary: lime,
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
            paywall: .timeline,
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
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/handfest/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/handfest/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "doc.text.fill", text: T("paywall.b.docs"), freeValue: "3", premiumValue: "∞"),
            PaywallBenefit(systemImage: "checkmark.seal.fill", text: T("paywall.b.einvoice"), freeValue: "✓"),
            PaywallBenefit(systemImage: "arrow.right.doc.on.clipboard", text: T("paywall.b.convert"), freeValue: "✓"),
            PaywallBenefit(systemImage: "camera.viewfinder", text: T("paywall.b.photo"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "eurosign.circle.fill", text: T("paywall.b.payments"), freeValue: "✓")
        ],
        symbol: "doc.text.fill"
    )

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
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "doc.text.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "trade", title: T("q.trade.title"), subtitle: T("q.trade.sub"),
                kind: .choice([
                    OnboardingOption("plumbing", title: T("q.trade.plumbing"), systemImage: "drop.fill"),
                    OnboardingOption("electrical", title: T("q.trade.electrical"), systemImage: "bolt.fill"),
                    OnboardingOption("painting", title: T("q.trade.painting"), systemImage: "paintbrush.fill"),
                    OnboardingOption("carpentry", title: T("q.trade.carpentry"), systemImage: "hammer.fill"),
                    OnboardingOption("tiling", title: T("q.trade.tiling"), systemImage: "square.grid.3x3.fill"),
                    OnboardingOption("construction", title: T("q.trade.construction"), systemImage: "building.2.fill"),
                    OnboardingOption("other", title: T("q.trade.other"), systemImage: "wrench.and.screwdriver.fill")
                ])
            ),
            OnboardingQuestion(
                id: "smallBusiness", title: T("q.small.title"), subtitle: T("q.small.sub"),
                kind: .choice([
                    OnboardingOption("no", title: T("q.small.no"), subtitle: T("q.small.no.sub"), systemImage: "percent"),
                    OnboardingOption("yes", title: T("q.small.yes"), subtitle: T("q.small.yes.sub"), systemImage: "minus.circle"),
                    OnboardingOption("unsure", title: T("q.small.unsure"), subtitle: T("q.small.unsure.sub"), systemImage: "questionmark.circle")
                ])
            ),
            OnboardingQuestion(
                id: "clients", title: T("q.clients.title"), subtitle: T("q.clients.sub"),
                kind: .choice([
                    OnboardingOption("private", title: T("q.clients.private"), systemImage: "house.fill"),
                    OnboardingOption("business", title: T("q.clients.business"), systemImage: "briefcase.fill"),
                    OnboardingOption("mixed", title: T("q.clients.mixed"), subtitle: T("q.clients.mixed.sub"), systemImage: "person.2.fill")
                ])
            ),
            OnboardingQuestion(
                id: "einvoice", title: T("q.einvoice.title"), subtitle: T("q.einvoice.sub"),
                kind: .info(systemImage: "checkmark.seal.fill", bullets: [T("q.einvoice.b1"), T("q.einvoice.b2"), T("q.einvoice.b3")])
            )
        ]
    }

    /// Antworten des Fragebogens in die Firmendaten übernehmen (Kleinunternehmer nur bei klarem Ja).
    @MainActor
    static func apply(_ answers: OnboardingAnswers, to store: BillingStore) {
        guard answers["smallBusiness"] == "yes", !store.company.isSmallBusiness else { return }
        var company = store.company
        company.isSmallBusiness = true
        store.saveCompany(company)
    }
}
