import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "hair"

    /// Bewusst ohne Verlauf, Serifen und Kartenstapel: weiße Seite, dunkle Schrift, Hellblau nur für „hier beginnt das neueste Foto“.
    static let theme: Theme = {
        var theme = Theme(
            accent: Ink.button,
            accentSecondary: Ink.button,
            onAccent: Ink.onButton,
            fontDesign: .default,
            cornerRadius: 14,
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

    static let freeChecks = 3

    /// Gemachte Gratis-Checks, gezählt wie alles andere: „2 von 3“.
    @MainActor
    static func freeUsed(_ core: CoreServices) -> Int {
        ScreenshotSupport.sampleFreeUsed ?? min(core.gate.freeScansUsed, core.gate.freeScans)
    }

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
        var config = Self.config
        // Bildschirmfoto der Kamera: so viele Gratis-Checks, wie nach den Beispieldaten übrig sind, ohne den echten Zähler anzufassen.
        if ScreenshotSupport.showCamera, let used = ScreenshotSupport.sampleFreeUsed {
            config.freeScans = max(freeChecks - used, 1)
        }
        return CoreServices(config: config, paywall: paywall(plan: plan), demoResult: demo)
    }

    /// Inhalt für den Kern. Zu sehen ist überall die eigene Seite `HairPaywall`.
    static func paywall(plan: HairPlan?) -> PaywallContent {
        PaywallContent(headline: T("paywall.headline"), subheadline: "", benefits: [], symbol: "")
    }

    /// Analyse-Ablauf: Haaransatz, dann optional Oberkopf und Wirbel. Die Frage zum Bild stellt man erst im Ergebnis.
    static func scanConfig(plan: HairPlan?, previous: HairCheck?, treatments: [Treatment] = []) -> ScanFlowConfig {
        let count = HairZone.allCases.count
        var config = ScanFlowConfig(
            title: T("scan.shot", HairZone.hairline.title, 1, count),
            // Kein zweiter Hinweis oben: Es steht genau einer an der Naht, siehe `levelText`.
            tips: [],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            extraShots: [
                ExtraShot(title: T("scan.shot", HairZone.top.title, 2, count), hint: T("scan.extra.top.hint")),
                ExtraShot(title: T("scan.shot", HairZone.crown.title, 3, count), hint: T("scan.extra.crown.hint"))
            ],
            consentNote: T("scan.consent"),
            referenceImages: templates(previous),
            // Wasserwaage: gleicher Winkel bei jedem Check. Lagesensor nur auf dem Gerät, nichts davon wird gesendet.
            showsLevel: true,
            context: { analysisContext(plan: plan, previous: previous, treatments: treatments) },
            // Der ganze Satz steht vor der Aufnahme (`CaptureGuideSheet`) und auf der Zustimmungs-Seite.
            capturePrivacyLine: T("scan.private")
        )
        // Die Vorlagen sind selbst durchsichtig: links das alte Foto, rechts läuft das Kamerabild.
        config.referenceOpacity = 1
        let ready = readyText(previous)
        config.levelText = { levelText($0, ready: ready) }
        return config
    }

    /// Was zu tun ist, sobald das iPhone gerade ist. Gilt für alle drei Aufnahmen; liegt nur zu einem Teil ein altes Foto
    /// vor, wechseln Foto und Umriss, und es bleibt beim kurzen „Passt so“.
    static func readyText(_ previous: HairCheck?) -> String {
        switch referenceImages(previous).count {
        case 0: return T("scan.tip")
        case HairZone.allCases.count: return T("scan.tip.seam")
        default: return T("scan.level.ok")
        }
    }

    /// Der eine Hinweis der Kamera: erst, wohin man das iPhone drehen soll, dann `ready`.
    static func levelText(_ reading: LevelReading, ready: String = T("scan.level.ok")) -> String? {
        if reading.isLevel { return ready }
        let degrees = Int(reading.deviation.rounded())
        if reading.isFlat { return T("scan.level.flat", degrees) }
        return reading.roll > 0 ? T("scan.level.left", degrees) : T("scan.level.right", degrees)
    }

    /// Vorlage je Aufnahme: die linke Hälfte des eigenen Fotos vom letzten Mal, sonst ein gezeichneter Umriss.
    static func templates(_ previous: HairCheck?) -> [UIImage] {
        let date = previous?.date ?? .now
        let own = referenceImages(previous).map { SeamTemplate.image(from: $0, date: date) }
        return own + HairZone.allCases.dropFirst(own.count).map(HeadOutline.image)
    }

    /// Fotos des letzten verlässlichen Checks für die Vorlage in der Kamera, in Aufnahme-Reihenfolge.
    /// Fehlt eine Zone, endet die Reihe dort, damit kein Foto über der falschen Aufnahme liegt. Bleibt auf dem Gerät.
    static func referenceImages(_ previous: HairCheck?) -> [UIImage] {
        guard let previous else { return [] }
        var images: [UIImage] = []
        for zone in HairZone.allCases {
            guard let image = previous.zoneImage(zone) else { break }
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
            context["onset"] = plan.onsetPrompt(now: now)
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
                    OnboardingOption("male", title: T("q.sex.male"), subtitle: T("q.sex.male.sub")),
                    OnboardingOption("female", title: T("q.sex.female"), subtitle: T("q.sex.female.sub")),
                    OnboardingOption("other", title: T("q.sex.other"), subtitle: T("q.sex.other.sub"))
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
