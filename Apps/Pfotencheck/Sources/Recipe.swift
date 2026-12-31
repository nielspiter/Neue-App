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
            texts: KernTexts.own(),
            // Rat zur Gesundheit: Nie eine alte Antwort zeigen, jedes Foto wird neu ausgewertet (Kern-Paket 2).
            reusesAnswers: false
        )
    }

    static let supportURL = URL(string: "https://nielspiter.github.io/Neue-App/pfotencheck/support.html")!

    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [],
            symbol: "pawprint",
            freeNote: T("paywall.free")
        )
    }

    /// Alle Dienste in der gewählten Sprache; beim Sprachwechsel neu erzeugt.
    @MainActor
    static func services() -> CoreServices {
        let config = Self.config
        CoreText.apply(language: AppLang.current, overrides: config.texts)
        // Die Beispiel-Antwort gibt es nur für die automatischen Bildschirmfotos. Ohne Adresse des Dienstes sagt die App ehrlich, dass nichts
        // ausgewertet wurde; nie steht ein Beispiel als Ergebnis unter dem eigenen Foto.
        let demo = ScreenshotSupport.isRunning && !UserDefaults.standard.bool(forKey: "shotNoService")
            ? ScreenshotSupport.demoData() : nil
        return CoreServices(config: config, paywall: paywall, demoResult: demo)
    }

    /// „Darf mein Tier das?“ mit Foto: gleicher Ablauf wie jeder Check (Zustimmung, Foto-Prüfung, Fehlerseite), anderes Rezept.
    static func foodConfig(context: [String: String]) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("food.camera"),
            tips: [T("food.tip.near"), T("scan.tip.light")],
            analyzingSteps: [T("food.reading"), T("food.step.list")],
            // Vor dem ersten Foto steht, wohin es geht.
            consentNote: T("welcome.privacy"),
            recipeID: FoodChecker.recipeID,
            sendsFineDetail: true,
            context: { context }
        )
    }

    /// Drei Hilfen für ein gutes Foto dieser Stelle.
    static func photoTips(area: BodyArea, species: Species) -> [String] {
        let isBirdOnly: Bool = species == .bird && [.coat, .mouth, .paw].contains(area)
        return [T(isBirdOnly ? "scan.tip.bird" : "scan.tip.\(area.rawValue)"), T("scan.tip.light"), T("scan.tip.calm")]
    }

    static func scanConfig(session: CheckSession, pet: Pet?, previous: HealthCheck?) -> ScanFlowConfig {
        let area = session.area
        let species = pet?.species ?? .other
        return ScanFlowConfig(
            title: T("scan.title", Spots.areaName(area, species)),
            tips: photoTips(area: area, species: species),
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            // Die Notiz fragt die App selbst vor dem Foto ab und prüft sie auf dem iPhone (`NoteCheck`), bevor etwas verschickt wird.
            descriptionPrompt: nil,
            extraShots: area == .figure
                ? [ExtraShot(title: T("scan.extra.top"), hint: T("scan.extra.top.hint"))]
                : [
                    ExtraShot(title: T("scan.extra.close"), hint: T("scan.extra.close.hint")),
                    ExtraShot(title: T("scan.extra.compare"), hint: T("scan.extra.compare.hint"))
                ],
            consentNote: T("welcome.privacy"),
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
                let note = NoteCheck.limited(session.note.trimmingCharacters(in: .whitespacesAndNewlines))
                if !note.isEmpty { context["description"] = note }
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
        "poison": "may have eaten or inhaled something toxic or has it on the coat (including a wrong flea product)", "eye_injury": "injured, bulging, suddenly cloudy or blind eye, or pupils of unequal size", "heat": "overheated",
        "urine": "strains but cannot urinate", "fracture": "suddenly cannot use a leg", "vomit": "vomiting or diarrhea more than twice in 24 hours (small mammals: any diarrhea)",
        "belly": "swollen hard belly or unproductive retching", "cat_food": "has not eaten for more than a day",
        "blood": "blood in urine, stool or vomit, or unexplained bruises",
        "birth": "stalled birth, green or purulent discharge, or tissue hanging from the anus, vulva or vent", "accident": "accident or fall from a height", "swallowed": "swallowed an object",
        "allergy": "swelling of the face or a sting in the mouth", "gums": "pale, blue or grey gums", "maggots": "maggots in the coat or a wound",
        "black_stool": "black tarry stool", "discharge": "pus from the vulva or straining without giving birth", "yellow": "yellow skin, ears or eyes", "blind": "suddenly cannot see",
        "bruises": "bruises or red pinpoint spots without a known cause", "drool": "sudden heavy drooling", "pupils": "pupils or eyes of unequal size",
        "ask_breath": "hard or noisy breathing at rest, or pale, blue or grey gums", "ask_worse": "suddenly much worse, cannot get up or has a seizure",
        "ask_event": "accident, hard fall, swallowed an object, overheated or suddenly drooling heavily",
        "ask_belly": "swollen belly, straining or retching without result, cannot urinate, or (birds) cannot pass an egg",
        "rabbit_food": "eats less or nothing, or passes few, small or no droppings", "other_food": "has not eaten for much longer than usual or barely moves", "bird_fluffed": "sits fluffed up on the cage floor, does not eat or sleeps unusually much"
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
}
