import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "physique"

    /// Ruhiger Auftritt in Schwarz und Weiß. Blau gehört nur dem Spalt zwischen den Linien und nie einem Knopf.
    static let theme: Theme = {
        var theme = Theme.premium(
            accent: Ink.text,
            onAccent: Ink.onText,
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
        theme.buttonShape = .capsule
        theme.page = Ink.ground
        return theme
    }()

    static let freeScans = 2

    /// Beispiel-Ergebnis (je Sprache eine Datei), für den Prüfbetrieb und das gezeichnete Beispiel der Bezahlseite.
    static var demoResult: Data? {
        FormLanguage.bundle.url(forResource: "DemoCheckIn", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
    }

    /// Beispiel-Ergebnis anstelle einer Auswertung: nur im Prüfbetrieb. Eine ausgelieferte Fassung ohne erreichbaren Dienst sagt ehrlich,
    /// dass gerade keine Auswertung möglich ist (`kern.error.notConfigured`), und zeigt nie fremde Zahlen.
    static var trialResult: Data? {
        #if DEBUG
        return demoResult
        #else
        return nil
        #endif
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
            "settings.language": T("kern.language"),
            "error.notConfigured": T("kern.error.notConfigured")
        ]
    }

    /// Inhalt für den Kern; gezeigt wird die eigene Bezahlseite der App (`FormPaywall`).
    static var paywall: PaywallContent {
        PaywallContent(headline: T("pay.title"), benefits: [PaywallBenefit(systemImage: "camera", text: T("pay.all"))],
                       symbol: "camera", freeNote: T("pay.free"))
    }

    /// Auswertung der schon aufgenommenen Fotos. Aufgenommen wird mit der eigenen Kamera der App (`CheckInCamera`).
    static func scanConfig(plan: BodyPlan?, previous: CheckIn?, sides: [PhotoSide] = [.front]) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3")],
            extraShots: [
                ExtraShot(title: T("photo.side"), hint: T("camera.hint.side")),
                ExtraShot(title: T("photo.back"), hint: T("camera.hint.back"))
            ],
            consentNote: T("consent.note"),
            context: { analysisContext(plan: plan, previous: previous, sides: sides) }
        )
    }

    /// Angaben für die KI. Keine Namen, nur das, was die Schätzung verbessert.
    /// - Parameter sides: welche Fotos wirklich mitgehen, in dieser Reihenfolge.
    static func analysisContext(plan: BodyPlan?, previous: CheckIn?, now: Date = .now, sides: [PhotoSide] = [.front]) -> [String: String] {
        var context: [String: String] = ["photos": sides.map { "\($0)" }.joined(separator: ", ")]
        if let plan {
            context["sex"] = plan.sex.rawValue
            context["age"] = String(plan.currentAge(now: now))
            context["height_cm"] = String(Int(plan.heightCm))
            context["weight_kg"] = plan.weightKg.oneDecimalPlain
            context["goal"] = plan.effectiveGoal.promptText
            context["experience"] = plan.experience
            if plan.hidesNumbers { context["hide_body_fat"] = "yes" }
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
            OnboardingQuestion(
                id: "expecting", title: T("q.expecting.title"), subtitle: T("q.expecting.sub"),
                kind: .choice([
                    OnboardingOption("no", title: T("q.expecting.no")),
                    OnboardingOption("yes", title: T("q.expecting.yes"), subtitle: T("q.expecting.yes.sub"))
                ]),
                isVisible: { $0["sex"] != "male" }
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
                kind: .number(unit: "kg", range: 30...200, step: 0.5, defaultValue: { answers in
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
