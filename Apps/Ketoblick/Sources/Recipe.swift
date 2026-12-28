import SwiftUI
import UIKit
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum Recipe {
    static let appID = "keto"

    /// Aubergine auf Weiß. Eine Akzentfarbe, keine Ampelfarben (siehe LEITBILD.md).
    static let theme = Theme(
        accent: Color(hex: 0x5B2350),
        accentSecondary: Color(hex: 0x73346A),
        // Der Kern hellt den Akzent im Dunkeln auf; dort trägt er dunkle Schrift.
        onAccent: Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(Color(hex: 0x17131A)) : .white }),
        fontDesign: .default,
        cornerRadius: 16,
        scanSymbol: "camera",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .quiet,
            onboardingProgress: .segments,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .calm,
            discovery: .calm,
            captureFrame: .corners,
            roadmap: .timeline,
            consent: .hairline,
            profile: .list
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Ketoblick",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "ketoblick.premium.yearly",
            monthlyID: "ketoblick.premium.monthly",
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/ketoblick/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/ketoblick/support.html")
        ),
        minimumAge: 18,
        showsEatingDisorderHelp: true,
        showsMedicalDisclaimer: true
    )

    /// Texte für den Kern. Gezeigt wird die eigene Bezahlseite (`KetoPaywall`).
    static let paywall = PaywallContent(
        headline: T("paywall.title"),
        subheadline: T("paywall.free"),
        benefits: [PaywallBenefit(systemImage: "camera", text: T("paywall.what"))],
        symbol: "camera"
    )

    static func scanConfig(remainingNetCarbs: Double, plan: KetoPlan?, mealText: String? = nil,
                           onStart: @escaping () -> Void = {}) -> ScanFlowConfig {
        ScanFlowConfig(
            title: mealText == nil ? T("scan.title") : T("describe.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: ScanSteps.keys(plan: plan).map { T($0) },
            descriptionPrompt: mealText == nil ? T("scan.describe") : nil,
            checksPhotoQuality: mealText == nil,
            context: {
                onStart()
                var context = KetoPlan.requestContext(plan: plan, remaining: remainingNetCarbs)
                let avoid = AvoidFilter.request(OnboardingStore.load().list("avoid"))
                if !avoid.isEmpty { context["avoid"] = avoid }
                if let mealText { context["meal_text"] = String(mealText.prefix(280)) }
                return context
            }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_scan", title: T("badge.first_scan"), detail: T("badge.first_scan.d"), systemImage: "camera"),
        Badge(id: "first_swap", title: T("badge.first_swap"), detail: T("badge.first_swap.d"), systemImage: "arrow.triangle.swap"),
        Badge(id: "green_day", title: T("badge.green_day"), detail: T("badge.green_day.d"), systemImage: "checkmark"),
        Badge(id: "green_3", title: T("badge.green_3"), detail: T("badge.green_3.d"), systemImage: "3.circle"),
        Badge(id: "green_7", title: T("badge.green_7"), detail: T("badge.green_7.d"), systemImage: "7.circle"),
        Badge(id: "green_30", title: T("badge.green_30"), detail: T("badge.green_30.d"), systemImage: "30.circle"),
        Badge(id: "meals_25", title: T("badge.meals_25"), detail: T("badge.meals_25.d"), systemImage: "fork.knife"),
        Badge(id: "saved_100", title: T("badge.saved_100"), detail: T("badge.saved_100.d"), systemImage: "scalemass"),
        Badge(id: "week_full", title: T("badge.week_full"), detail: T("badge.week_full.d"), systemImage: "calendar.badge.checkmark")
    ]

    /// Erklärung zu einer Frage nach Medikamenten, mit den Handelsnamen im Land des iPhones.
    static func medsNote(_ id: String) -> String {
        let region = AppLanguage.region
        switch id {
        case "sglt2": return T("q.sglt2.sub") + " " + T("q.sglt2.brands", MedNames.sglt2(region: region), MedNames.combined(region: region))
        case "insulin": return T("q.insulin.sub", MedNames.insulinCombined(region: region))
        default: return T("q.\(id).sub")
        }
    }

    private static func asksForWeight(_ answers: OnboardingAnswers) -> Bool { answers["goal"] == KetoPlan.Goal.lose.rawValue }

    /// Fragen, die niemand auslassen darf.
    static let requiredQuestions: Set<String> = ["birthYear", "height", "weight", "sglt2", "insulin", "pressure", "kidney", "pregnant", "edHistory"]

    /// Wo der Fragebogen weitergeht. Nach einem Update zählt er anders: Dann bei der ersten offenen Pflichtfrage, damit keine übersprungen wird.
    static func resumeIndex(saved: Int, answers: OnboardingAnswers) -> Int {
        let open = questions.filter { $0.isVisible(answers) }.firstIndex { requiredQuestions.contains($0.id) && answers[$0.id] == nil }
        return min(saved, open ?? saved)
    }

    /// Genau eine der zwei Fassungen ist sichtbar: Wer nach seinen Antworten keine Tausche bekommt, liest auch nichts davon.
    private static func avoid(offersSwaps: Bool) -> OnboardingQuestion {
        OnboardingQuestion(
            id: "avoid", title: T("q.avoid.title"), subtitle: offersSwaps ? T("q.avoid.sub") : nil,
            kind: .multiChoice(AvoidFilter.options.map { OnboardingOption($0, title: T("q.avoid.\($0)")) }),
            isVisible: { KetoPlan.make(from: $0).allowsSwaps == offersSwaps }
        )
    }

    private static func yesNoUnsure(_ id: String) -> OnboardingQuestion {
        OnboardingQuestion(
            id: id, title: T("q.\(id).title"), subtitle: medsNote(id),
            kind: .choice(KetoPlan.medsOptions(id).map { OnboardingOption($0, title: T("q.meds.\($0)")) })
        )
    }

    /// Die ersten zwei Fragen, Größe der Dose (`style`) und Ziel (`goal`), stellt die App auf eigenen Seiten (`BoxSizeView`, `GoalView`).
    /// Sie stehen auch hier, damit der Balken durchzählt und „Zurück“ von der dritten Frage aus geht.
    /// Größe und Gewicht nur beim Ziel „Abnehmen“ (Schutz bei Untergewicht); Geschlecht und Aktivität freiwillig unter „Ich“ (`BodySheet`).
    /// Die Schwangerschaft betrifft den Schutz und geht deshalb an alle.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "style", title: T("q.style.title"),
                kind: .choice(KetoPlan.Style.allCases.map {
                    OnboardingOption($0.rawValue, title: T("q.style.\($0.rawValue)"), subtitle: T("q.style.\($0.rawValue).sub"))
                })
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"),
                kind: .choice(KetoPlan.Goal.offered.map { OnboardingOption($0.rawValue, title: T("q.goal.\($0.rawValue)")) })
            ),
            OnboardingQuestion(id: "birthYear", title: T("q.birth.title"), subtitle: T("q.birth.sub"), kind: .birthYear),
            OnboardingQuestion(
                id: "height", title: T("q.height.title"),
                kind: .number(unit: "cm", range: BodyEntry.heights, step: 1, defaultValue: { _ in 172 }),
                isVisible: asksForWeight
            ),
            OnboardingQuestion(
                id: "weight", title: T("q.weight.title"), subtitle: T("q.weight.sub"),
                kind: .number(unit: "kg", range: BodyEntry.weights, step: 0.5, defaultValue: { _ in 85 }),
                isVisible: asksForWeight
            ),
            yesNoUnsure("sglt2"),
            yesNoUnsure("insulin"),
            yesNoUnsure("pressure"),
            yesNoUnsure("kidney"),
            OnboardingQuestion(
                id: "pregnant", title: T("q.pregnant.title"),
                kind: .choice([
                    OnboardingOption("no", title: T("q.pregnant.no")),
                    OnboardingOption("yes", title: T("q.pregnant.yes"))
                ])
            ),
            OnboardingQuestion(
                id: "edHistory", title: T("q.ed.title"), subtitle: T("q.ed.sub"),
                kind: .choice([
                    OnboardingOption("no", title: T("q.ed.no")),
                    OnboardingOption("yes", title: T("q.ed.yes")),
                    OnboardingOption("skip", title: T("q.ed.skip"))
                ])
            ),
            // Zuletzt eine neutrale Frage: Unter der letzten nennt der Kern den Preis, und der gehört nicht unter eine Schutzfrage.
            avoid(offersSwaps: true),
            avoid(offersSwaps: false)
        ]
    }
}
