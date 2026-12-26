import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "allergy"

    /// Grundstil (Prüfrunde 26.12., D1): Weiß, Schrift fast schwarz, eine flache Aktionsfarbe Violett. Farbe heißt
    /// sonst nur Urteil (Rot = Treffer, Gelb = Spuren, Blaugrau = kein Treffer; nie Grün). Kein Verlauf.
    static let violet = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0x9E / 255, green: 0x82 / 255, blue: 0xEC / 255, alpha: 1)
        : UIColor(red: 0x5B / 255, green: 0x2B / 255, blue: 0xB5 / 255, alpha: 1) })

    static let theme = Theme(
        accent: violet,
        accentSecondary: violet,
        onAccent: .white,
        fontDesign: .default,
        cornerRadius: 16,
        scanSymbol: "text.viewfinder",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .bold,
        layout: LayoutVariants(
            // Flache Leiste mit Namen; die Kamera öffnet der Sucher auf „Prüfen“, kein Zusatzknopf.
            shell: .classic,
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .planThenPaywall,
            paywall: .spotlight,
            // Foto der Packung, darüber wandert eine feine Linie Zeile für Zeile.
            discovery: .beam,
            captureFrame: .corners,
            roadmap: .timeline
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Spurenfrei",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "spurenfrei.premium.yearly",
            monthlyID: "spurenfrei.premium.monthly",
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/spurenfrei/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/spurenfrei/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: true,
        // Rückfrage bei „Alle Daten löschen“ nennt, was hier wirklich gelöscht wird (Prüfrunde 26.12., P7).
        texts: ["settings.delete.message": T("delete.message")]
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "text.viewfinder", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "person.text.rectangle.fill", text: T("paywall.b.card"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "arrow.triangle.2.circlepath", text: T("paywall.b.recheck"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "plus.circle.fill", text: T("paywall.b.custom"), freeValue: "✓", premiumValue: "✓")
        ],
        symbol: "checkmark.shield.fill"
    )

    /// Angaben, die mit dem Foto an den Dienst gehen: nur die gewählte Art (Zutatenliste, Gericht, Speisekarte).
    /// Das Allergenprofil wird nicht mitgeschickt: Die KI liest nur den Text, der Abgleich läuft auf dem iPhone.
    static func scanContext(mode: CheckKind) -> [String: String] {
        switch mode {
        case .dish: return ["mode": "dish"]
        case .menu: return ["mode": "menu"]
        default: return ["mode": "label"]
        }
    }

    /// Ablauf je Art: eigener Titel, eigene Tipps und die Art als Hinweis an die KI. Kein Freitextfeld (es würde
    /// gesendet, aber nicht genutzt). Kleingedrucktes wird schärfer hochgeladen.
    static func scanConfig(mode: CheckKind = .label) -> ScanFlowConfig {
        let tips: [String]
        let title: String
        let steps: [String]
        switch mode {
        case .dish:
            title = T("scan.title.dish")
            tips = [T("scan.tip.dish.1"), T("scan.tip.dish.2")]
            steps = [T("scan.step.dish.1"), T("scan.step.dish.2"), T("scan.step.4")]
        case .menu:
            title = T("scan.title.menu")
            tips = [T("scan.tip.menu.1"), T("scan.tip.menu.2")]
            steps = [T("scan.step.menu.1"), T("scan.step.2"), T("scan.step.4")]
        default:
            title = T("scan.title")
            tips = [T("scan.tip.1"), T("scan.tip.2")]
            steps = [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")]
        }
        let extras: [ExtraShot] = mode == .menu
            ? [ExtraShot(title: T("scan.extra.more"), hint: T("scan.extra.more.hint"))]
            : [ExtraShot(title: T("scan.extra.back"), hint: T("scan.extra.back.hint"))]
        return ScanFlowConfig(
            title: title,
            tips: tips,
            analyzingSteps: steps,
            extraShots: extras,
            sendsFineDetail: mode != .dish,
            context: { scanContext(mode: mode) }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_check", title: T("badge.first_check"), detail: T("badge.first_check.d"), systemImage: "text.viewfinder"),
        Badge(id: "checks_10", title: T("badge.checks_10"), detail: T("badge.checks_10.d"), systemImage: "list.bullet.clipboard.fill"),
        Badge(id: "checks_50", title: T("badge.checks_50"), detail: T("badge.checks_50.d"), systemImage: "checkmark.shield.fill"),
        Badge(id: "card", title: T("badge.card"), detail: T("badge.card.d"), systemImage: "person.text.rectangle.fill"),
        Badge(id: "recheck", title: T("badge.recheck"), detail: T("badge.recheck.d"), systemImage: "arrow.triangle.2.circlepath"),
        Badge(id: "abroad", title: T("badge.abroad"), detail: T("badge.abroad.d"), systemImage: "globe.europe.africa.fill"),
        Badge(id: "menu", title: T("badge.menu"), detail: T("badge.menu.d"), systemImage: "menucard.fill")
    ]

    /// Kurz vor dem ersten Foto: Begrüßung, eigene Allergene, Stärke (drei Seiten).
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "checkmark.shield.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "allergens", title: T("q.allergens.title"), subtitle: T("q.allergens.sub"),
                kind: .multiChoice(Allergen.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title, subtitle: $0.examples, systemImage: $0.symbol)
                } + [OnboardingOption("none", title: T("q.allergens.none"), systemImage: "questionmark.circle")])
            ),
            OnboardingQuestion(
                id: "severity", title: T("q.severity.title"), subtitle: T("q.severity.sub"),
                kind: .choice(Severity.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title, subtitle: $0.subtitle, systemImage: $0.symbol)
                })
            )
        ]
    }
}
