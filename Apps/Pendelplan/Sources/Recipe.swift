import SwiftUI
import PhotoCore

/// Das „Rezept“ dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    /// Kennung des Rezepts im Vermittlungs-Dienst (`proxy/src/recipes/pendelplan.ts`).
    static let appID = "pendelplan"

    /// Aufbau-Variante (Vorschlag in APP.md): klassische Leiste, Fragebogen in Schritten mit Zeilen, Plan-Assistent als
    /// Plan-Seite, Bezahlseite als Gegenüberstellung Gratis/Plus, Scan-Strahl, Dokument-Rahmen, Zeitleiste.
    /// Farben und Formen (Projektstandard „Leicht Duo“) kommen aus `Style`: Kern-Knöpfe schwarz wie in der App.
    static let theme: Theme = {
        var theme = Theme(
            accent: Style.inkFill,
            accentSecondary: Style.homeA,
            onAccent: Style.onInk,
            fontDesign: .default,
            cornerRadius: Style.radius,
            scanSymbol: "doc.text.viewfinder",
            surface: .outlined,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .grouped,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .classic,
                onboardingProgress: .segments,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .planThenMain,
                paywall: .comparison,
                discovery: .beam,
                captureFrame: .portrait,
                roadmap: .timeline,
                privacyLine: .belowTitle
            )
        )
        theme.system = .premium
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: Brand.name,
        theme: theme,
        // Foto-KI gehört zu Plus (7 Tage gratis testen). Plan, Heute und Kinder-Infos bleiben ohne Abo nutzbar.
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "pendelplan.premium.yearly",
            monthlyID: "pendelplan.premium.monthly",
            // Bewusst kein Wochenabo (Messlatte Nr. 23).
            trialDays: 7,
            sampleYearlyPrice: 29.99,
            sampleMonthlyPrice: 3.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/pendelplan/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/pendelplan/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    /// Texte des Kerns folgen der Sprachwahl im Profil und nennen das Abo beim Namen („Alternio Plus“ statt „Premium“).
    static func applyLanguage() {
        let code = LanguageSettings.effectiveCode
        CoreText.apply(language: code, overrides: [:])
        let keys = ["settings.premiumActive", "settings.getPremium", "paywall.col.premium", "paywall.pending.message",
                    "settings.cancel.help", "settings.noFree"]
        let own = Dictionary(uniqueKeysWithValues: keys.map { key in
            (key, CoreText.current(key).replacingOccurrences(of: "Premium", with: Brand.plusName))
        })
        CoreText.apply(language: code, overrides: own)
    }

    /// Ehrlich: Was gratis bleibt, steht in der linken Spalte; Plus bringt nur Zusätzliches.
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline", Brand.plusName),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "calendar", text: T("paywall.b.plan"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "sun.max", text: T("paywall.b.today"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "person.text.rectangle", text: T("paywall.b.children"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "eurosign", text: T("paywall.b.expenses"), freeValue: "–", premiumValue: "✓"),
                PaywallBenefit(systemImage: "doc.text.viewfinder", text: T("paywall.b.photo"), freeValue: "–", premiumValue: "✓"),
                PaywallBenefit(systemImage: "suitcase", text: T("paywall.b.holidays"), freeValue: "–", premiumValue: "✓"),
                PaywallBenefit(systemImage: "doc.richtext", text: T("paywall.b.report"), freeValue: "–", premiumValue: "✓")
            ],
            symbol: "arrow.left.arrow.right",
            freeNote: T("paywall.free")
        )
    }

    /// Foto eines Elternbriefs, Aushangs oder Belegs. Übertragen werden nur die Fotos, die Sprache (der Kern schickt
    /// dazu das Land) und das heutige Datum, damit Termine ohne Jahr richtig eingeordnet werden. Keine Namen.
    static func scanConfig() -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3")],
            descriptionPrompt: nil,
            extraShots: [
                ExtraShot(title: T("scan.extra.page"), hint: T("scan.extra.page.hint"))
            ],
            checksPhotoQuality: true,
            consentNote: T("scan.consent"),
            sendsFineDetail: true,
            context: { context(today: CivilDay.today) },
            capturePrivacyLine: T("scan.privacy")
        )
    }

    /// Was die Auswertung zusätzlich bekommt: nur das heutige Datum. Nie Namen, Plan, Ausgaben oder Kinder-Infos.
    static func context(today: CivilDay) -> [String: String] {
        ["today": today.iso]
    }

    /// Erlaubte Felder laut Datenblatt (APP.md) – geprüft in `DataSheetTests`.
    static let dataSheetContextKeys: Set<String> = ["today"]

    /// Fragebogen: kurze Begrüßung, Bundesland; danach der Plan-Assistent als Plan-Seite.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title", Brand.name), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "arrow.left.arrow.right", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "state", title: T("q.state.title"), subtitle: T("q.state.sub"),
                kind: .choice(GermanState.allCases.map { OnboardingOption($0.rawValue, title: $0.officialName) }
                              + [OnboardingOption("none", title: T("q.state.none"))])
            )
        ]
    }
}
