import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "hair"

    /// Zeile „Haarbild“ aus docs/VARIANTEN.md (Welle 2).
    static let theme = Theme(
        accent: Color(hex: 0x8E3B6B),
        accentSecondary: Color(hex: 0xD9825B),
        onAccent: .white,
        fontDesign: .serif,
        cornerRadius: 22,
        scanSymbol: "camera.aperture",
        surface: .elevated,
        buttonShape: .rounded,
        buttonFill: .gradient,
        backdrop: .grouped,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .floating,
            onboardingProgress: .bar,
            onboardingOptions: .rows,
            onboardingCentered: true,
            entry: .planThenMain,
            paywall: .timeline,
            discovery: .rings,
            captureFrame: .portrait,
            roadmap: .cards
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Haarbild",
        theme: theme,
        freeScans: 2,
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

    static func paywall(plan: HairPlan?) -> PaywallContent {
        let headline: String
        if let plan {
            headline = T("paywall.headline.plan", plan.blockEnd.formatted(.dateTime.month(.wide).year()))
        } else {
            headline = T("paywall.headline")
        }
        return PaywallContent(
            headline: headline,
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "camera.aperture", text: T("paywall.b.checks")),
                PaywallBenefit(systemImage: "square.2.layers.3d", text: T("paywall.b.compare")),
                PaywallBenefit(systemImage: "list.bullet.clipboard", text: T("paywall.b.care")),
                PaywallBenefit(systemImage: "lock.shield.fill", text: T("paywall.b.private"))
            ],
            symbol: "camera.aperture"
        )
    }

    /// Analyse-Ablauf: Haaransatz, dann optional Oberkopf und Wirbel.
    static func scanConfig(plan: HairPlan?, previous: HairCheck?, treatments: [Treatment] = []) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.top"), hint: T("scan.extra.top.hint")),
                ExtraShot(title: T("scan.extra.crown"), hint: T("scan.extra.crown.hint"))
            ],
            context: { analysisContext(plan: plan, previous: previous, treatments: treatments) }
        )
    }

    /// Angaben für die KI. Keine Namen, nur das, was die Einschätzung verbessert.
    static func analysisContext(plan: HairPlan?, previous: HairCheck?, treatments: [Treatment] = [], now: Date = .now) -> [String: String] {
        var context: [String: String] = ["photos": "hairline from the front, then optional top of the head from above, then optional crown from behind"]
        if let plan {
            context["sex"] = plan.sex.rawValue
            context["age"] = String(plan.age)
            context["concern"] = plan.concernPrompt
            context["onset"] = plan.onsetPrompt
            context["family"] = plan.family
            context["hair_type"] = plan.hairType
            context["washes_per_week"] = String(plan.washesPerWeek)
        }
        if let previous, previous.densityIndex > 0 {
            context["previous_density"] = String(format: "%.1f", previous.densityIndex)
            if let analysis = previous.analysis, analysis.hasStage {
                context["previous_stage"] = "\(analysis.scale) \(analysis.stageLow)-\(analysis.stageHigh)"
            }
            let days = Calendar.current.dateComponents([.day], from: previous.date, to: now).day ?? 0
            context["previous_days_ago"] = String(max(days, 0))
        }
        if !treatments.isEmpty {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withFullDate]
            context["treatments"] = treatments.prefix(5).map { item in
                let name = String(item.name.prefix(60))
                let end = item.end.map { " until \(formatter.string(from: $0))" } ?? ""
                return "\(name) since \(formatter.string(from: item.start))\(end)"
            }.joined(separator: "; ")
        }
        return context
    }

    static let badges: [Badge] = [
        Badge(id: "first_check", title: T("badge.first_check"), detail: T("badge.first_check.d"), systemImage: "camera.aperture"),
        Badge(id: "all_zones", title: T("badge.all_zones"), detail: T("badge.all_zones.d"), systemImage: "circle.grid.3x3.fill"),
        Badge(id: "compare_ready", title: T("badge.compare_ready"), detail: T("badge.compare_ready.d"), systemImage: "square.2.layers.3d"),
        Badge(id: "checks_4", title: T("badge.checks_4"), detail: T("badge.checks_4.d"), systemImage: "calendar.badge.checkmark"),
        Badge(id: "care_7", title: T("badge.care_7"), detail: T("badge.care_7.d"), systemImage: "flame.fill"),
        Badge(id: "care_50", title: T("badge.care_50"), detail: T("badge.care_50.d"), systemImage: "leaf.fill"),
        Badge(id: "steady", title: T("badge.steady"), detail: T("badge.steady.d"), systemImage: "equal.circle.fill"),
        Badge(id: "half_year", title: T("badge.half_year"), detail: T("badge.half_year.d"), systemImage: "flag.checkered")
    ]

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "camera.aperture", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "concern", title: T("q.concern.title"), subtitle: T("q.concern.sub"),
                kind: .choice([
                    OnboardingOption("temples", title: T("q.concern.temples"), subtitle: T("q.concern.temples.sub"), systemImage: "arrow.up.left.and.arrow.down.right"),
                    OnboardingOption("top", title: T("q.concern.top"), subtitle: T("q.concern.top.sub"), systemImage: "circle.dashed"),
                    OnboardingOption("crown", title: T("q.concern.crown"), subtitle: T("q.concern.crown.sub"), systemImage: "tornado"),
                    OnboardingOption("part", title: T("q.concern.part"), subtitle: T("q.concern.part.sub"), systemImage: "line.diagonal"),
                    OnboardingOption("general", title: T("q.concern.general"), subtitle: T("q.concern.general.sub"), systemImage: "wind"),
                    OnboardingOption("care", title: T("q.concern.care"), subtitle: T("q.concern.care.sub"), systemImage: "leaf.fill")
                ])
            ),
            OnboardingQuestion(
                id: "sex", title: T("q.sex.title"), subtitle: T("q.sex.sub"),
                kind: .choice([
                    OnboardingOption("male", title: T("q.sex.male"), systemImage: "person.fill"),
                    OnboardingOption("female", title: T("q.sex.female"), systemImage: "person.fill"),
                    OnboardingOption("other", title: T("q.sex.other"), systemImage: "person.2.fill")
                ])
            ),
            OnboardingQuestion(id: "birthYear", title: T("q.birth.title"), subtitle: T("q.birth.sub"), kind: .birthYear),
            OnboardingQuestion(
                id: "onset", title: T("q.onset.title"), subtitle: T("q.onset.sub"),
                kind: .choice([
                    OnboardingOption("sudden", title: T("q.onset.sudden"), subtitle: T("q.onset.sudden.sub"), systemImage: "exclamationmark.circle.fill"),
                    OnboardingOption("months", title: T("q.onset.months"), systemImage: "calendar"),
                    OnboardingOption("years", title: T("q.onset.years"), systemImage: "hourglass"),
                    OnboardingOption("unsure", title: T("q.onset.unsure"), systemImage: "questionmark.circle")
                ]),
                isVisible: { $0["concern"] != "care" }
            ),
            OnboardingQuestion(
                id: "family", title: T("q.family.title"), subtitle: T("q.family.sub"),
                kind: .choice([
                    OnboardingOption("yes", title: T("q.family.yes"), systemImage: "person.3.fill"),
                    OnboardingOption("no", title: T("q.family.no"), systemImage: "person.fill.xmark"),
                    OnboardingOption("unknown", title: T("q.family.unknown"), systemImage: "questionmark.circle")
                ])
            ),
            OnboardingQuestion(
                id: "hairType", title: T("q.type.title"),
                kind: .choice([
                    OnboardingOption("straight", title: T("q.type.straight"), systemImage: "line.3.horizontal"),
                    OnboardingOption("wavy", title: T("q.type.wavy"), systemImage: "water.waves"),
                    OnboardingOption("curly", title: T("q.type.curly"), systemImage: "scribble"),
                    OnboardingOption("coily", title: T("q.type.coily"), systemImage: "scribble.variable")
                ])
            ),
            OnboardingQuestion(
                id: "washes", title: T("q.washes.title"), subtitle: T("q.washes.sub"),
                kind: .number(unit: T("q.washes.unit"), range: 1...7, step: 1, defaultValue: { _ in 3 })
            ),
            OnboardingQuestion(
                id: "care", title: T("q.care.title"), subtitle: T("q.care.sub"),
                kind: .multiChoice([
                    OnboardingOption("shampoo", title: T("q.care.shampoo"), systemImage: "drop.fill"),
                    OnboardingOption("massage", title: T("q.care.massage"), systemImage: "hand.raised.fingers.spread.fill"),
                    OnboardingOption("doctor", title: T("q.care.doctor"), subtitle: T("q.care.doctor.sub"), systemImage: "stethoscope"),
                    OnboardingOption("nothing", title: T("q.care.nothing"), systemImage: "minus.circle")
                ])
            ),
            OnboardingQuestion(
                id: "rhythm", title: T("q.rhythm.title"), subtitle: T("q.rhythm.sub"),
                kind: .choice([
                    OnboardingOption("4", title: T("q.rhythm.4"), subtitle: T("q.rhythm.4.sub"), systemImage: "calendar.badge.checkmark"),
                    OnboardingOption("6", title: T("q.rhythm.6"), systemImage: "calendar"),
                    OnboardingOption("8", title: T("q.rhythm.8"), systemImage: "calendar.circle")
                ])
            ),
            OnboardingQuestion(
                id: "ready", title: T("q.ready.title"), subtitle: T("q.ready.sub"),
                kind: .info(systemImage: "light.max", bullets: [T("q.ready.b1"), T("q.ready.b2"), T("q.ready.b3")])
            )
        ]
    }
}
