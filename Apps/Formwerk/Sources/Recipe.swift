import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "physique"

    static let theme = Theme(
        accent: Color(hex: 0x0FA3A3),
        accentSecondary: Color(hex: 0x4F5BD5),
        onAccent: .white,
        fontDesign: .default,
        cornerRadius: 20,
        scanSymbol: "figure.stand",
        surface: .filled,
        buttonShape: .rounded,
        buttonFill: .gradient,
        backdrop: .plain,
        headingWeight: .heavy,
        layout: LayoutVariants(
            shell: .floating,
            onboardingProgress: .bar,
            onboardingOptions: .tiles,
            onboardingCentered: true,
            entry: .planThenMain,
            paywall: .spotlight,
            discovery: .rings,
            captureFrame: .portrait,
            roadmap: .timeline,
            consent: .panel,
            privacyLine: .belowTitle
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Formwerk",
        theme: theme,
        freeScans: 2,
        subscriptions: SubscriptionConfig(
            yearlyID: "formwerk.premium.yearly",
            monthlyID: "formwerk.premium.monthly",
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/formwerk/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/formwerk/support.html")
        ),
        minimumAge: 18,
        showsEatingDisorderHelp: true,
        showsMedicalDisclaimer: true,
        texts: [
            "consent.title": T("kern.consent.title"),
            "consent.send.title": T("kern.consent.send.title"),
            "consent.send.detail": T("kern.consent.send.detail"),
            "consent.local.title": T("kern.consent.local.title"),
            "consent.local.detail": T("kern.consent.local.detail"),
            "consent.control.title": T("kern.consent.control.title"),
            "consent.control.detail": T("kern.consent.control.detail"),
            "consent.agree": T("kern.consent.agree"),
            "capture.private": T("kern.capture.private")
        ]
    )

    static func paywall(plan: BodyPlan?) -> PaywallContent {
        let headline: String
        if let plan {
            headline = T("paywall.headline.plan", plan.blockEnd.formatted(.dateTime.day().month(.wide)))
        } else {
            headline = T("paywall.headline")
        }
        return PaywallContent(
            headline: headline,
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "figure.stand", text: T("paywall.b.checkins")),
                PaywallBenefit(systemImage: "rectangle.split.2x1.fill", text: T("paywall.b.compare")),
                PaywallBenefit(systemImage: "scope", text: T("paywall.b.focus")),
                PaywallBenefit(systemImage: "lock.shield.fill", text: T("paywall.b.private"))
            ],
            symbol: "figure.strengthtraining.traditional"
        )
    }

    /// Analyse-Ablauf: Vorderseite, dann optional Seite und Rücken.
    static func scanConfig(plan: BodyPlan?, previous: CheckIn?) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.side"), hint: T("scan.extra.side.hint")),
                ExtraShot(title: T("scan.extra.back"), hint: T("scan.extra.back.hint"))
            ],
            // Letzte Check-in-Fotos durchscheinend in der Kamera, damit Abstand und Licht gleich bleiben (Vorlage GainFrame, Body tracker).
            // Bleibt auf dem Gerät.
            referenceImages: referenceImages(from: previous),
            context: { analysisContext(plan: plan, previous: previous) }
        )
    }

    static func referenceImages(from previous: CheckIn?) -> [UIImage] {
        guard let previous, let front = previous.photo.flatMap(UIImage.init(data:)) else { return [] }
        return [front] + previous.otherPhotos.compactMap(UIImage.init(data:))
    }

    /// Angaben für die KI. Keine Namen, nur das, was die Schätzung verbessert.
    static func analysisContext(plan: BodyPlan?, previous: CheckIn?, now: Date = .now) -> [String: String] {
        var context: [String: String] = ["photos": "front, then optional side, then optional back"]
        if let plan {
            context["sex"] = plan.sex.rawValue
            context["age"] = String(plan.age)
            context["height_cm"] = String(Int(plan.heightCm))
            context["weight_kg"] = plan.weightKg.oneDecimalPlain
            context["goal"] = plan.goal.promptText
            context["experience"] = plan.experience
            if plan.hideBodyFat { context["hide_body_fat"] = "yes" }
        }
        // Der letzte Check-in wird bewusst NICHT mitgeschickt (Messlatte 3.0, Datenblatt): ein alter Wert färbt die neue
        // Schätzung und kann einen Trend vortäuschen. Verglichen wird nur auf dem iPhone (CheckInMath, Trend).
        _ = previous
        _ = now
        return context
    }

    static let badges: [Badge] = [
        Badge(id: "first_checkin", title: T("badge.first_checkin"), detail: T("badge.first_checkin.d"), systemImage: "figure.stand"),
        Badge(id: "compare_ready", title: T("badge.compare_ready"), detail: T("badge.compare_ready.d"), systemImage: "rectangle.split.2x1.fill"),
        Badge(id: "checkins_4", title: T("badge.checkins_4"), detail: T("badge.checkins_4.d"), systemImage: "calendar.badge.checkmark"),
        Badge(id: "workouts_10", title: T("badge.workouts_10"), detail: T("badge.workouts_10.d"), systemImage: "dumbbell.fill"),
        Badge(id: "workouts_50", title: T("badge.workouts_50"), detail: T("badge.workouts_50.d"), systemImage: "trophy.fill"),
        Badge(id: "week_goal", title: T("badge.week_goal"), detail: T("badge.week_goal.d"), systemImage: "checkmark.seal.fill"),
        Badge(id: "focus_up", title: T("badge.focus_up"), detail: T("badge.focus_up.d"), systemImage: "arrow.up.forward.circle.fill"),
        Badge(id: "block_done", title: T("badge.block_done"), detail: T("badge.block_done.d"), systemImage: "flag.checkered")
    ]

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "figure.stand", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"),
                kind: .choice([
                    OnboardingOption("muscle", title: T("q.goal.muscle"), subtitle: T("q.goal.muscle.sub"), systemImage: "dumbbell.fill"),
                    OnboardingOption("recomp", title: T("q.goal.recomp"), subtitle: T("q.goal.recomp.sub"), systemImage: "arrow.triangle.2.circlepath"),
                    OnboardingOption("defined", title: T("q.goal.defined"), subtitle: T("q.goal.defined.sub"), systemImage: "sparkles"),
                    OnboardingOption("health", title: T("q.goal.health"), subtitle: T("q.goal.health.sub"), systemImage: "heart.fill")
                ])
            ),
            OnboardingQuestion(
                id: "sex", title: T("q.sex.title"), subtitle: T("q.sex.sub"),
                kind: .choice([
                    OnboardingOption("male", title: T("q.sex.male"), systemImage: "figure.stand"),
                    OnboardingOption("female", title: T("q.sex.female"), systemImage: "figure.stand.dress"),
                    OnboardingOption("other", title: T("q.sex.other"), systemImage: "person.fill")
                ])
            ),
            OnboardingQuestion(id: "birthYear", title: T("q.birth.title"), subtitle: T("q.birth.sub"), kind: .birthYear),
            OnboardingQuestion(
                id: "height", title: T("q.height.title"),
                kind: .number(unit: "cm", range: 140...220, step: 1, defaultValue: { answers in
                    answers["sex"] == "female" ? 167 : answers["sex"] == "male" ? 180 : 173
                })
            ),
            OnboardingQuestion(
                id: "weight", title: T("q.weight.title"), subtitle: T("q.weight.sub"),
                kind: .number(unit: "kg", range: 40...200, step: 0.5, defaultValue: { answers in
                    answers["sex"] == "female" ? 63 : 78
                })
            ),
            OnboardingQuestion(
                id: "experience", title: T("q.exp.title"),
                kind: .choice([
                    OnboardingOption("beginner", title: T("q.exp.beginner"), subtitle: T("q.exp.beginner.sub"), systemImage: "leaf.fill"),
                    OnboardingOption("intermediate", title: T("q.exp.intermediate"), subtitle: T("q.exp.intermediate.sub"), systemImage: "flame.fill"),
                    OnboardingOption("advanced", title: T("q.exp.advanced"), subtitle: T("q.exp.advanced.sub"), systemImage: "bolt.fill")
                ])
            ),
            OnboardingQuestion(
                id: "trainingDays", title: T("q.training.title"), subtitle: T("q.training.sub"),
                kind: .choice([
                    OnboardingOption("2", title: T("q.training.2"), systemImage: "2.circle.fill"),
                    OnboardingOption("3", title: T("q.training.3"), systemImage: "3.circle.fill"),
                    OnboardingOption("4", title: T("q.training.4"), systemImage: "4.circle.fill"),
                    OnboardingOption("5", title: T("q.training.5"), systemImage: "5.circle.fill")
                ])
            ),
            OnboardingQuestion(
                id: "focusWish", title: T("q.focus.title"), subtitle: T("q.focus.sub"),
                kind: .multiChoice(BodyRegion.selectable.map { region in
                    OnboardingOption(region.rawValue, title: region.title, systemImage: region.symbol)
                })
            ),
            OnboardingQuestion(
                id: "rhythm", title: T("q.rhythm.title"), subtitle: T("q.rhythm.sub"),
                kind: .choice([
                    OnboardingOption("1", title: T("q.rhythm.1"), subtitle: T("q.rhythm.1.sub"), systemImage: "calendar"),
                    OnboardingOption("2", title: T("q.rhythm.2"), subtitle: T("q.rhythm.2.sub"), systemImage: "calendar.badge.checkmark"),
                    OnboardingOption("4", title: T("q.rhythm.4"), subtitle: T("q.rhythm.4.sub"), systemImage: "calendar.circle")
                ])
            ),
            OnboardingQuestion(
                id: "bodyFeel", title: T("q.feel.title"), subtitle: T("q.feel.sub"),
                kind: .choice([
                    OnboardingOption("good", title: T("q.feel.good"), systemImage: "sun.max.fill"),
                    OnboardingOption("often", title: T("q.feel.often"), systemImage: "cloud.sun.fill"),
                    OnboardingOption("struggle", title: T("q.feel.struggle"), systemImage: "cloud.rain.fill"),
                    OnboardingOption("skip", title: T("q.feel.skip"), systemImage: "hand.raised.fill")
                ])
            ),
            OnboardingQuestion(
                id: "numbers", title: T("q.numbers.title"), subtitle: T("q.numbers.sub"),
                kind: .choice([
                    OnboardingOption("show", title: T("q.numbers.show"), subtitle: T("q.numbers.show.sub"), systemImage: "percent"),
                    OnboardingOption("hide", title: T("q.numbers.hide"), subtitle: T("q.numbers.hide.sub"), systemImage: "eye.slash.fill")
                ]),
                // Wer angibt, sehr mit dem Körperbild zu kämpfen, bekommt keine Körperfett-Zahlen (änderbar im Profil).
                isVisible: { $0["bodyFeel"] != "struggle" }
            ),
            OnboardingQuestion(
                id: "ready", title: T("q.ready.title"), subtitle: T("q.ready.sub"),
                kind: .info(systemImage: "camera.metering.center.weighted", bullets: [T("q.ready.b1"), T("q.ready.b2"), T("q.ready.b3")])
            )
        ]
    }
}
