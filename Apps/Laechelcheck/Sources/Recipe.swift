import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "smile"

    /// Himbeer-Koralle und Minze auf zart getöntem Grund, runde kräftige Schrift: frisch wie ein Badezimmerspiegel.
    static let theme = Theme(
        accent: Color(hex: 0xD9466F),
        accentSecondary: Color(hex: 0x2BB3A3),
        onAccent: .white,
        fontDesign: .rounded,
        cornerRadius: 16,
        scanSymbol: "mouth.fill",
        surface: .elevated,
        buttonShape: .block,
        buttonFill: .solid,
        backdrop: .tinted,
        headingWeight: .heavy,
        layout: LayoutVariants(
            shell: .classic,
            onboardingProgress: .segments,
            onboardingOptions: .tiles,
            onboardingCentered: true,
            entry: .planThenMain,
            paywall: .timeline,
            discovery: .beam,
            captureFrame: .corners,
            roadmap: .timeline,
            consent: .panel,
            privacyLine: .belowTitle
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Lächelcheck",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "laechelcheck.premium.yearly",
            monthlyID: "laechelcheck.premium.monthly",
            weeklyID: "laechelcheck.premium.weekly",
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/laechelcheck/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/laechelcheck/support.html")
        ),
        minimumAge: 16,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: true,
        texts: [
            "consent.title": T("kt.consent.title"),
            "consent.send.title": T("kt.consent.send.title"),
            "consent.send.detail": T("kt.consent.send.detail"),
            "consent.local.title": T("kt.consent.local.title"),
            "consent.local.detail": T("kt.consent.local.detail"),
            "consent.agree": T("kt.consent.agree"),
            "capture.private": T("kt.capture.private"),
            "quality.dark.tip": T("kt.quality.dark.tip"),
            "rejection.title": T("kt.rejection.title")
        ]
    )

    /// Ehrlich: Verlauf, Tagebuch, Putz-Serie, Zahnarzt-Erinnerung und Export gehen auch ohne Abo.
    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "mouth.fill", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "chart.line.uptrend.xyaxis", text: T("paywall.b.history"), freeValue: "✓"),
            PaywallBenefit(systemImage: "cup.and.saucer.fill", text: T("paywall.b.diary"), freeValue: "✓"),
            PaywallBenefit(systemImage: "calendar.badge.clock", text: T("paywall.b.dentist"), freeValue: "✓"),
            PaywallBenefit(systemImage: "square.and.arrow.up", text: T("paywall.b.export"), freeValue: "✓")
        ],
        symbol: "mouth.fill"
    )

    /// - Parameter previous: letzter gespeicherter Check (für den Hinweis an die KI), sonst nil.
    static func scanConfig(previous: SmileCheck?) -> ScanFlowConfig {
        let previousCode = previous?.shadeCode
        return ScanFlowConfig(
            title: previous == nil ? T("scan.title") : T("scan.title.again"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: nil,
            extraShots: [ExtraShot(title: T("scan.extra.close"), hint: T("scan.extra.close.hint"))],
            checksPhotoQuality: true,
            consentNote: T("scan.consentNote"),
            startsWithFrontCamera: true,
            context: {
                var values = AppRecipe.context(answers: OnboardingStore.load())
                if let previousCode { values["previous_shade"] = previousCode }
                return values
            }
        )
    }

    /// Was die KI wissen soll: nur Gewohnheiten und laufende Aufhellung, nichts Persönliches.
    static func context(answers: OnboardingAnswers) -> [String: String] {
        var context: [String: String] = [:]
        let names: [String: String] = [
            "coffee": "coffee", "tea": "black tea", "red_wine": "red wine", "smoking": "smoking", "cola": "cola"
        ]
        let habits = answers.list("habits").compactMap { names[$0] }
        if !habits.isEmpty { context["habits"] = habits.joined(separator: ", ") }
        let method = WhiteningPlan.method
        if method != .none { context["whitening"] = method.aiName }
        return context
    }

    static var habits: [String] { OnboardingStore.load().list("habits") }

    static let badges: [Badge] = [
        Badge(id: "first_smile", title: T("badge.first_smile"), detail: T("badge.first_smile.d"), systemImage: "mouth.fill"),
        Badge(id: "paper_pro", title: T("badge.paper_pro"), detail: T("badge.paper_pro.d"), systemImage: "doc.fill"),
        Badge(id: "four_weeks", title: T("badge.four_weeks"), detail: T("badge.four_weeks.d"), systemImage: "calendar"),
        Badge(id: "brush_week", title: T("badge.brush_week"), detail: T("badge.brush_week.d"), systemImage: "sparkles"),
        Badge(id: "brush_month", title: T("badge.brush_month"), detail: T("badge.brush_month.d"), systemImage: "star.fill"),
        Badge(id: "diary_week", title: T("badge.diary_week"), detail: T("badge.diary_week.d"), systemImage: "book.closed.fill"),
        Badge(id: "dentist_set", title: T("badge.dentist_set"), detail: T("badge.dentist_set.d"), systemImage: "calendar.badge.clock")
    ]

    /// Begrüßung, Ziel, Gewohnheiten, Aufhellung, Zahnarzt, Geburtsjahr. Jede Antwort ändert Plan oder Tipps.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "mouth.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"), subtitle: T("q.goal.sub"),
                kind: .choice([
                    OnboardingOption("whitening", title: T("q.goal.whitening"), systemImage: "sun.max.fill"),
                    OnboardingOption("stains", title: T("q.goal.stains"), systemImage: "cup.and.saucer.fill"),
                    OnboardingOption("care", title: T("q.goal.care"), systemImage: "sparkles"),
                    OnboardingOption("curious", title: T("q.goal.curious"), systemImage: "eye.fill")
                ])
            ),
            OnboardingQuestion(
                id: "habits", title: T("q.habits.title"), subtitle: T("q.habits.sub"),
                kind: .multiChoice([
                    OnboardingOption("coffee", title: T("stain.coffee"), systemImage: StainKind.coffee.symbol),
                    OnboardingOption("tea", title: T("stain.tea"), systemImage: StainKind.tea.symbol),
                    OnboardingOption("red_wine", title: T("stain.red_wine"), systemImage: StainKind.redWine.symbol),
                    OnboardingOption("smoking", title: T("stain.smoking"), systemImage: StainKind.smoking.symbol),
                    OnboardingOption("cola", title: T("stain.cola"), systemImage: StainKind.cola.symbol),
                    OnboardingOption("none", title: T("q.habits.none"), systemImage: "checkmark.circle")
                ])
            ),
            OnboardingQuestion(
                id: "whitening", title: T("q.whitening.title"), subtitle: T("q.whitening.sub"),
                kind: .choice([
                    OnboardingOption("none", title: T("whitening.none"), systemImage: WhiteningMethod.none.symbol),
                    OnboardingOption("toothpaste", title: T("whitening.toothpaste"), systemImage: WhiteningMethod.toothpaste.symbol),
                    OnboardingOption("home_kit", title: T("whitening.home_kit"), systemImage: WhiteningMethod.homeKit.symbol),
                    OnboardingOption("dentist_home", title: T("whitening.dentist_home"), systemImage: WhiteningMethod.dentistHome.symbol),
                    OnboardingOption("in_office", title: T("whitening.in_office"), systemImage: WhiteningMethod.inOffice.symbol)
                ])
            ),
            OnboardingQuestion(
                id: "dentist", title: T("q.dentist.title"), subtitle: T("q.dentist.sub"),
                kind: .choice([
                    OnboardingOption("recent", title: T("q.dentist.recent"), systemImage: "checkmark.seal.fill"),
                    OnboardingOption("year", title: T("q.dentist.year"), systemImage: "calendar"),
                    OnboardingOption("longer", title: T("q.dentist.longer"), systemImage: "hourglass"),
                    OnboardingOption("unknown", title: T("q.dentist.unknown"), systemImage: "questionmark.circle")
                ])
            ),
            OnboardingQuestion(id: "birthYear", title: T("q.age.title"), subtitle: T("q.age.sub"), kind: .birthYear)
        ]
    }
}

/// Abzeichen auswerten.
@MainActor
enum Achievements {
    static func evaluate(checks: [SmileCheck], diary: [StainEntry], badges: BadgeStore) {
        badges.evaluate("first_smile", when: !checks.isEmpty)
        badges.evaluate("paper_pro", when: checks.contains { $0.comparability == .good })
        let sorted = checks.sorted { $0.date < $1.date }
        if let first = sorted.first, let last = sorted.last {
            let days = Calendar.current.dateComponents([.day], from: first.date, to: last.date).day ?? 0
            badges.evaluate("four_weeks", when: days >= 28)
        }
        let best = BrushLog.streak.best
        badges.evaluate("brush_week", when: best >= 7)
        badges.evaluate("brush_month", when: best >= 30)
        let diaryDays = Set(diary.map { Calendar.current.startOfDay(for: $0.date) })
        badges.evaluate("diary_week", when: Streaks.compute(dates: Array(diaryDays)).best >= 7)
        badges.evaluate("dentist_set", when: DentistPlan.lastVisit != nil)
    }
}
