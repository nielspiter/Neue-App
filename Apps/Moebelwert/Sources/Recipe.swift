import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Aufbau-Zeile aus docs/VARIANTEN.md (Welle 2): dock | counter | rows | links | planThenMain | timeline | beam |
/// rounded | cards | outlined | rounded, gradient | tinted | serif, heavy.
enum AppRecipe {
    static let appID = "furniture"

    static let theme = Theme(
        accent: Color(hex: 0x9A5B2E),
        accentSecondary: Color(hex: 0x2F6B57),
        onAccent: .white,
        fontDesign: .serif,
        cornerRadius: 12,
        scanSymbol: "chair.lounge.fill",
        surface: .outlined,
        buttonShape: .rounded,
        buttonFill: .gradient,
        backdrop: .tinted,
        headingWeight: .heavy,
        layout: LayoutVariants(
            shell: .dock,
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .timeline,
            discovery: .beam,
            captureFrame: .rounded,
            roadmap: .cards
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Möbelwert",
        theme: theme,
        freeScans: 3,
        // Bewusst ohne Wochenabo (Marktbericht 05: Wochenabos sind der häufigste Ärger der Nische).
        subscriptions: SubscriptionConfig(
            yearlyID: "moebelwert.premium.yearly",
            monthlyID: "moebelwert.premium.monthly",
            weeklyID: nil,
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/moebelwert/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/moebelwert/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "chair.lounge.fill", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "hammer.fill", text: T("paywall.b.restore"), freeValue: "✓"),
            PaywallBenefit(systemImage: "magnifyingglass", text: T("paywall.b.clues"), freeValue: "✓"),
            PaywallBenefit(systemImage: "square.and.arrow.up", text: T("paywall.b.export"), freeValue: "✓")
        ],
        symbol: "chair.lounge.fill"
    )

    /// Die Reihenfolge der Fotos, damit die KI weiß, was sie sieht.
    static let photoOrder = "1 whole piece, 2 label/stamp/underside, 3 joints/drawer/hardware, 4 damage close-up (each optional after the first)"

    static func scanConfig(answers: OnboardingAnswers, knownFacts: String = "") -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.label"), hint: T("scan.extra.label.hint")),
                ExtraShot(title: T("scan.extra.joints"), hint: T("scan.extra.joints.hint")),
                ExtraShot(title: T("scan.extra.damage"), hint: T("scan.extra.damage.hint"))
            ],
            consentNote: T("consent.note"),
            context: {
                var context: [String: String] = ["photos": photoOrder]
                if let goal = Goal(rawValue: answers["goal"] ?? "") { context["goal"] = goal.promptText }
                context["skill"] = Skill(answers: answers).promptText
                let channels = answers.list("channels").filter { $0 != "none" }
                if !channels.isEmpty { context["preferred_channels"] = channels.joined(separator: ", ") }
                if !knownFacts.isEmpty { context["description"] = knownFacts }
                return context
            }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_piece", title: T("badge.first_piece"), detail: T("badge.first_piece.d"), systemImage: "chair.lounge.fill"),
        Badge(id: "detective", title: T("badge.detective"), detail: T("badge.detective.d"), systemImage: "magnifyingglass"),
        Badge(id: "decided", title: T("badge.decided"), detail: T("badge.decided.d"), systemImage: "checkmark.seal.fill"),
        Badge(id: "measured", title: T("badge.measured"), detail: T("badge.measured.d"), systemImage: "ruler.fill"),
        Badge(id: "first_sale", title: T("badge.first_sale"), detail: T("badge.first_sale.d"), systemImage: "banknote.fill"),
        Badge(id: "rescued", title: T("badge.rescued"), detail: T("badge.rescued.d"), systemImage: "hammer.fill"),
        Badge(id: "collection_10", title: T("badge.collection_10"), detail: T("badge.collection_10.d"), systemImage: "square.grid.3x3.fill")
    ]

    /// Kurzer Fragebogen: jede Antwort ändert etwas am Ergebnis (Plan, Rechnung, Verkaufsweg).
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "chair.lounge.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"), subtitle: T("q.goal.sub"),
                kind: .choice(Goal.allCases.map {
                    OnboardingOption($0.rawValue, title: T("q.goal.\($0.rawValue)"), subtitle: T("q.goal.\($0.rawValue).sub"), systemImage: $0.symbol)
                })
            ),
            OnboardingQuestion(
                id: "skill", title: T("q.skill.title"), subtitle: T("q.skill.sub"),
                kind: .choice(Skill.allCases.map {
                    OnboardingOption($0.rawValue, title: T("q.skill.\($0.rawValue)"), subtitle: T("q.skill.\($0.rawValue).sub"), systemImage: $0.symbol)
                })
            ),
            OnboardingQuestion(
                id: "channels", title: T("q.channels.title"), subtitle: T("q.channels.sub"),
                kind: .multiChoice([
                    OnboardingOption("kleinanzeigen", title: "Kleinanzeigen", systemImage: "mappin.and.ellipse"),
                    OnboardingOption("ebay", title: "eBay", systemImage: "shippingbox.fill"),
                    OnboardingOption("auction", title: T("channel.auction"), systemImage: "building.columns.fill"),
                    OnboardingOption("none", title: T("q.channels.none"), systemImage: "questionmark.circle")
                ]),
                isVisible: { $0["goal"] != Goal.buy.rawValue }
            )
        ]
    }
}

/// Was der Nutzer mit seinen Möbeln vorhat (Fragebogen).
enum Goal: String, CaseIterable {
    case decide, sell, buy, restore

    var symbol: String {
        switch self {
        case .decide: return "archivebox.fill"
        case .sell: return "eurosign.circle.fill"
        case .buy: return "cart.fill"
        case .restore: return "hammer.fill"
        }
    }

    var promptText: String {
        switch self {
        case .decide: return "inherited or clearing a household, wants to decide: keep, restore or sell"
        case .sell: return "wants to sell for a fair price"
        case .buy: return "considering buying this piece at a flea market or online; wants to know a fair purchase price"
        case .restore: return "wants to restore it and keep or resell it"
        }
    }
}

/// Wie geschickt der Nutzer mit Werkzeug ist. Bestimmt, welche Arbeiten die Rechnung als "selbst machen" zählt.
enum Skill: String, CaseIterable {
    case noTools = "none", basic = "some", experienced

    init(answers: OnboardingAnswers) {
        self = Skill(rawValue: answers["skill"] ?? "") ?? .basic
    }

    var symbol: String {
        switch self {
        case .noTools: return "hand.raised.fill"
        case .basic: return "wrench.adjustable.fill"
        case .experienced: return "hammer.fill"
        }
    }

    var promptText: String {
        switch self {
        case .noTools: return "no tools, prefers a workshop"
        case .basic: return "can clean, oil, glue and tighten"
        case .experienced: return "experienced, can refinish and repair veneer"
        }
    }

    /// Darf der Nutzer eine Arbeit dieser Schwierigkeit selbst machen?
    func canDo(_ difficulty: String) -> Bool {
        switch self {
        case .noTools: return difficulty == "easy"
        case .basic: return difficulty != "hard"
        case .experienced: return true
        }
    }
}

/// Abzeichen auswerten.
@MainActor
enum Achievements {
    static func evaluate(pieces: [Piece], badges: BadgeStore) {
        badges.evaluate("first_piece", when: !pieces.isEmpty)
        badges.evaluate("detective", when: pieces.contains { $0.photoCount >= 3 })
        badges.evaluate("decided", when: pieces.contains { $0.decision != .open })
        badges.evaluate("measured", when: pieces.contains { $0.hasMeasurements })
        badges.evaluate("first_sale", when: pieces.contains { $0.decision == .sold })
        badges.evaluate("rescued", when: pieces.contains { $0.workDone })
        badges.evaluate("collection_10", when: pieces.count >= 10)
    }
}
