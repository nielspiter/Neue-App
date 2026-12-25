import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "pethealth"

    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.action,
            accentSecondary: Palette.action,
            onAccent: Palette.onAction,
            fontDesign: .rounded,
            cornerRadius: 18,
            scanSymbol: "camera",
            surface: .outlined,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .bold,
            layout: LayoutVariants(
                shell: .classic,
                onboardingProgress: .segments,
                onboardingOptions: .rows,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .rounded,
                roadmap: .timeline,
                consent: .hairline,
                profile: .list
            )
        )
        theme.page = Palette.page
        return theme
    }()

    /// Neu berechnet bei jedem Sprachwechsel (die Texte des Kerns kommen aus `texts`).
    static var config: AppConfig {
        AppConfig(
            id: appID,
            displayName: "Pfotencheck",
            theme: theme,
            freeScans: 3,
            subscriptions: SubscriptionConfig(
                yearlyID: "pfotencheck.premium.yearly",
                monthlyID: "pfotencheck.premium.monthly",
                trialDays: 7,
                sampleYearlyPrice: 35.99,
                sampleMonthlyPrice: 4.49
            ),
            legal: LegalLinks(
                privacy: URL(string: "https://nielspiter.github.io/Neue-App/pfotencheck/privacy.html")!,
                terms: LegalLinks.appleStandardTerms,
                support: supportURL
            ),
            minimumAge: nil,
            showsEatingDisorderHelp: false,
            // Der Hinweis des Kerns spricht von Ärzten für Menschen; die App zeigt einen eigenen Tierarzt-Hinweis.
            showsMedicalDisclaimer: false,
            texts: KernTexts.own()
        )
    }

    static let supportURL = URL(string: "https://nielspiter.github.io/Neue-App/pfotencheck/support.html")!

    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "camera", text: T("paywall.b.checks")),
                PaywallBenefit(systemImage: "fork.knife", text: T("paywall.b.food")),
                PaywallBenefit(systemImage: "pawprint", text: T("paywall.b.allpets"))
            ],
            symbol: "pawprint",
            freeNote: T("paywall.free")
        )
    }

    /// Alle Dienste in der gewählten Sprache; beim Sprachwechsel neu erzeugt.
    @MainActor
    static func services() -> CoreServices {
        let config = Self.config
        CoreText.apply(language: AppLang.current, overrides: config.texts)
        let demo = AppLang.bundle.url(forResource: "DemoCheck", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        return CoreServices(config: config, paywall: paywall, demoResult: demo)
    }

    /// „Darf mein Tier das?“ mit Foto: gleicher Ablauf wie jeder Check (Zustimmung, Foto-Prüfung, Fehlerseite), anderes Rezept.
    static func foodConfig(context: [String: String]) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("food.camera"),
            tips: [T("food.tip.near"), T("scan.tip.light")],
            analyzingSteps: [T("food.reading"), T("food.step.list")],
            recipeID: FoodChecker.recipeID,
            sendsFineDetail: true,
            context: { context }
        )
    }

    static func scanConfig(session: CheckSession, pet: Pet?, previous: HealthCheck?) -> ScanFlowConfig {
        let area = session.area
        let species = pet?.species ?? .other
        return ScanFlowConfig(
            title: T("scan.title", Spots.areaName(area, species)),
            tips: [T(species == .bird && [.coat, .mouth, .paw].contains(area) ? "scan.tip.bird" : "scan.tip.\(area.rawValue)"), T("scan.tip.light"), T("scan.tip.calm")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: area == .figure
                ? [ExtraShot(title: T("scan.extra.top"), hint: T("scan.extra.top.hint"))]
                : [
                    ExtraShot(title: T("scan.extra.close"), hint: T("scan.extra.close.hint")),
                    ExtraShot(title: T("scan.extra.compare"), hint: T("scan.extra.compare.hint"))
                ],
            // Kontrollfotos und Fotos bei Warnzeichen: immer frei, auch nach den Gratis-Checks (Bezahlseite verspricht das).
            isFreeOfCharge: Triage.isFree(session),
            context: {
                var context: [String: String] = ["area": area.rawValue, "since": since(session.since), "general": general(session.general)]
                if let pet {
                    context["species"] = pet.species.rawValue.replacingOccurrences(of: "_", with: " ")
                    context["age_group"] = ageText(pet.ageGroup)
                    // Der Name des Tiers bleibt auf dem iPhone: die KI braucht ihn nicht.
                    if pet.weightKg > 0 { context["weight_kg"] = Weight.plain(pet.weightKg) }
                    let conditions = pet.conditions.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !conditions.isEmpty { context["conditions"] = String(conditions.prefix(200)) }
                }
                if !session.flags.isEmpty {
                    context["signs"] = session.flags.sorted().map { signs[$0] ?? $0 }.joined(separator: "; ")
                }
                if let previous {
                    let days = Dates.days(from: previous.date)
                    context["previous"] = "\(days) days ago: \(previous.headline) (urgency \(previous.urgencyRaw))"
                }
                return context
            }
        )
    }

    /// Angekreuzte Warnzeichen in Worten für die KI.
    static let signs: [String: String] = [
        "breathing": "trouble breathing", "collapse": "collapsed, cannot stand or has a seizure", "bleeding": "heavy bleeding, deep wound or bite",
        "poison": "may have eaten something toxic", "eye_injury": "injured, bulging or suddenly cloudy eye", "heat": "overheated",
        "urine": "strains but cannot urinate", "fracture": "suddenly cannot use a leg", "vomit": "vomiting or diarrhea more than twice in 24 hours",
        "belly": "swollen hard belly or unproductive retching", "cat_food": "has not eaten for more than a day",
        "rabbit_food": "has not eaten for hours or passes no droppings", "bird_fluffed": "sits fluffed up on the cage floor"
    ]

    private static func since(_ raw: String) -> String {
        switch raw {
        case "today": return "today"
        case "week": return "more than a week"
        default: return "a few days"
        }
    }

    private static func general(_ raw: String) -> String {
        switch raw {
        case "ill": return "seems clearly ill"
        case "quiet": return "a bit quiet or eats less"
        default: return "behaves and eats normally"
        }
    }

    private static func ageText(_ age: AgeGroup) -> String {
        switch age {
        case .young: return "young (under 1 year)"
        case .adult: return "adult"
        case .senior: return "senior"
        }
    }

    static var badges: [Badge] { [
        Badge(id: "first_check", title: T("badge.first_check"), detail: T("badge.first_check.d"), systemImage: "stethoscope"),
        Badge(id: "follow_up", title: T("badge.follow_up"), detail: T("badge.follow_up.d"), systemImage: "arrow.triangle.2.circlepath.camera.fill"),
        Badge(id: "all_round", title: T("badge.all_round"), detail: T("badge.all_round.d"), systemImage: "checkmark.seal.fill"),
        Badge(id: "checkup", title: T("badge.checkup"), detail: T("badge.checkup.d"), systemImage: "cross.case.fill"),
        Badge(id: "checks_10", title: T("badge.checks_10"), detail: T("badge.checks_10.d"), systemImage: "folder.fill"),
        Badge(id: "family", title: T("badge.family"), detail: T("badge.family.d"), systemImage: "pawprint.fill")
    ] }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "pawprint", bullets: [])
            ),
            OnboardingQuestion(
                id: "species", title: T("q.species.title"),
                kind: .choice(Species.allCases.map { OnboardingOption($0.rawValue, title: T("species.\($0.rawValue)")) })
            ),
            OnboardingQuestion(
                id: "age", title: T("q.age.title"),
                kind: .choice([
                    OnboardingOption("young", title: T("age.young"), subtitle: T("age.young.sub")),
                    OnboardingOption("adult", title: T("age.adult")),
                    OnboardingOption("senior", title: T("age.senior"), subtitle: T("age.senior.sub"))
                ])
            ),
            OnboardingQuestion(
                id: "concerns", title: T("q.concerns.title"),
                kind: .multiChoice(
                    [BodyArea.skin, .eye, .ear, .mouth, .coat, .figure, .paw].map {
                        OnboardingOption($0.rawValue, title: T("area.\($0.rawValue)"))
                    } + [OnboardingOption("none", title: T("q.concerns.none"))]
                )
            ),
            OnboardingQuestion(
                id: "checkup", title: T("q.checkup.title"), subtitle: T("q.checkup.sub"),
                kind: .choice([
                    OnboardingOption("lt6", title: T("q.checkup.lt6")),
                    OnboardingOption("lt12", title: T("q.checkup.lt12")),
                    OnboardingOption("gt12", title: T("q.checkup.gt12")),
                    OnboardingOption("unknown", title: T("q.checkup.unknown"))
                ])
            )
        ]
    }
}
