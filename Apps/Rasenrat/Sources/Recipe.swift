import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "lawn"

    static let theme = Theme(
        accent: Color(hex: 0x3B6E22),
        accentSecondary: Color(hex: 0xD4A72C),
        onAccent: .white,
        fontDesign: .serif,
        cornerRadius: 14,
        scanSymbol: "camera.macro",
        surface: .filled,
        buttonShape: .block,
        buttonFill: .solid,
        backdrop: .grouped,
        headingWeight: .heavy,
        layout: LayoutVariants(
            shell: .dock,
            onboardingProgress: .counter,
            onboardingOptions: .tiles,
            onboardingCentered: true,
            entry: .planThenMain,
            paywall: .comparison,
            discovery: .beam,
            captureFrame: .portrait,
            roadmap: .cards
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Rasenrat",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "rasenrat.premium.yearly",
            monthlyID: "rasenrat.premium.monthly",
            weeklyID: "rasenrat.premium.weekly",
            trialDays: 3
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/rasenrat/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/rasenrat/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "camera.macro", text: T("paywall.b.checks"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "leaf.fill", text: T("paywall.b.weeds"), freeValue: "✓"),
            PaywallBenefit(systemImage: "calendar", text: T("paywall.b.calendar"), freeValue: "✓"),
            PaywallBenefit(systemImage: "chart.line.uptrend.xyaxis", text: T("paywall.b.history"), freeValue: "✓")
        ],
        symbol: "leaf.fill"
    )

    static func scanConfig(mode: CheckMode, profile: LawnProfile, previous: LawnCheck?) -> ScanFlowConfig {
        let southern = Hemisphere.isSouthern()
        return ScanFlowConfig(
            title: T("scan.title.\(mode.rawValue)"),
            tips: mode == .weed
                ? [T("scan.tip.weed.1"), T("scan.tip.weed.2"), T("scan.tip.light")]
                : [T("scan.tip.lawn.1"), T("scan.tip.lawn.2"), T("scan.tip.light")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: mode == .weed
                ? [ExtraShot(title: T("scan.extra.leaf"), hint: T("scan.extra.leaf.hint")),
                   ExtraShot(title: T("scan.extra.root"), hint: T("scan.extra.root.hint"))]
                : [ExtraShot(title: T("scan.extra.close"), hint: T("scan.extra.close.hint")),
                   ExtraShot(title: T("scan.extra.spot"), hint: T("scan.extra.spot.hint"))],
            context: {
                var context: [String: String] = [
                    "mode": mode.rawValue,
                    "lawn_use": useText(profile.use),
                    "sun": profile.sun.rawValue,
                    "soil": profile.soil == .unknown ? "unknown" : profile.soil.rawValue,
                    "mower": profile.mower == .robot ? "robotic mower" : "push or ride-on mower",
                    "month": monthName(Calendar.current.component(.month, from: .now)),
                    "hemisphere": southern ? "southern" : "northern"
                ]
                if !profile.worries.isEmpty { context["worries"] = profile.worries.joined(separator: ", ") }
                if let previous, mode == .lawn {
                    let days = Calendar.current.dateComponents([.day], from: previous.date, to: .now).day ?? 0
                    context["previous"] = "\(days) days ago, score \(previous.score) of 100: \(previous.headline)"
                }
                return context
            }
        )
    }

    private static func useText(_ use: LawnUse) -> String {
        switch use {
        case .ornamental: return "ornamental lawn"
        case .family: return "family and play lawn"
        case .shade: return "shady lawn"
        case .new: return "newly sown or laid lawn (first year)"
        }
    }

    private static func monthName(_ month: Int) -> String {
        let names = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
        return names[max(0, min(11, month - 1))]
    }

    static let badges: [Badge] = [
        Badge(id: "first_check", title: T("badge.first_check"), detail: T("badge.first_check.d"), systemImage: "camera.macro"),
        Badge(id: "first_weed", title: T("badge.first_weed"), detail: T("badge.first_weed.d"), systemImage: "leaf.fill"),
        Badge(id: "first_task", title: T("badge.first_task"), detail: T("badge.first_task.d"), systemImage: "checkmark.circle.fill"),
        Badge(id: "better", title: T("badge.better"), detail: T("badge.better.d"), systemImage: "chart.line.uptrend.xyaxis"),
        Badge(id: "superb", title: T("badge.superb"), detail: T("badge.superb.d"), systemImage: "trophy.fill"),
        Badge(id: "season", title: T("badge.season"), detail: T("badge.season.d"), systemImage: "calendar")
    ]

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "leaf.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "use", title: T("q.use.title"),
                kind: .choice(LawnUse.allCases.map {
                    OnboardingOption($0.rawValue, title: T("use.\($0.rawValue)"), subtitle: T("use.\($0.rawValue).sub"), systemImage: $0.symbol)
                })
            ),
            OnboardingQuestion(
                id: "sun", title: T("q.sun.title"),
                kind: .choice([
                    OnboardingOption("sunny", title: T("sun.sunny"), systemImage: "sun.max.fill"),
                    OnboardingOption("partial", title: T("sun.partial"), systemImage: "cloud.sun.fill"),
                    OnboardingOption("shady", title: T("sun.shady"), systemImage: "tree.fill")
                ])
            ),
            OnboardingQuestion(
                id: "worries", title: T("q.worries.title"), subtitle: T("q.worries.sub"),
                kind: .multiChoice([
                    OnboardingOption("moss", title: T("worry.moss"), systemImage: "aqi.medium"),
                    OnboardingOption("weeds", title: T("worry.weeds"), systemImage: "camera.macro"),
                    OnboardingOption("bare", title: T("worry.bare"), systemImage: "circle.dashed"),
                    OnboardingOption("patches", title: T("worry.patches"), systemImage: "drop.halffull"),
                    OnboardingOption("thin", title: T("worry.thin"), systemImage: "line.3.horizontal.decrease"),
                    OnboardingOption("none", title: T("worry.none"), systemImage: "checkmark.seal.fill")
                ])
            ),
            OnboardingQuestion(
                id: "area", title: T("q.area.title"), subtitle: T("q.area.sub"),
                kind: .number(unit: "m²", range: 10...3000, step: 10, defaultValue: { _ in 150 })
            ),
            OnboardingQuestion(
                id: "soil", title: T("q.soil.title"),
                kind: .choice([
                    OnboardingOption("loam", title: T("soil.loam"), subtitle: T("soil.loam.sub"), systemImage: "square.fill"),
                    OnboardingOption("sand", title: T("soil.sand"), subtitle: T("soil.sand.sub"), systemImage: "circle.dotted"),
                    OnboardingOption("clay", title: T("soil.clay"), subtitle: T("soil.clay.sub"), systemImage: "drop.fill"),
                    OnboardingOption("unknown", title: T("soil.unknown"), systemImage: "questionmark.circle")
                ])
            ),
            OnboardingQuestion(
                id: "mower", title: T("q.mower.title"),
                kind: .choice([
                    OnboardingOption("manual", title: T("mower.manual"), systemImage: "scissors"),
                    OnboardingOption("robot", title: T("mower.robot"), systemImage: "gearshape.2.fill")
                ])
            ),
            OnboardingQuestion(
                id: "promise", title: T("q.promise.title"), subtitle: T("q.promise.sub"),
                kind: .info(systemImage: "hand.raised.fill", bullets: [T("q.promise.b1"), T("q.promise.b2"), T("q.promise.b3")])
            )
        ]
    }
}
