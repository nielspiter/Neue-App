import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "declutter"

    // Aufbau laut docs/VARIANTEN.md, Zeile "Leichtraum (Ausmisten-Coach)".
    static let theme = Theme(
        accent: Color(hex: 0x9A4F7A),
        accentSecondary: Color(hex: 0xE9A178),
        onAccent: .white,
        fontDesign: .rounded,
        cornerRadius: 14,
        scanSymbol: "square.grid.3x3.topleft.filled",
        surface: .filled,
        buttonShape: .block,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .bold,
        layout: LayoutVariants(
            shell: .floating,
            onboardingProgress: .segments,
            onboardingOptions: .rows,
            onboardingCentered: true,
            entry: .planThenMain,
            paywall: .spotlight,
            discovery: .checklist,
            captureFrame: .none,
            roadmap: .stepper
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Leichtraum",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "leichtraum.premium.yearly",
            monthlyID: "leichtraum.premium.monthly",
            weeklyID: nil,
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/leichtraum/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/leichtraum/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "camera.viewfinder", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "shippingbox.fill", text: T("paywall.b.boxes"), freeValue: "✓"),
            PaywallBenefit(systemImage: "lock.open.fill", text: T("paywall.b.keep"), freeValue: "✓"),
            PaywallBenefit(systemImage: "timer", text: T("paywall.b.timer"), freeValue: "✓"),
            PaywallBenefit(systemImage: "flame.fill", text: T("paywall.b.streak"), freeValue: "✓")
        ],
        symbol: "sparkles"
    )

    /// Länge eines Ausmist-Blocks in Minuten: heute gewählte Kraft, sonst aus dem Fragebogen, Standard 15.
    static var sessionMinutes: Int {
        let today = UserDefaults.standard.integer(forKey: todayMinutesKey)
        return today > 0 ? today : (OnboardingStore.load().int("minutes") ?? 15)
    }

    /// Speicher für „Wie viel Zeit hast du heute?“ (5, 15 oder 60; 0 = wie im Fragebogen).
    static let todayMinutesKey = "leichtraum.minutesToday"

    /// Dinge, die laut Nutzer immer bleiben (nur auf dem Gerät, geht als Hinweis an die KI).
    static var alwaysKeep: [String] {
        get { (UserDefaults.standard.stringArray(forKey: "leichtraum.alwaysKeep") ?? []) }
        set { UserDefaults.standard.set(Array(newValue.suffix(30)), forKey: "leichtraum.alwaysKeep") }
    }

    /// Kamera-Ablauf. Mit `after` wird das Nachher-Foto eines Raums ausgewertet.
    static func scanConfig(answers: OnboardingAnswers, after space: Space? = nil) -> ScanFlowConfig {
        let spaceName = space?.name
        let beforeSummary = space?.summary
        let isAfter = space != nil
        return ScanFlowConfig(
            title: isAfter ? T("scan.after.title") : T("scan.title"),
            tips: isAfter
                ? [T("privacy.sentence"), T("scan.after.tip.1"), T("scan.after.tip.2")]
                : [T("privacy.sentence"), T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: isAfter
                ? [T("scan.after.step.1"), T("scan.after.step.2")]
                : [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: isAfter ? nil : T("scan.describe"),
            consentNote: T("consent.note"),
            context: {
                var context: [String: String] = ["session_minutes": "\(sessionMinutes)"]
                if let goal = answers["goal"] { context["goal"] = goal }
                let keep = alwaysKeep
                if !keep.isEmpty { context["always_keep"] = keep.joined(separator: ", ") }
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
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "sparkles", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"),
                kind: .choice([
                    OnboardingOption("space", title: T("q.goal.space"), systemImage: "arrow.up.left.and.arrow.down.right"),
                    OnboardingOption("calm", title: T("q.goal.calm"), systemImage: "leaf.fill"),
                    OnboardingOption("moving", title: T("q.goal.moving"), systemImage: "box.truck.fill"),
                    OnboardingOption("time", title: T("q.goal.time"), systemImage: "clock.fill"),
                    OnboardingOption("guests", title: T("q.goal.guests"), systemImage: "person.2.wave.2.fill")
                ])
            ),
            OnboardingQuestion(
                id: "minutes", title: T("q.minutes.title"), subtitle: T("q.minutes.sub"),
                kind: .choice([
                    OnboardingOption("5", title: T("q.minutes.5"), subtitle: T("q.minutes.5.sub"), systemImage: "hare.fill"),
                    OnboardingOption("15", title: T("q.minutes.15"), subtitle: T("q.minutes.15.sub"), systemImage: "timer"),
                    OnboardingOption("60", title: T("q.minutes.60"), subtitle: T("q.minutes.60.sub"), systemImage: "tortoise.fill")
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
