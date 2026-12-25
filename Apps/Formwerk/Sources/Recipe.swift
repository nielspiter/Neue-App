import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "physique"

    /// Ruhiger, technischer Auftritt: kühles Hellgrau, eine Aktionsfarbe, keine Verläufe.
    static let theme: Theme = {
        var theme = Theme.premium(
            accent: Color(hex: 0x3D3DF5),
            scanSymbol: "camera",
            layout: LayoutVariants(
                shell: .quiet,
                onboardingProgress: .bar,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .portrait,
                roadmap: .timeline,
                consent: .rows,
                privacyLine: .belowTitle,
                profile: .list
            )
        )
        theme.cornerRadius = 20
        theme.page = Ink.ground
        return theme
    }()

    static let freeScans = 2

    /// Beispiel-Ergebnis, solange die Auswertung nicht eingerichtet ist (je Sprache eine Datei).
    static var demoResult: Data? {
        FormLanguage.bundle.url(forResource: "DemoCheckIn", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
    }

    static let config = AppConfig(
        id: appID,
        displayName: "Formwerk",
        theme: theme,
        freeScans: freeScans,
        subscriptions: SubscriptionConfig(
            yearlyID: "formwerk.premium.yearly",
            monthlyID: "formwerk.premium.monthly",
            trialDays: 7,
            sampleYearlyPrice: 39.99,
            sampleMonthlyPrice: 9.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/formwerk/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/formwerk/support.html")
        ),
        minimumAge: BodyPlan.minimumYears,
        showsEatingDisorderHelp: true,
        showsMedicalDisclaimer: true,
        texts: coreTexts
    )

    /// Eigener Wortlaut für Seiten des Kerns, bei jedem Zugriff in der gewählten Sprache.
    static var coreTexts: [String: String] {
        [
            "consent.title": T("kern.consent.title"),
            "consent.what.title": T("kern.consent.what.title"),
            "consent.what.lead": T("kern.consent.what.lead"),
            "consent.stays.title": T("kern.consent.stays.title"),
            "consent.stays.lead": T("kern.consent.stays.lead"),
            "consent.details.text": T("kern.consent.details") + " " + T("kern.consent.device"),
            "consent.agree": T("kern.consent.agree"),
            "consent.fine": T("kern.consent.fine"),
            "capture.private": T("camera.private"),
            "age.blocked.title": T("kern.age.title"),
            "age.blocked.body": T("kern.age.body"),
            "settings.privacy.title": T("kern.privacy.title"),
            "settings.privacy.body": T("kern.privacy.body"),
            "settings.delete.message": T("kern.delete.message"),
            "settings.language": T("kern.language")
        ]
    }

    static func paywall(plan: BodyPlan?, now: Date = .now) -> PaywallContent {
        // Ein Datum nennt die Überschrift nur, solange der Plan noch läuft.
        let running = plan.flatMap { $0.isOver(now: now) ? nil : $0 }
        var content = PaywallContent(
            headline: running.map { T("paywall.headline.plan", $0.blockEnd.longDayTogether) } ?? T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "camera", text: T("paywall.b.checkins")),
                PaywallBenefit(systemImage: "list.bullet", text: T("paywall.b.levels")),
                PaywallBenefit(systemImage: "dumbbell", text: T("paywall.b.focus"))
            ],
            symbol: "camera",
            freeNote: T("paywall.free", freeScans)
        )
        content.monthlyPriceFormat = T("paywall.permonth")
        return content
    }

    /// Auswertung der schon aufgenommenen Fotos. Aufgenommen wird mit der eigenen Kamera der App (`CheckInCamera`).
    static func scanConfig(plan: BodyPlan?, previous: CheckIn?) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3")],
            extraShots: [
                ExtraShot(title: T("photo.side"), hint: T("camera.hint.side")),
                ExtraShot(title: T("photo.back"), hint: T("camera.hint.back"))
            ],
            consentNote: T("consent.note"),
            // Letzte Check-in-Fotos durchscheinend in der Kamera. Bleibt auf dem Gerät.
            referenceImages: referenceImages(from: previous),
            context: { analysisContext(plan: plan, previous: previous) }
        )
    }

    static func referenceImages(from previous: CheckIn?) -> [UIImage] {
        guard let previous, let front = PhotoCache.shared.image(for: previous) else { return [] }
        return [front] + previous.extraPhotoData.compactMap { UIImage(data: $0) }
    }

    /// Angaben für die KI. Keine Namen, nur das, was die Schätzung verbessert.
    static func analysisContext(plan: BodyPlan?, previous: CheckIn?, now: Date = .now) -> [String: String] {
        var context: [String: String] = ["photos": "front, then optional side, then optional back"]
        if let plan {
            context["sex"] = plan.sex.rawValue
            context["age"] = String(plan.currentAge(now: now))
            context["height_cm"] = String(Int(plan.heightCm))
            context["weight_kg"] = plan.weightKg.oneDecimalPlain
            context["goal"] = plan.effectiveGoal.promptText
            context["experience"] = plan.experience
            if plan.hideBodyFat { context["hide_body_fat"] = "yes" }
        }
        // Der letzte Check-in wird bewusst NICHT mitgeschickt (Messlatte 3.0, Datenblatt): ein alter Wert färbt die neue
        // Schätzung und kann einen Trend vortäuschen. Verglichen wird nur auf dem iPhone (CheckInMath, Trend).
        _ = previous
        return context
    }

    /// Neu berechnet bei jedem Zugriff, damit die Texte der Sprachwahl folgen.
    static var badges: [Badge] { [
        Badge(id: "first_checkin", title: T("badge.first_checkin"), detail: T("badge.first_checkin.d"), systemImage: "camera"),
        Badge(id: "compare_ready", title: T("badge.compare_ready"), detail: T("badge.compare_ready.d"), systemImage: "rectangle.split.2x1.fill"),
        Badge(id: "checkins_4", title: T("badge.checkins_4"), detail: T("badge.checkins_4.d"), systemImage: "calendar.badge.checkmark"),
        Badge(id: "workouts_10", title: T("badge.workouts_10"), detail: T("badge.workouts_10.d"), systemImage: "dumbbell.fill"),
        Badge(id: "workouts_50", title: T("badge.workouts_50"), detail: T("badge.workouts_50.d"), systemImage: "trophy.fill"),
        Badge(id: "week_goal", title: T("badge.week_goal"), detail: T("badge.week_goal.d"), systemImage: "checkmark.seal.fill"),
        Badge(id: "focus_up", title: T("badge.focus_up"), detail: T("badge.focus_up.d"), systemImage: "arrow.up.forward.circle.fill"),
        Badge(id: "block_done", title: T("badge.block_done"), detail: T("badge.block_done.d"), systemImage: "flag.checkered")
    ] }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .showcase(
                    imageName: "WelcomeLines",
                    lines: [
                        ShowcaseLine(T("q.welcome.l1"), detail: T("q.welcome.l1.d"), systemImage: "checkmark"),
                        ShowcaseLine(T("q.welcome.l2"), detail: T("q.welcome.l2.d"), systemImage: "checkmark")
                    ],
                    footnote: T("q.welcome.foot")
                )
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"),
                kind: .choice([
                    OnboardingOption("muscle", title: T("q.goal.muscle"), subtitle: T("q.goal.muscle.sub")),
                    OnboardingOption("recomp", title: T("q.goal.recomp"), subtitle: T("q.goal.recomp.sub")),
                    OnboardingOption("defined", title: T("q.goal.defined"), subtitle: T("q.goal.defined.sub")),
                    OnboardingOption("health", title: T("q.goal.health"), subtitle: T("q.goal.health.sub"))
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
                    OnboardingOption("beginner", title: T("q.exp.beginner"), subtitle: T("q.exp.beginner.sub")),
                    OnboardingOption("intermediate", title: T("q.exp.intermediate"), subtitle: T("q.exp.intermediate.sub")),
                    OnboardingOption("advanced", title: T("q.exp.advanced"), subtitle: T("q.exp.advanced.sub"))
                ])
            ),
            OnboardingQuestion(
                id: "trainingDays", title: T("q.training.title"), subtitle: T("q.training.sub"),
                kind: .choice([
                    OnboardingOption("2", title: T("q.training.2")),
                    OnboardingOption("3", title: T("q.training.3")),
                    OnboardingOption("4", title: T("q.training.4")),
                    OnboardingOption("5", title: T("q.training.5"))
                ])
            ),
            OnboardingQuestion(
                id: "focusWish", title: T("q.focus.title"), subtitle: T("q.focus.sub"),
                kind: .multiChoice(BodyRegion.selectable.map { region in
                    OnboardingOption(region.rawValue, title: region.title)
                })
            ),
            OnboardingQuestion(
                id: "rhythm", title: T("q.rhythm.title"), subtitle: T("q.rhythm.sub"),
                kind: .choice([
                    OnboardingOption("1", title: T("q.rhythm.1"), subtitle: T("q.rhythm.1.sub")),
                    OnboardingOption("2", title: T("q.rhythm.2"), subtitle: T("q.rhythm.2.sub")),
                    OnboardingOption("4", title: T("q.rhythm.4"), subtitle: T("q.rhythm.4.sub"))
                ])
            ),
            OnboardingQuestion(
                id: "bodyFeel", title: T("q.feel.title"), subtitle: T("q.feel.sub"),
                kind: .choice([
                    OnboardingOption("good", title: T("q.feel.good")),
                    OnboardingOption("often", title: T("q.feel.often")),
                    OnboardingOption("struggle", title: T("q.feel.struggle")),
                    OnboardingOption("skip", title: T("q.feel.skip"))
                ])
            ),
            OnboardingQuestion(
                id: "numbers", title: T("q.numbers.title"), subtitle: T("q.numbers.sub"),
                kind: .choice([
                    OnboardingOption("show", title: T("q.numbers.show"), subtitle: T("q.numbers.show.sub")),
                    OnboardingOption("hide", title: T("q.numbers.hide"), subtitle: T("q.numbers.hide.sub"))
                ]),
                // Wer angibt, sehr mit dem Körperbild zu kämpfen, bekommt keine Körperfett-Zahlen (änderbar im Profil).
                isVisible: { $0["bodyFeel"] != "struggle" }
            ),
            OnboardingQuestion(
                id: "ready", title: T("q.ready.title"), subtitle: T("q.ready.sub"),
                kind: .info(systemImage: "camera", bullets: [T("q.ready.b1"), T("q.ready.b2"), T("q.ready.b3")])
            )
        ]
    }
}
