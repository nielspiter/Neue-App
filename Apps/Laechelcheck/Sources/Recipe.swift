import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "smile"

    /// Kirschrot auf neutralem Weiß, Systemschrift, keine Schatten (siehe LEITBILD.md).
    static let theme: Theme = {
        var theme = Theme(
            accent: Smile.accent,
            accentSecondary: Smile.accent,
            onAccent: Smile.onAccent,
            fontDesign: .default,
            cornerRadius: 16,
            scanSymbol: "camera",
            surface: .filled,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .classic,
                onboardingProgress: .bar,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .none,
                roadmap: .timeline,
                consent: .hairline,
                privacyLine: .belowShutter
            )
        )
        theme.page = Smile.page
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Lächelcheck",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "laechelcheck.premium.yearly",
            monthlyID: "laechelcheck.premium.monthly",
            trialDays: 7,
            sampleYearlyPrice: 19.99,
            sampleMonthlyPrice: 3.99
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
            "rejection.title": T("kt.rejection.title"),
            "paywall.cta.trial": T("kt.paywall.cta.trial"),
            "paywall.restore": T("kt.paywall.restore"),
            "paywall.terms": T("kt.paywall.terms")
        ]
    )

    /// Ehrlich: Nur was das Abo wirklich freischaltet steht als Vorteil da. Verlauf, Tagebuch, Putz-Serie,
    /// Zahnarzt-Erinnerung und Export bleiben gratis (steht im Untertitel), werden also nicht als Kaufgrund gezeigt.
    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub", 3),
        benefits: [
            PaywallBenefit(systemImage: "camera", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "arrow.left.arrow.right", text: T("paywall.b.trend"), freeValue: "3×", premiumValue: "∞")
        ],
        symbol: "camera"
    )

    /// Mitgeschickt wird nur das Foto (und vom Kern Sprache, Land und eine zufällige Kennung). Gewohnheiten, Aufhellung und frühere Stufen
    /// bleiben bewusst auf dem iPhone: Sie könnten das Urteil färben (Messlatte 3.0, Datenblatt).
    static func scanConfig(isFollowUp: Bool) -> ScanFlowConfig {
        ScanFlowConfig(
            title: isFollowUp ? T("scan.title.again") : T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: nil,
            extraShots: [ExtraShot(title: T("scan.extra.close"), hint: T("scan.extra.close.hint"))],
            checksPhotoQuality: true,
            consentNote: T("scan.consentNote"),
            startsWithFrontCamera: true,
            // Ein Tipp auf den Auslöser genügt; die Nahaufnahme bleibt freiwillig.
            autoAnalyzeAfterFirstShot: true,
            showsLevel: true
        )
    }

    static var habits: [String] { OnboardingStore.load().list("habits") }

    static let badges: [Badge] = [
        Badge(id: "first_smile", title: T("badge.first_smile"), detail: T("badge.first_smile.d"), systemImage: "camera"),
        Badge(id: "paper_pro", title: T("badge.paper_pro"), detail: T("badge.paper_pro.d"), systemImage: "doc.fill"),
        Badge(id: "four_weeks", title: T("badge.four_weeks"), detail: T("badge.four_weeks.d"), systemImage: "calendar"),
        Badge(id: "brush_week", title: T("badge.brush_week"), detail: T("badge.brush_week.d"), systemImage: "sparkles"),
        Badge(id: "brush_month", title: T("badge.brush_month"), detail: T("badge.brush_month.d"), systemImage: "star.fill"),
        Badge(id: "diary_week", title: T("badge.diary_week"), detail: T("badge.diary_week.d"), systemImage: "book.closed.fill"),
        Badge(id: "dentist_set", title: T("badge.dentist_set"), detail: T("badge.dentist_set.d"), systemImage: "calendar.badge.clock")
    ]

    /// Ziel, Gewohnheiten, Geburtsjahr, Aufhellung (ab 18), Zahnarzt. Jede Antwort ändert Plan oder Tipps.
    static var questions: [OnboardingQuestion] {
        [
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
            // Vor der Aufhellung: Unter 18 fragt die App nicht danach.
            OnboardingQuestion(id: "birthYear", title: T("q.age.title"), subtitle: T("q.age.sub"), kind: .birthYear),
            // „Aufhellung verfolgen“ gewählt und noch nicht sicher 18: gleich hier sagen, nicht still weglassen.
            OnboardingQuestion(id: "minor", title: T("whitening.minor.title"),
                               kind: .info(systemImage: "calendar", bullets: [T("whitening.minor.detail")]),
                               isVisible: { WhiteningPlan.losesGoal($0) }),
            OnboardingQuestion(
                id: "whitening", title: T("q.whitening.title"), subtitle: T("q.whitening.sub"),
                kind: .choice([
                    OnboardingOption("none", title: T("whitening.none"), systemImage: WhiteningMethod.none.symbol),
                    OnboardingOption("toothpaste", title: T("whitening.toothpaste"), systemImage: WhiteningMethod.toothpaste.symbol),
                    OnboardingOption("home_kit", title: T("whitening.home_kit"), systemImage: WhiteningMethod.homeKit.symbol),
                    OnboardingOption("dentist_home", title: T("whitening.dentist_home"), systemImage: WhiteningMethod.dentistHome.symbol),
                    OnboardingOption("in_office", title: T("whitening.in_office"), systemImage: WhiteningMethod.inOffice.symbol)
                ]),
                isVisible: { Adult.isAdult($0) }
            ),
            OnboardingQuestion(
                id: "dentist", title: T("q.dentist.title"), subtitle: T("q.dentist.sub"),
                kind: .choice([
                    OnboardingOption("recent", title: T("q.dentist.recent"), systemImage: "checkmark.seal.fill"),
                    OnboardingOption("year", title: T("q.dentist.year"), systemImage: "calendar"),
                    OnboardingOption("longer", title: T("q.dentist.longer"), systemImage: "hourglass"),
                    OnboardingOption("unknown", title: T("q.dentist.unknown"), systemImage: "questionmark.circle")
                ])
            )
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
        badges.evaluate("dentist_set", when: DentistPlan.lastVisit != nil && !DentistPlan.isEstimate)
    }
}
