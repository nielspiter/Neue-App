import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "lawn"

    static let theme: Theme = {
        var theme = Theme(
            accent: Rasen.ink,
            accentSecondary: Rasen.halm,
            onAccent: Rasen.onInk,
            fontDesign: .default,
            cornerRadius: 18,
            scanSymbol: "camera",
            surface: .outlined,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .classic,
                onboardingProgress: .counter,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .portrait,
                roadmap: .cards,
                consent: .hairline,
                profile: .list
            )
        )
        theme.page = Rasen.bg
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Rasenrat",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "rasenrat.premium.yearly",
            monthlyID: "rasenrat.premium.monthly",
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/rasenrat/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/rasenrat/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        texts: ["error.notConfigured": T("core.error.notConfigured")],
        // Rat zu Sicherheit nie aus einer alten Antwort: Jede Auswertung fragt neu.
        reusesAnswers: false
    )

    /// Pflichtangabe des Kerns; gezeigt wird überall die eigene Seite `RasenPaywall`.
    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.free"),
        benefits: [PaywallBenefit(systemImage: "camera", text: T("paywall.headline"))],
        symbol: "leaf"
    )

    static func scanConfig(mode: CheckMode, profile: LawnProfile, isFollowUp: Bool) -> ScanFlowConfig {
        let southern = Hemisphere.isSouthern()
        return ScanFlowConfig(
            title: T("scan.title.\(mode.rawValue)"),
            tips: mode == .weed
                ? [T("scan.tip.weed.1"), T("scan.tip.weed.2"), T("scan.tip.light")]
                : [T("scan.tip.lawn.1"), T("scan.tip.lawn.2"), T("scan.tip.light")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: mode == .weed
                ? [ExtraShot(title: T("scan.extra.leaf"), hint: T("scan.extra.leaf.hint")),
                   ExtraShot(title: T("scan.extra.root"), hint: T("scan.extra.root.hint"))]
                : [ExtraShot(title: T("scan.extra.close"), hint: T("scan.extra.close.hint")),
                   ExtraShot(title: T("scan.extra.spot"), hint: T("scan.extra.spot.hint"))],
            consentNote: T("consent.note"),
            // Nachfotos einer gespeicherten Stelle bleiben gratis, auch wenn die Gratis-Prüfungen verbraucht sind.
            isFreeOfCharge: isFollowUp,
            // Ein Foto vom Rasen reicht: Es wird gleich ausgewertet, ein unscharfes meldet vorher das iPhone. Nahaufnahme und
            // Problemstelle gibt es über „Weitere Fotos“. Fürs Unkraut helfen Blatt und Wuchsform, dort bleibt der Ablauf.
            autoAnalyzeAfterFirstShot: mode == .lawn,
            // Datenblatt (APP.md): nur was die Auswertung braucht. Kein Standort, kein Stellen-Name, keine Sorgen und
            // kein früheres Ergebnis, damit nichts das Urteil färbt; den Vergleich rechnet das Gerät.
            context: {
                [
                    "mode": mode.rawValue,
                    "lawn_use": useText(profile.use),
                    "sun": profile.sun.rawValue,
                    "climate": climateText(profile.climate),
                    "month": monthName(Heute.month),
                    "hemisphere": southern ? "southern" : "northern"
                ]
            }
        )
    }

    private static func useText(_ use: LawnUse) -> String {
        switch use {
        case .ornamental: return "ornamental lawn"
        case .family: return "family and play lawn"
        case .shade: return "shady lawn"
        case .new: return "newly sown or laid lawn (first year)"
        }
    }

    private static func climateText(_ climate: Climate) -> String {
        switch climate {
        case .mild: return "mild (e.g. Rhine valley, coast)"
        case .normal: return "average central European"
        case .cold: return "cold or high altitude (late spring)"
        }
    }

    private static func monthName(_ month: Int) -> String {
        let names = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
        return names[max(0, min(11, month - 1))]
    }

    static var promises: [String] { ["q.promise.b1", "q.promise.b2", "q.promise.b3"].map { T($0) } }

    static let badges: [Badge] = [
        Badge(id: "first_check", title: T("badge.first_check"), detail: T("badge.first_check.d"), systemImage: "camera.macro"),
        Badge(id: "first_weed", title: T("badge.first_weed"), detail: T("badge.first_weed.d"), systemImage: "leaf.fill"),
        Badge(id: "first_task", title: T("badge.first_task"), detail: T("badge.first_task.d"), systemImage: "checkmark.circle.fill"),
        Badge(id: "spot", title: T("badge.spot"), detail: T("badge.spot.d"), systemImage: "mappin.and.ellipse"),
        Badge(id: "all_good", title: T("badge.all_good"), detail: T("badge.all_good.d"), systemImage: "trophy.fill"),
        Badge(id: "season", title: T("badge.season"), detail: T("badge.season.d"), systemImage: "calendar")
    ]

    /// Nur Fragen, deren Antwort Plan oder Menge ändert. Die Zusagen stehen auf der Planseite (`promises`).
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "use", title: T("q.use.title"),
                kind: .choice(LawnUse.allCases.map {
                    OnboardingOption($0.rawValue, title: T("use.\($0.rawValue)"), subtitle: T("use.\($0.rawValue).sub"), systemImage: $0.symbol)
                })
            ),
            OnboardingQuestion(
                id: "sun", title: T("q.sun.title"),
                kind: .choice([
                    OnboardingOption("sunny", title: T("sun.sunny"), systemImage: "sun.max.fill"),
                    OnboardingOption("partial", title: T("sun.partial"), systemImage: "cloud.sun.fill"),
                    OnboardingOption("shady", title: T("sun.shady"), systemImage: "tree.fill")
                ])
            ),
            OnboardingQuestion(
                id: "worries", title: T("q.worries.title"),
                kind: .multiChoice([
                    OnboardingOption("moss", title: T("worry.moss"), systemImage: "aqi.medium"),
                    OnboardingOption("weeds", title: T("worry.weeds"), systemImage: "camera.macro"),
                    OnboardingOption("bare", title: T("worry.bare"), systemImage: "circle.dashed"),
                    OnboardingOption("patches", title: T("worry.patches"), systemImage: "drop.halffull"),
                    OnboardingOption("thin", title: T("worry.thin"), systemImage: "line.3.horizontal.decrease"),
                    OnboardingOption("none", title: T("worry.none"), systemImage: "checkmark.seal.fill")
                ])
            ),
            OnboardingQuestion(
                id: "area", title: T("q.area.title"), subtitle: T("q.area.sub"),
                kind: .number(unit: "m²", range: 10...3000, step: 10, defaultValue: { _ in 150 })
            ),
            OnboardingQuestion(
                id: "climate", title: T("q.climate.title"), subtitle: T("q.climate.sub"),
                kind: .choice(Climate.allCases.map {
                    OnboardingOption($0.rawValue, title: T("climate.\($0.rawValue)"), subtitle: T("climate.\($0.rawValue).sub"),
                                     systemImage: $0 == .mild ? "sun.max.fill" : ($0 == .cold ? "snowflake" : "cloud.sun.fill"))
                })
            )
        ]
    }
}
