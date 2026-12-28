import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "menu"

    /// Schwarz für Schrift und Knöpfe (dunkel: Weiß). Das Zitronengelb gehört nur ins Tischtuch (`Tischtuch`),
    /// weil gelbe Schrift auf Weiß nicht lesbar ist.
    static let theme: Theme = {
        var theme = Theme(
            accent: Farbe.tinte,
            accentSecondary: Farbe.tinte,
            onAccent: Farbe.aufTinte,
            fontDesign: .default,
            cornerRadius: 16,
            scanSymbol: "camera",
            surface: .filled,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .classic,
                onboardingProgress: .counter,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .straightToScan,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .rounded,
                roadmap: .timeline,
                consent: .hairline,
                profile: .list
            )
        )
        theme.page = Farbe.grund
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Menüwahl",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "menuewahl.premium.yearly",
            monthlyID: "menuewahl.premium.monthly",
            trialDays: 7,
            sampleMonthlyPrice: 5.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/menuewahl/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/menuewahl/support.html")
        ),
        minimumAge: nil,
        // Ziel "leichter essen": Hilfe-Adressen bei Essstörungen im Profil anbieten.
        showsEatingDisorderHelp: true,
        showsMedicalDisclaimer: true
    )

    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: nil,
            benefits: [PaywallBenefit(systemImage: "menucard", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞")],
            symbol: "menucard"
        )
    }

    static func scanConfig(answers: OnboardingAnswers, hunger: Hunger, taste: [String: String] = [:], isRepeat: Bool = false,
                           mehrereSeiten: Bool = false, onMehrereSeiten: (() -> Void)? = nil) -> ScanFlowConfig {
        // Schalter unter dem Auslöser: an = die Kamera wartet auf Seite 2 und 3, aus = eine Seite, sofort auswerten.
        // Aus heißt auch: keine Zusatzfotos. Sonst zeigte der Kern hinter den Optionen einen zweiten Schalter „Weitere Fotos“ für dasselbe.
        let nurEineSeite = onMehrereSeiten != nil && !mehrereSeiten
        let schalter = onMehrereSeiten.map {
            AlternateEntry(title: T(mehrereSeiten ? "scan.pages.on" : "scan.pages"), systemImage: mehrereSeiten ? "checkmark" : "plus", action: $0)
        }
        return ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: nurEineSeite ? [] : [
                ExtraShot(title: T("scan.extra.page2"), hint: T("scan.extra.page2.hint")),
                ExtraShot(title: T("scan.extra.page3"), hint: T("scan.extra.page3.hint"))
            ],
            // Die Zustimmung nennt alles, was außer den Fotos mitgeht (Datenblatt in APP.md).
            consentNote: T("scan.consent.note"),
            // Dieselbe Karte noch einmal: startet auch nach der letzten Gratis-Auswertung.
            isFreeOfCharge: isRepeat,
            // Kürzel und Legenden sind klein gedruckt.
            sendsFineDetail: true,
            // Ein misslungenes Foto kostet nichts: dunkel oder unscharf fällt auf dem iPhone auf, unlesbare Karten zählt `Zaehler` nicht.
            autoAnalyzeAfterFirstShot: !mehrereSeiten,
            alternateEntries: schalter.map { [$0] } ?? [],
            context: { DinerProfile(answers: answers).context(hunger: hunger).merging(taste) { current, _ in current } }
        )
    }

    /// Für Seiten aus einem PDF: Sie sind nie verwackelt oder dunkel. Die Prüfung ruht nur bis zum Start dieser Auswertung
    /// (`beimStart`), jedes Foto danach wird wieder geprüft.
    static func ohneFotoPruefung(_ config: ScanFlowConfig, beimStart: @escaping () -> Void) -> ScanFlowConfig {
        var pdf = config
        pdf.checksPhotoQuality = false
        pdf.context = {
            beimStart()
            return config.context()
        }
        return pdf
    }

    static var badges: [Badge] { [
        Badge(id: "first_menu", title: T("badge.first_menu"), detail: T("badge.first_menu.d"), systemImage: "menucard"),
        Badge(id: "first_pick", title: T("badge.first_pick"), detail: T("badge.first_pick.d"), systemImage: "hand.point.up.left"),
        Badge(id: "waiter", title: T("badge.waiter"), detail: T("badge.waiter.d"), systemImage: "text.bubble"),
        Badge(id: "places_3", title: T("badge.places_3"), detail: T("badge.places_3.d"), systemImage: "fork.knife"),
        Badge(id: "places_10", title: T("badge.places_10"), detail: T("badge.places_10.d"), systemImage: "map"),
        Badge(id: "fit_10", title: T("badge.fit_10"), detail: T("badge.fit_10.d"), systemImage: "target"),
        Badge(id: "abroad", title: T("badge.abroad"), detail: T("badge.abroad.d"), systemImage: "globe.europe.africa")
    ] }

    /// Nach der Begrüßung (`WelcomeView`) und dem Ziel (`GoalWelcomeView`): worauf geachtet werden soll.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "restrictions", title: T("q.restrictions.title"), subtitle: T("q.restrictions.sub"),
                kind: .multiChoice(Restriction.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title, systemImage: $0.symbol)
                } + [OnboardingOption("none", title: T("q.restrictions.none"), systemImage: "checkmark.circle")])
            )
        ]
    }
}
