import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "colortype"

    /// Farblos: Tinte auf Weiß. Farbe kommt in dieser App nur aus den Paletten.
    static let theme: Theme = {
        var theme = Theme(
            accent: Ink.text,
            accentSecondary: Ink.text,
            onAccent: Ink.onText,
            fontDesign: .default,
            cornerRadius: 10,
            scanSymbol: "camera",
            surface: .outlined,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .dock,
                onboardingProgress: .bar,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .rounded,
                roadmap: .stepper,
                consent: .hairline
            )
        )
        theme.system = .premium
        theme.typeface = Theme.Typeface(regular: Face.regular, strong: Face.semibold)
        theme.page = Ink.ground
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Farbsaison",
        theme: theme,
        freeScans: 3,
        // Kein Wochenabo (Messlatte A4): Jahr und Monat.
        subscriptions: SubscriptionConfig(
            yearlyID: "farbsaison.premium.yearly",
            monthlyID: "farbsaison.premium.monthly",
            weeklyID: nil,
            trialDays: 7,
            sampleYearlyPrice: 10.99,
            sampleMonthlyPrice: 2.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/farbsaison/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/farbsaison/support.html")
        ),
        // Gesichtsfoto: erst ab 16 Jahren.
        minimumAge: 16,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        // Genau sagen, was hier gesendet wird.
        texts: coreTexts
    )

    /// Eigene Wortlaute für Kern-Seiten, immer in der gewählten Sprache.
    static var coreTexts: [String: String] {
        [
            "consent.what.title": T("consent.what.title"), "consent.what.lead": T("consent.what.lead"),
            // Ohne eingerichteten Dienst: klar sagen, was los ist und dass nichts gesendet, gespeichert oder gezählt wurde.
            "error.notConfigured": T("service.missing"),
            // Dunkle Haut vor dunkler Wand kann als „zu dunkel“ gelten; der allgemeine Tipp zum Blitz passt nicht zum Selfie.
            "quality.dark.title": T("dark.title"), "quality.dark.tip": T("dark.tip")
        ]
    }

    /// Inhalt für den Kern; gezeigt wird die eigene Bezahlseite `SeasonPaywall`.
    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [PaywallBenefit(systemImage: "camera", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞")],
        symbol: "camera"
    )

    /// Selfie: Farbtyp bestimmen. Die Angaben werden erst beim Auswerten gelesen, damit Berichtigungen sofort gelten.
    /// `forOther`: Das Selfie zeigt jemand anderen, deshalb gehen die eigenen Angaben nicht mit.
    /// `onToggleOther`: Knopf „Für jemand anderen“ in der Kamera, für den Weg ohne Licht-Blatt.
    static func faceScan(forOther: Bool = false, onToggleOther: (() -> Void)? = nil) -> ScanFlowConfig {
        // Immer gleich viele Tipps: Die Kamera zählt sie beim Öffnen und blättert weiter, auch wenn der Knopf umgelegt wird.
        let tips = [T("scan.face.tip.1"), T("scan.face.tip.4"), T("scan.face.tip.2"), T("scan.face.tip.3")]
        let other = onToggleOther.map {
            AlternateEntry(title: T(forOther ? "scan.other.on" : "scan.other"), systemImage: forOther ? "checkmark" : "person", action: $0)
        }
        return ScanFlowConfig(
            title: T("scan.face.title"),
            // Für jemand anderen steht statt der Tipps fest da, dass es ein Einverständnis braucht und nichts zählt.
            tips: forOther ? tips.map { _ in T("scan.other.tip") } : tips,
            analyzingSteps: [T("scan.face.step.1"), T("scan.face.step.2"), T("scan.face.step.3")],
            extraShots: [ExtraShot(title: T("scan.face.extra"), hint: T("scan.face.extra.hint"))],
            startsWithFrontCamera: true,
            // Ein Selfie genügt: Die Auswertung startet sofort, das Handgelenk kommt über „Weitere Fotos“ dazu (Tipp 4).
            // Ein misslungenes Selfie kostet nichts: dunkel oder unscharf fällt auf dem iPhone auf, unbrauchbare Ergebnisse zählen nicht.
            autoAnalyzeAfterFirstShot: true,
            alternateEntries: other.map { [$0] } ?? [],
            context: {
                scanContext(forOther: forOther)
            },
            capturePrivacyLine: T("scan.privacy"),
            onPhotoIssue: { _ in LightHint.showAgain() }
        )
    }

    static func scanContext(forOther: Bool) -> [String: String] {
        var context = ["shots": "selfie, then optional inner wrist", "answer_language": SeasonLanguage.effective]
        let hints = SelfHints(answers: OnboardingStore.load())
        if hints.hasAny, !forOther { context["hints"] = hints.promptValue }
        return context
    }

    static let badges: [Badge] = [
        Badge(id: "first_reading", title: T("badge.first_reading.d"), detail: T("badge.first_reading.d"), systemImage: "paintpalette.fill"),
        Badge(id: "confirmed", title: T("badge.confirmed.d"), detail: T("badge.confirmed.d"), systemImage: "checkmark.seal.fill"),
        Badge(id: "steady", title: T("badge.steady.d"), detail: T("badge.steady.d"), systemImage: "lock.fill"),
        Badge(id: "drape", title: T("badge.drape.d"), detail: T("badge.drape.d"), systemImage: "person.crop.square.filled.and.at.rectangle"),
        Badge(id: "neighbour", title: T("badge.neighbour.d"), detail: T("badge.neighbour.d"), systemImage: "arrow.left.arrow.right"),
        Badge(id: "shared", title: T("badge.shared.d"), detail: T("badge.shared.d"), systemImage: "square.and.arrow.up.fill")
    ]

    /// Fragebogen: nur Angaben, die mit ausgewertet werden (Naturhaarfarbe, gefärbt, Bräune, Adern).
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(id: "birth", title: T("q.birth.title"), subtitle: T("q.birth.sub"), kind: .birthYear),
            OnboardingQuestion(id: "hair", title: T("q.hair.title"), subtitle: T("q.hair.sub"),
                               kind: .choice(HairHint.allCases.map { OnboardingOption($0.rawValue, title: $0.title) })),
            OnboardingQuestion(id: "dyed", title: T("q.dyed.title"), subtitle: T("q.dyed.sub"),
                               kind: .choice(DyedHint.allCases.map { OnboardingOption($0.rawValue, title: $0.title) })),
            OnboardingQuestion(id: "sun", title: T("q.sun.title"), subtitle: T("q.sun.sub"),
                               kind: .choice(SunHint.allCases.map { OnboardingOption($0.rawValue, title: $0.title) })),
            OnboardingQuestion(id: "veins", title: T("q.veins.title"), subtitle: T("q.veins.sub"),
                               kind: .choice(VeinHint.allCases.map { OnboardingOption($0.rawValue, title: $0.title) }))
        ]
    }
}
