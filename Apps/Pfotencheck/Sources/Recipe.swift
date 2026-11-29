import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "pethealth"

    static let theme = Theme(
        accent: Color(hex: 0x1D7FD8),
        accentSecondary: Color(hex: 0x46C2E8),
        onAccent: .white,
        fontDesign: .rounded,
        cornerRadius: 24,
        scanSymbol: "stethoscope",
        surface: .filled,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .tinted,
        headingWeight: .bold,
        layout: LayoutVariants(
            shell: .dock,
            onboardingProgress: .segments,
            onboardingOptions: .tiles,
            onboardingCentered: true,
            entry: .planThenMain,
            paywall: .comparison,
            discovery: .rings,
            captureFrame: .rounded,
            roadmap: .timeline
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Pfotencheck",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "pfotencheck.premium.yearly",
            monthlyID: "pfotencheck.premium.monthly",
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/pfotencheck/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/pfotencheck/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        // Der Hinweis des Kerns spricht von Ärzten für Menschen; die App zeigt einen eigenen Tierarzt-Hinweis.
        showsMedicalDisclaimer: false
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "stethoscope", text: T("paywall.b.checks"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "arrow.triangle.2.circlepath.camera.fill", text: T("paywall.b.followup"), freeValue: "✓"),
            PaywallBenefit(systemImage: "folder.fill.badge.plus", text: T("paywall.b.record"), freeValue: "✓"),
            PaywallBenefit(systemImage: "cross.case.fill", text: T("paywall.b.emergency"), freeValue: "✓"),
            PaywallBenefit(systemImage: "pawprint.2.fill", text: T("paywall.b.allpets"), freeValue: "✓")
        ],
        symbol: "pawprint.fill"
    )

    static func scanConfig(session: CheckSession, pet: Pet?, previous: HealthCheck?) -> ScanFlowConfig {
        let area = session.area
        return ScanFlowConfig(
            title: T("scan.title.\(area.rawValue)"),
            tips: [T("scan.tip.\(area.rawValue)"), T("scan.tip.light"), T("scan.tip.calm")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: area == .figure
                ? [ExtraShot(title: T("scan.extra.top"), hint: T("scan.extra.top.hint"))]
                : [
                    ExtraShot(title: T("scan.extra.close"), hint: T("scan.extra.close.hint")),
                    ExtraShot(title: T("scan.extra.compare"), hint: T("scan.extra.compare.hint"))
                ],
            // Kontrollfoto zu einem früheren Check: immer frei, auch nach den Gratis-Checks (Bezahlseite verspricht das).
            isFreeOfCharge: session.followUpOf != nil,
            context: {
                var context: [String: String] = ["area": area.rawValue, "since": since(session.since), "general": general(session.general)]
                if let pet {
                    context["species"] = pet.species.rawValue.replacingOccurrences(of: "_", with: " ")
                    context["age_group"] = ageText(pet.ageGroup)
                    // Der Name des Tiers bleibt auf dem iPhone: die KI braucht ihn nicht.
                    if pet.weightKg > 0 { context["weight_kg"] = String(format: "%.1f", pet.weightKg) }
                    let conditions = pet.conditions.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !conditions.isEmpty { context["conditions"] = String(conditions.prefix(200)) }
                }
                if !session.flags.isEmpty {
                    context["signs"] = session.flags.sorted().map { $0.replacingOccurrences(of: "_", with: " ") }.joined(separator: ", ")
                }
                if let previous {
                    let days = Calendar.current.dateComponents([.day], from: previous.date, to: .now).day ?? 0
                    context["previous"] = "\(days) days ago: \(previous.headline) (urgency \(previous.urgencyRaw))"
                }
                return context
            }
        )
    }

    private static func since(_ raw: String) -> String {
        switch raw {
        case "today": return "today"
        case "week": return "more than a week"
        default: return "a few days"
        }
    }

    private static func general(_ raw: String) -> String {
        switch raw {
        case "ill": return "seems clearly ill"
        case "quiet": return "a bit quiet or eats less"
        default: return "behaves and eats normally"
        }
    }

    private static func ageText(_ age: AgeGroup) -> String {
        switch age {
        case .young: return "young (under 1 year)"
        case .adult: return "adult"
        case .senior: return "senior"
        }
    }

    static let badges: [Badge] = [
        Badge(id: "first_check", title: T("badge.first_check"), detail: T("badge.first_check.d"), systemImage: "stethoscope"),
        Badge(id: "follow_up", title: T("badge.follow_up"), detail: T("badge.follow_up.d"), systemImage: "arrow.triangle.2.circlepath.camera.fill"),
        Badge(id: "all_round", title: T("badge.all_round"), detail: T("badge.all_round.d"), systemImage: "checkmark.seal.fill"),
        Badge(id: "checkup", title: T("badge.checkup"), detail: T("badge.checkup.d"), systemImage: "cross.case.fill"),
        Badge(id: "checks_10", title: T("badge.checks_10"), detail: T("badge.checks_10.d"), systemImage: "folder.fill"),
        Badge(id: "family", title: T("badge.family"), detail: T("badge.family.d"), systemImage: "pawprint.fill")
    ]

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "pawprint.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "species", title: T("q.species.title"),
                kind: .choice(Species.allCases.map { OnboardingOption($0.rawValue, title: T("species.\($0.rawValue)"), systemImage: $0.symbol) })
            ),
            OnboardingQuestion(
                id: "age", title: T("q.age.title"),
                kind: .choice([
                    OnboardingOption("young", title: T("age.young"), subtitle: T("age.young.sub"), systemImage: "sparkles"),
                    OnboardingOption("adult", title: T("age.adult"), subtitle: T("age.adult.sub"), systemImage: "heart.fill"),
                    OnboardingOption("senior", title: T("age.senior"), subtitle: T("age.senior.sub"), systemImage: "leaf.fill")
                ])
            ),
            OnboardingQuestion(
                id: "concerns", title: T("q.concerns.title"), subtitle: T("q.concerns.sub"),
                kind: .multiChoice(
                    [BodyArea.skin, .eye, .ear, .mouth, .coat, .figure, .paw].map {
                        OnboardingOption($0.rawValue, title: T("area.\($0.rawValue)"), systemImage: $0.symbol)
                    } + [OnboardingOption("none", title: T("q.concerns.none"), systemImage: "checkmark.shield.fill")]
                )
            ),
            OnboardingQuestion(
                id: "checkup", title: T("q.checkup.title"), subtitle: T("q.checkup.sub"),
                kind: .choice([
                    OnboardingOption("lt6", title: T("q.checkup.lt6"), systemImage: "calendar"),
                    OnboardingOption("lt12", title: T("q.checkup.lt12"), systemImage: "calendar.badge.clock"),
                    OnboardingOption("gt12", title: T("q.checkup.gt12"), systemImage: "calendar.badge.exclamationmark"),
                    OnboardingOption("unknown", title: T("q.checkup.unknown"), systemImage: "questionmark.circle")
                ])
            ),
            OnboardingQuestion(
                id: "safety", title: T("q.safety.title"), subtitle: T("q.safety.sub"),
                kind: .info(systemImage: "cross.case.fill", bullets: [T("q.safety.b1"), T("q.safety.b2"), T("q.safety.b3")])
            )
        ]
    }
}
