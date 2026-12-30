import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "declutter"

    /// Gelb ist nur die Fläche des Hauptknopfs; Schrift und Zeichen des Kerns bekommen über `accentInk` die dunkle Farbe.
    static let theme: Theme = {
        var theme = Theme(
            accent: Style.yellow,
            accentSecondary: Style.yellow,
            onAccent: Style.onYellow,
            fontDesign: .default,
            cornerRadius: 14,
            scanSymbol: "camera",
            surface: .outlined,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .regular,
            layout: LayoutVariants(
                shell: .quiet,
                onboardingProgress: .segments,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .none,
                consent: .hairline,
                profile: .list
            )
        )
        theme.accentInk = Style.ink
        theme.page = Style.page
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Leichtraum",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "leichtraum.premium.yearly",
            monthlyID: "leichtraum.premium.monthly",
            weeklyID: nil,
            trialDays: 7,
            // Nur für Bildschirmfotos im Simulator; Käufer sehen immer den Preis von Apple.
            sampleYearlyPrice: 26.99,
            sampleMonthlyPrice: 5.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/leichtraum/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/leichtraum/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        // Falls der Ablauf doch einmal ohne Adresse läuft: derselbe ehrliche Satz.
        texts: ["error.notConfigured": T("service.none.body")],
        // Rat zu Sicherheit nie aus einer alten Antwort: Jede Auswertung fragt neu.
        reusesAnswers: false
    )

    /// Inhalt für den Kern; gezeigt wird die eigene Seite `LeichtPaywall`.
    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [PaywallBenefit(systemImage: "camera", text: T("paywall.sub"))],
        symbol: ""
    )

    /// Längste Zeit am Stück in Minuten: zuletzt gewählt, sonst aus dem Fragebogen, Standard 15.
    static var sessionMinutes: Int {
        let chosen = UserDefaults.standard.integer(forKey: limitKey)
        return chosen > 0 ? chosen : (OnboardingStore.load().int("minutes") ?? 15)
    }

    static let limits = [5, 15, 60]

    /// So lange läuft ein Block: nie länger als das Limit, auf den Knöpfen und in der Uhr gleich.
    static func blockMinutes(_ task: PlanTask, limit: Int = sessionMinutes) -> Int { max(1, min(task.timerMinutes, limit)) }

    /// Speicher für „Mein Limit“ (0 = wie im Fragebogen).
    static let limitKey = "leichtraum.minutesToday"

    /// Dinge, die laut Nutzer immer bleiben (nur auf dem Gerät, geht als Hinweis an die KI).
    static var alwaysKeep: [String] {
        get { (UserDefaults.standard.stringArray(forKey: "leichtraum.alwaysKeep") ?? []) }
        set { UserDefaults.standard.set(Array(newValue.suffix(30)), forKey: "leichtraum.alwaysKeep") }
    }

    /// Merkt sich ein Ding, das gegen den Vorschlag bleibt, oder nimmt es wieder heraus.
    static func noteKeep(_ name: String, _ keeps: Bool) {
        let others = alwaysKeep.filter { $0 != name }
        if keeps { alwaysKeep = others + [name] } else if others.count != alwaysKeep.count { alwaysKeep = others }
    }

    /// So viele Namen, wie der Vermittler liest (300 Zeichen), die neuesten zuerst. Mehr wird nicht verschickt.
    static func keepHint(_ names: [String]) -> String {
        var out = ""
        for name in names.reversed() {
            let next = out.isEmpty ? name : out + ", " + name
            if next.count > 300 { break }
            out = next
        }
        return out
    }

    /// Kamera-Ablauf. Mit `after` wird das Nachher-Foto eines Raums ausgewertet.
    static func scanConfig(answers: OnboardingAnswers, after space: Space? = nil) -> ScanFlowConfig {
        let spaceName = space?.name
        let beforeSummary = space?.summary
        let isAfter = space != nil
        return ScanFlowConfig(
            title: spaceName.map { T("home.after.row", $0) } ?? T("scan.title"),
            tips: isAfter
                ? [T("privacy.sentence"), T("scan.after.tip.1"), T("scan.after.tip.2")]
                : [T("privacy.sentence"), T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: isAfter
                ? [T("scan.after.step.1"), T("scan.after.step.2")]
                : [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: isAfter ? nil : T("scan.describe"),
            consentNote: T("consent.note"),
            // Ein Nachher-Foto geht immer, auch wenn die Gratis-Fotos verbraucht sind.
            isFreeOfCharge: isAfter,
            context: {
                var context: [String: String] = ["session_minutes": "\(sessionMinutes)"]
                if let goal = answers["goal"] { context["goal"] = goal }
                let keep = keepHint(alwaysKeep)
                if !keep.isEmpty { context["always_keep"] = keep }
                if isAfter {
                    context["phase"] = "after"
                    if let spaceName { context["space_name"] = spaceName }
                    if let beforeSummary, !beforeSummary.isEmpty { context["before_summary"] = beforeSummary }
                }
                return context
            }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_space", title: T("badge.first_space"), detail: T("badge.first_space.d"), systemImage: "camera.viewfinder"),
        Badge(id: "first_session", title: T("badge.first_session"), detail: T("badge.first_session.d"), systemImage: "timer"),
        Badge(id: "sessions_10", title: T("badge.sessions_10"), detail: T("badge.sessions_10.d"), systemImage: "hourglass"),
        Badge(id: "letgo_25", title: T("badge.letgo_25"), detail: T("badge.letgo_25.d"), systemImage: "shippingbox.fill"),
        Badge(id: "letgo_100", title: T("badge.letgo_100"), detail: T("badge.letgo_100.d"), systemImage: "wind"),
        Badge(id: "space_done", title: T("badge.space_done"), detail: T("badge.space_done.d"), systemImage: "rectangle.split.2x1.fill"),
        Badge(id: "streak_7", title: T("badge.streak_7"), detail: T("badge.streak_7.d"), systemImage: "flame.fill")
    ]

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"),
                kind: .choice([
                    OnboardingOption("space", title: T("q.goal.space")),
                    OnboardingOption("calm", title: T("q.goal.calm")),
                    OnboardingOption("moving", title: T("q.goal.moving")),
                    OnboardingOption("time", title: T("q.goal.time")),
                    OnboardingOption("guests", title: T("q.goal.guests"))
                ])
            ),
            OnboardingQuestion(
                id: "minutes", title: T("q.minutes.title"), subtitle: T("q.minutes.sub"),
                kind: .choice([
                    OnboardingOption("5", title: T("q.minutes.5"), subtitle: T("q.minutes.5.sub")),
                    OnboardingOption("15", title: T("q.minutes.15"), subtitle: T("q.minutes.15.sub")),
                    OnboardingOption("60", title: T("q.minutes.60"), subtitle: T("q.minutes.60.sub"))
                ])
            )
        ]
    }

    /// Für Texte in der App: welches Ziel hat der Nutzer gewählt?
    static func goalText(_ id: String?) -> String {
        switch id {
        case "calm": return T("q.goal.calm")
        case "moving": return T("q.goal.moving")
        case "time": return T("q.goal.time")
        case "guests": return T("q.goal.guests")
        default: return T("q.goal.space")
        }
    }

    static func spaceSymbol(_ kind: String) -> String {
        switch kind {
        case "wardrobe": return "cabinet.fill"
        case "desk": return "desktopcomputer"
        case "kitchen": return "fork.knife"
        case "bathroom": return "shower.fill"
        case "living": return "sofa.fill"
        case "bedroom": return "bed.double.fill"
        case "kids": return "teddybear.fill"
        case "hallway": return "door.left.hand.open"
        case "storage": return "archivebox.fill"
        default: return "square.grid.2x2.fill"
        }
    }
}
