import SwiftUI
import PhotoCore

/// Wofür jemand Gebrauchtes kauft. Bestimmt, was im Ergebnis zuerst kommt und welche Obergrenze gilt.
enum Purpose: String, CaseIterable, Identifiable {
    /// Für mich selbst: fairer Preis zählt.
    case own
    /// Zum Weiterverkaufen: Gewinn zählt.
    case resale
    /// Beides.
    case both

    var id: String { rawValue }
    var title: String { T("purpose.\(rawValue)") }
    var systemImage: String {
        switch self {
        case .own: return "house.fill"
        case .resale: return "arrow.triangle.2.circlepath"
        case .both: return "square.split.2x1.fill"
        }
    }
    var showsResaleFirst: Bool { self == .resale }
}

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "bargain"

    static let theme = Theme(
        accent: Color(hex: 0x4F7F0A),
        accentSecondary: Color(hex: 0xE3A008),
        onAccent: .white,
        fontDesign: .rounded,
        cornerRadius: 18,
        scanSymbol: "scope",
        surface: .outlined,
        buttonShape: .rounded,
        buttonFill: .solid,
        backdrop: .tinted,
        headingWeight: .bold,
        layout: LayoutVariants(
            shell: .floating,
            onboardingProgress: .bar,
            onboardingOptions: .rows,
            onboardingCentered: true,
            entry: .straightToScan,
            paywall: .spotlight,
            discovery: .rings,
            captureFrame: .corners,
            roadmap: .cards
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Kaufradar",
        theme: theme,
        freeScans: 5,
        subscriptions: SubscriptionConfig(
            yearlyID: "kaufradar.premium.yearly",
            monthlyID: "kaufradar.premium.monthly",
            trialDays: 3
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/kaufradar/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/kaufradar/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "scope", text: T("paywall.b.checks"), freeValue: "5×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "bubble.left.and.text.bubble.right.fill", text: T("paywall.b.haggle"), freeValue: "✓"),
            PaywallBenefit(systemImage: "exclamationmark.shield.fill", text: T("paywall.b.fraud"), freeValue: "✓"),
            PaywallBenefit(systemImage: "bookmark.fill", text: T("paywall.b.watch"), freeValue: "✓")
        ],
        symbol: "scope"
    )

    static func purpose(_ answers: OnboardingAnswers) -> Purpose {
        Purpose(rawValue: answers["purpose"] ?? "") ?? .own
    }

    static func scanConfig(answers: OnboardingAnswers) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.price"), hint: T("scan.extra.price.hint")),
                ExtraShot(title: T("scan.extra.detail"), hint: T("scan.extra.detail.hint"))
            ],
            consentNote: T("scan.consent"),
            context: {
                var context: [String: String] = [:]
                switch purpose(answers) {
                case .own: context["purpose"] = "buying it for personal use, wants a fair price"
                case .resale: context["purpose"] = "buying it to resell it with profit"
                case .both: context["purpose"] = "personal use, but resale value matters too"
                }
                let places = answers.list("places")
                if !places.isEmpty { context["place"] = places.joined(separator: ", ") }
                return context
            }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_check", title: T("badge.first_check"), detail: T("badge.first_check.d"), systemImage: "scope"),
        Badge(id: "first_steal", title: T("badge.first_steal"), detail: T("badge.first_steal.d"), systemImage: "bolt.fill"),
        Badge(id: "first_haggle", title: T("badge.first_haggle"), detail: T("badge.first_haggle.d"), systemImage: "bubble.left.and.bubble.right.fill"),
        Badge(id: "first_buy", title: T("badge.first_buy"), detail: T("badge.first_buy.d"), systemImage: "bag.fill"),
        Badge(id: "saved_50", title: T("badge.saved_50"), detail: T("badge.saved_50.d"), systemImage: "eurosign.circle.fill"),
        Badge(id: "saved_200", title: T("badge.saved_200"), detail: T("badge.saved_200.d"), systemImage: "trophy.fill"),
        Badge(id: "first_flip", title: T("badge.first_flip"), detail: T("badge.first_flip.d"), systemImage: "arrow.triangle.2.circlepath"),
        Badge(id: "finds_10", title: T("badge.finds_10"), detail: T("badge.finds_10.d"), systemImage: "binoculars.fill")
    ]

    /// Kurze Begrüßung: drei Seiten, dann direkt das erste Angebot.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "scope", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "purpose", title: T("q.purpose.title"), subtitle: T("q.purpose.sub"),
                kind: .choice([
                    OnboardingOption("own", title: T("purpose.own"), subtitle: T("q.purpose.own.sub"), systemImage: Purpose.own.systemImage),
                    OnboardingOption("resale", title: T("purpose.resale"), subtitle: T("q.purpose.resale.sub"), systemImage: Purpose.resale.systemImage),
                    OnboardingOption("both", title: T("purpose.both"), subtitle: T("q.purpose.both.sub"), systemImage: Purpose.both.systemImage)
                ])
            ),
            OnboardingQuestion(
                id: "places", title: T("q.places.title"), subtitle: T("q.places.sub"),
                kind: .multiChoice([
                    OnboardingOption("flea market", title: T("q.places.flea"), systemImage: "tent.fill"),
                    OnboardingOption("classified ads", title: T("q.places.ads"), systemImage: "iphone"),
                    OnboardingOption("second-hand shop", title: T("q.places.shop"), systemImage: "storefront.fill"),
                    OnboardingOption("garage sale", title: T("q.places.garage"), systemImage: "door.garage.closed")
                ])
            )
        ]
    }
}

/// Abzeichen auswerten.
@MainActor
enum Achievements {
    static func evaluate(finds: [Find], badges: BadgeStore) {
        let summary = Deal.summary(of: finds)
        badges.evaluate("first_check", when: !finds.isEmpty)
        badges.evaluate("first_steal", when: finds.contains { find in
            find.analysis.map { Deal.isBelowQuickSale(asking: find.askingPrice, market: $0.market) } ?? false
        })
        badges.evaluate("first_haggle", when: finds.contains { $0.status != .watching && $0.status != .passed })
        badges.evaluate("first_buy", when: summary.boughtCount >= 1)
        badges.evaluate("saved_50", when: summary.saved >= 50)
        badges.evaluate("saved_200", when: summary.saved >= 200)
        badges.evaluate("first_flip", when: summary.flipCount >= 1)
        badges.evaluate("finds_10", when: finds.count >= 10)
    }
}
