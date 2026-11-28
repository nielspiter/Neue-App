import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "exercise"

    /// Aufbau-Zeile „Haltungscheck“ aus docs/VARIANTEN.md.
    static let theme = Theme(
        accent: Color(hex: 0xC026D3),
        accentSecondary: Color(hex: 0x6D28D9),
        onAccent: .white,
        fontDesign: .default,
        cornerRadius: 18,
        scanSymbol: "figure.strengthtraining.functional",
        surface: .elevated,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .grouped,
        headingWeight: .bold,
        layout: LayoutVariants(
            shell: .floating,
            onboardingProgress: .segments,
            onboardingOptions: .tiles,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .spotlight,
            discovery: .rings,
            captureFrame: .corners,
            roadmap: .timeline
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Haltungscheck",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "haltungscheck.premium.yearly",
            monthlyID: "haltungscheck.premium.monthly",
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/haltungscheck/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/haltungscheck/support.html")
        ),
        minimumAge: 16,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: true
    )

    static func paywall(plan: TechniquePlan?) -> PaywallContent {
        let headline: String
        if let plan {
            headline = T("paywall.headline.plan", plan.exercises.count)
        } else {
            headline = T("paywall.headline")
        }
        return PaywallContent(
            headline: headline,
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "angle", text: T("paywall.b.angles"), freeValue: "3×"),
                PaywallBenefit(systemImage: "video.fill", text: T("paywall.b.video"), freeValue: "✓"),
                PaywallBenefit(systemImage: "list.bullet.clipboard.fill", text: T("paywall.b.faults")),
                PaywallBenefit(systemImage: "chart.line.uptrend.xyaxis", text: T("paywall.b.progress")),
                PaywallBenefit(systemImage: "lock.shield.fill", text: T("paywall.b.private"))
            ],
            symbol: "figure.strengthtraining.functional"
        )
    }

    /// Analyse-Ablauf für eine Übung: Foto von der Seite, optional von vorn.
    static func scanConfig(exercise: Exercise, plan: TechniquePlan?, previous: TechniqueCheck?) -> ScanFlowConfig {
        ScanFlowConfig(
            title: exercise.title,
            tips: [T("scan.tip.side"), exercise.checkpoint, T("scan.tip.timer")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.start"), hint: T("scan.extra.start.hint")),
                ExtraShot(title: T("scan.extra.front"), hint: T("scan.extra.front.hint"))
            ],
            context: { analysisContext(exercise: exercise, plan: plan, previous: previous) }
        )
    }

    /// Angaben für die KI. Keine Namen, nur was die Einschätzung verbessert.
    static func analysisContext(exercise: Exercise, plan: TechniquePlan?, previous: TechniqueCheck?, now: Date = .now) -> [String: String] {
        var context: [String: String] = [
            "exercise": exercise.rawValue,
            "checkpoint": exercise.checkpointPrompt,
            "photos": "side view of the key position, then optional side view of the start position, then optional front view"
        ]
        if let plan {
            context["experience"] = plan.experience
            context["equipment"] = plan.equipment
            context["goal"] = plan.goal.promptText
        }
        if let previous, previous.exercise == exercise.rawValue {
            context["previous_score"] = String(previous.score)
            context["previous_faults"] = previous.codes.joined(separator: ", ")
            let days = Calendar.current.dateComponents([.day], from: previous.date, to: now).day ?? 0
            context["previous_days_ago"] = String(max(days, 0))
        }
        return context
    }

    static let badges: [Badge] = [
        Badge(id: "first_check", title: T("badge.first_check"), detail: T("badge.first_check.d"), systemImage: "camera.viewfinder"),
        Badge(id: "three_exercises", title: T("badge.three_exercises"), detail: T("badge.three_exercises.d"), systemImage: "square.grid.3x1.below.line.grid.1x2"),
        Badge(id: "score_80", title: T("badge.score_80"), detail: T("badge.score_80.d"), systemImage: "star.circle.fill"),
        Badge(id: "score_90", title: T("badge.score_90"), detail: T("badge.score_90.d"), systemImage: "crown.fill"),
        Badge(id: "fault_fixed", title: T("badge.fault_fixed"), detail: T("badge.fault_fixed.d"), systemImage: "wrench.and.screwdriver.fill"),
        Badge(id: "drills_10", title: T("badge.drills_10"), detail: T("badge.drills_10.d"), systemImage: "repeat.circle.fill"),
        Badge(id: "plus_15", title: T("badge.plus_15"), detail: T("badge.plus_15.d"), systemImage: "arrow.up.right.circle.fill"),
        Badge(id: "all_green", title: T("badge.all_green"), detail: T("badge.all_green.d"), systemImage: "checkmark.seal.fill")
    ]

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "figure.strengthtraining.functional", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"),
                kind: .choice([
                    OnboardingOption("strength", title: T("q.goal.strength"), subtitle: T("q.goal.strength.sub"), systemImage: "bolt.fill"),
                    OnboardingOption("muscle", title: T("q.goal.muscle"), subtitle: T("q.goal.muscle.sub"), systemImage: "dumbbell.fill"),
                    OnboardingOption("fitness", title: T("q.goal.fitness"), subtitle: T("q.goal.fitness.sub"), systemImage: "heart.fill"),
                    OnboardingOption("comeback", title: T("q.goal.comeback"), subtitle: T("q.goal.comeback.sub"), systemImage: "arrow.uturn.backward.circle.fill")
                ])
            ),
            OnboardingQuestion(id: "birthYear", title: T("q.birth.title"), subtitle: T("q.birth.sub"), kind: .birthYear),
            OnboardingQuestion(
                id: "experience", title: T("q.exp.title"),
                kind: .choice([
                    OnboardingOption("beginner", title: T("q.exp.beginner"), subtitle: T("q.exp.beginner.sub"), systemImage: "leaf.fill"),
                    OnboardingOption("intermediate", title: T("q.exp.intermediate"), subtitle: T("q.exp.intermediate.sub"), systemImage: "flame.fill"),
                    OnboardingOption("advanced", title: T("q.exp.advanced"), subtitle: T("q.exp.advanced.sub"), systemImage: "bolt.horizontal.fill")
                ])
            ),
            OnboardingQuestion(
                id: "equipment", title: T("q.equipment.title"), subtitle: T("q.equipment.sub"),
                kind: .choice([
                    OnboardingOption("home", title: T("q.equipment.home"), subtitle: T("q.equipment.home.sub"), systemImage: "house.fill"),
                    OnboardingOption("gym", title: T("q.equipment.gym"), subtitle: T("q.equipment.gym.sub"), systemImage: "building.2.fill"),
                    OnboardingOption("both", title: T("q.equipment.both"), systemImage: "arrow.left.arrow.right")
                ])
            ),
            OnboardingQuestion(
                id: "exercises", title: T("q.exercises.title"), subtitle: T("q.exercises.sub"),
                kind: .multiChoice(Exercise.allCases.map { exercise in
                    OnboardingOption(exercise.rawValue, title: exercise.title, systemImage: exercise.symbol)
                })
            ),
            OnboardingQuestion(
                id: "sessions", title: T("q.sessions.title"), subtitle: T("q.sessions.sub"),
                kind: .choice([
                    OnboardingOption("2", title: T("q.sessions.2"), systemImage: "2.circle.fill"),
                    OnboardingOption("3", title: T("q.sessions.3"), systemImage: "3.circle.fill"),
                    OnboardingOption("4", title: T("q.sessions.4"), systemImage: "4.circle.fill"),
                    OnboardingOption("5", title: T("q.sessions.5"), systemImage: "5.circle.fill")
                ])
            ),
            OnboardingQuestion(
                id: "pain", title: T("q.pain.title"), subtitle: T("q.pain.sub"),
                kind: .choice([
                    OnboardingOption("no", title: T("q.pain.no"), systemImage: "checkmark.circle.fill"),
                    OnboardingOption("sometimes", title: T("q.pain.sometimes"), systemImage: "exclamationmark.circle.fill"),
                    OnboardingOption("yes", title: T("q.pain.yes"), subtitle: T("q.pain.yes.sub"), systemImage: "cross.case.fill")
                ])
            ),
            OnboardingQuestion(
                id: "setup", title: T("q.setup.title"), subtitle: T("q.setup.sub"),
                kind: .info(systemImage: "iphone", bullets: [T("q.setup.b1"), T("q.setup.b2"), T("q.setup.b3")])
            )
        ]
    }
}
