import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "hair"

    /// Bewusst ohne Verlauf, Serifen und Kartenstapel: helle Seite, dunkle Schrift, Signalton nur für „heute“ und „verändert“.
    static let theme: Theme = {
        var theme = Theme(
            accent: Ink.button,
            accentSecondary: Ink.button,
            onAccent: Ink.onButton,
            fontDesign: .default,
            cornerRadius: 14,
            scanSymbol: "camera",
            surface: .outlined,
            buttonShape: .rounded,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .regular,
            layout: LayoutVariants(
                shell: .classic,
                onboardingProgress: .counter,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .none,
                roadmap: .timeline,
                consent: .hairline,
                privacyLine: .belowShutter,
                profile: .list
            )
        )
        theme.page = Ink.page
        return theme
    }()

    /// Bild auf der Begrüßung und der Bezahlseite: ein Haarfeld, das neue und fehlende Striche zeigt, keine Zunahme.
    static let heroLevels: [HairZone: DensityLevel] = [.hairline: .thin, .top: .medium, .crown: .medium]
    static let heroPrevious: [HairZone: DensityLevel] = [.hairline: .medium, .top: .medium, .crown: .thin]

    static let freeChecks = 3

    static let config = AppConfig(
        id: appID,
        displayName: "Haarbild",
        theme: theme,
        freeScans: freeChecks,
        subscriptions: SubscriptionConfig(
            yearlyID: "haarbild.premium.yearly",
            // Kein Wochen-Abo: Haar verändert sich über Monate (Messlatte, Bericht 03).
            monthlyID: "haarbild.premium.monthly",
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/haarbild/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/haarbild/support.html")
        ),
        minimumAge: 18,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: true
    )

    @MainActor
    static func services(plan: HairPlan?) -> CoreServices {
        var demo: Data?
        #if DEBUG
        // Beispiel-Ergebnis nur beim Entwickeln und für Bildschirmfotos. In der echten App nie: Ohne eingerichteten
        // Dienst käme sonst zu eigenen Fotos eine erfundene Einschätzung.
        demo = Bundle.main.url(forResource: "DemoHairCheck", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        #endif
        return CoreServices(config: config, paywall: paywall(plan: plan), demoResult: demo)
    }

    static func paywall(plan: HairPlan?) -> PaywallContent {
        PaywallContent(
            headline: plan.map { T("paywall.headline.plan", $0.currentEnd().monthYear) } ?? T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "camera", text: T("paywall.b.checks")),
                PaywallBenefit(systemImage: "checklist", text: T("paywall.b.care"))
            ],
            symbol: "",
            freeNote: T("paywall.free", freeChecks)
        )
    }

    /// Analyse-Ablauf: Haaransatz, dann optional Oberkopf und Wirbel. Die Frage zum Bild stellt man erst im Ergebnis.
    static func scanConfig(plan: HairPlan?, previous: HairCheck?, treatments: [Treatment] = []) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            extraShots: [
                ExtraShot(title: T("scan.extra.top"), hint: T("scan.extra.top.hint")),
                ExtraShot(title: T("scan.extra.crown"), hint: T("scan.extra.crown.hint"))
            ],
            consentNote: T("scan.consent"),
            referenceImages: templates(previous),
            // Wasserwaage: gleicher Winkel bei jedem Check. Lagesensor nur auf dem Gerät, nichts davon wird gesendet.
            showsLevel: true,
            context: { analysisContext(plan: plan, previous: previous, treatments: treatments) }
        )
    }

    /// Vorlage je Aufnahme: das eigene Foto vom letzten Mal, sonst ein gezeichneter Umriss.
    static func templates(_ previous: HairCheck?) -> [UIImage] {
        let own = referenceImages(previous)
        return own + HairZone.allCases.dropFirst(own.count).map(HeadOutline.image)
    }

    /// Fotos des letzten verlässlichen Checks als durchscheinende Vorlage in der Kamera, in Aufnahme-Reihenfolge.
    /// Fehlt eine Zone, endet die Reihe dort, damit kein Foto über der falschen Aufnahme liegt. Bleibt auf dem Gerät.
    static func referenceImages(_ previous: HairCheck?) -> [UIImage] {
        guard let previous else { return [] }
        var images: [UIImage] = []
        for zone in HairZone.allCases {
            guard let data = previous.zonePhoto(zone), let image = UIImage(data: data) else { break }
            images.append(image)
        }
        return images
    }

    /// Angaben für die KI (Datenblatt in APP.md). Keine Namen, keine Behandlungen, keine früheren Werte.
    static func analysisContext(plan: HairPlan?, previous: HairCheck?, treatments: [Treatment] = [], now: Date = .now) -> [String: String] {
        var context: [String: String] = ["photos": "hairline from the front, then optional top of the head from above, then optional crown from behind"]
        if let plan {
            context["sex"] = plan.sex.rawValue
            context["age"] = String(plan.age)
            context["concern"] = plan.concernPrompt
            context["onset"] = plan.onsetPrompt
            context["hair_type"] = plan.hairType
            context["washes_per_week"] = String(plan.washesPerWeek)
        }
        // Nur ob es einen früheren Check gibt, nicht dessen Werte und keine Behandlungen:
        // Beides könnte das Urteil färben (Messlatte 3.0, Datenblatt). Die Veränderung rechnet das iPhone selbst aus.
        if previous != nil { context["has_previous"] = "yes" }
        return context
    }

    static var badges: [Badge] { [
        Badge(id: "first_check", title: T("badge.first_check"), detail: T("badge.first_check.d"), systemImage: "camera.aperture"),
        Badge(id: "all_zones", title: T("badge.all_zones"), detail: T("badge.all_zones.d"), systemImage: "circle.grid.3x3.fill"),
        Badge(id: "compare_ready", title: T("badge.compare_ready"), detail: T("badge.compare_ready.d"), systemImage: "square.2.layers.3d"),
        Badge(id: "checks_4", title: T("badge.checks_4"), detail: T("badge.checks_4.d"), systemImage: "calendar.badge.checkmark"),
        Badge(id: "care_7", title: T("badge.care_7"), detail: T("badge.care_7.d"), systemImage: "flame.fill"),
        Badge(id: "care_50", title: T("badge.care_50"), detail: T("badge.care_50.d"), systemImage: "leaf.fill"),
        Badge(id: "steady", title: T("badge.steady"), detail: T("badge.steady.d"), systemImage: "equal.circle.fill"),
        Badge(id: "half_year", title: T("badge.half_year"), detail: T("badge.half_year.d"), systemImage: "flag.checkered")
    ] }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "camera", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "concern", title: T("q.concern.title"), subtitle: T("q.concern.sub"),
                kind: .choice([
                    OnboardingOption("temples", title: T("q.concern.temples"), subtitle: T("q.concern.temples.sub")),
                    OnboardingOption("top", title: T("q.concern.top"), subtitle: T("q.concern.top.sub")),
                    OnboardingOption("crown", title: T("q.concern.crown"), subtitle: T("q.concern.crown.sub")),
                    OnboardingOption("part", title: T("q.concern.part"), subtitle: T("q.concern.part.sub")),
                    OnboardingOption("general", title: T("q.concern.general"), subtitle: T("q.concern.general.sub")),
                    OnboardingOption("care", title: T("q.concern.care"), subtitle: T("q.concern.care.sub"))
                ])
            ),
            OnboardingQuestion(
                id: "sex", title: T("q.sex.title"), subtitle: T("q.sex.sub"),
                kind: .choice([
                    OnboardingOption("male", title: T("q.sex.male")),
                    OnboardingOption("female", title: T("q.sex.female")),
                    OnboardingOption("other", title: T("q.sex.other"))
                ])
            ),
            OnboardingQuestion(id: "birthYear", title: T("q.birth.title"), subtitle: T("q.birth.sub"), kind: .birthYear),
            OnboardingQuestion(
                id: "onset", title: T("q.onset.title"), subtitle: T("q.onset.sub"),
                kind: .choice([
                    OnboardingOption("sudden", title: T("q.onset.sudden"), subtitle: T("q.onset.sudden.sub")),
                    OnboardingOption("months", title: T("q.onset.months")),
                    OnboardingOption("years", title: T("q.onset.years")),
                    OnboardingOption("unsure", title: T("q.onset.unsure"))
                ]),
                isVisible: { $0["concern"] != "care" }
            ),
            OnboardingQuestion(
                id: "hairType", title: T("q.type.title"),
                kind: .choice([
                    OnboardingOption("straight", title: T("q.type.straight")),
                    OnboardingOption("wavy", title: T("q.type.wavy")),
                    OnboardingOption("curly", title: T("q.type.curly")),
                    OnboardingOption("coily", title: T("q.type.coily"))
                ])
            ),
            OnboardingQuestion(
                id: "washes", title: T("q.washes.title"), subtitle: T("q.washes.sub"),
                kind: .number(unit: T("q.washes.unit"), range: 1...7, step: 1, defaultValue: { _ in 3 })
            ),
            OnboardingQuestion(
                id: "care", title: T("q.care.title"), subtitle: T("q.care.sub"),
                kind: .multiChoice([
                    OnboardingOption("shampoo", title: T("q.care.shampoo")),
                    OnboardingOption("massage", title: T("q.care.massage")),
                    OnboardingOption("doctor", title: T("q.care.doctor"), subtitle: T("q.care.doctor.sub")),
                    OnboardingOption("nothing", title: T("q.care.nothing"), isExclusive: true)
                ])
            )
        ]
    }
}
