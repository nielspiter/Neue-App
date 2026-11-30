import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "outfit"

    /// Pflaume und Safran, Serifenschrift: wie ein Etikett aus der Schneiderei.
    static let theme = Theme(
        accent: adaptive(light: 0x712D61, dark: 0xD7A1CC),
        accentSecondary: Color(hex: 0xD99A2B),
        onAccent: adaptive(light: 0xFFFFFF, dark: 0x24101F),
        fontDesign: .serif,
        cornerRadius: 20,
        scanSymbol: "camera.aperture",
        surface: .elevated,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .tinted,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .dock,
            onboardingProgress: .segments,
            onboardingOptions: .rows,
            onboardingCentered: true,
            entry: .planThenMain,
            paywall: .spotlight,
            discovery: .rings,
            captureFrame: .none,
            roadmap: .cards
        )
    )

    /// Im dunklen Modus ein helleres Pflaume, damit Auswahl-Knöpfe und Texte gut lesbar bleiben.
    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        func ui(_ hex: UInt32) -> UIColor {
            UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                    blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        }
        return Color(UIColor { $0.userInterfaceStyle == .dark ? ui(dark) : ui(light) })
    }

    static let config = AppConfig(
        id: appID,
        displayName: "Stilfaden",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "stilfaden.premium.yearly",
            monthlyID: "stilfaden.premium.monthly",
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/stilfaden/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/stilfaden/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        // Gleicher, ehrlicher Datenschutz-Satz wie vor der Kamera (die Namen der eigenen Teile gehen mit an die KI).
        texts: ["settings.privacy.body": T("core.privacy.body")]
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "camera.aperture", text: T("paywall.b.checks"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "hanger", text: T("paywall.b.pieces"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "gift.fill", text: T("paywall.b.free"), freeValue: "✓"),
            PaywallBenefit(systemImage: "square.and.arrow.up", text: T("paywall.b.export"), freeValue: "✓")
        ],
        symbol: "tshirt.fill"
    )

    enum Mode { case outfit, piece, buy }

    static func scanConfig(mode: Mode, answers: OnboardingAnswers, occasion: Occasion, weather: Weather, wardrobe: [String]) -> ScanFlowConfig {
        let isPiece = mode != .outfit
        let modeName: String
        switch mode {
        case .outfit: modeName = "outfit"
        case .piece: modeName = "piece"
        case .buy: modeName = "buy"
        }
        return ScanFlowConfig(
            title: mode == .buy ? T("scan.buy.title") : isPiece ? T("scan.piece.title") : T("scan.title"),
            tips: isPiece
                ? [T("scan.privacy"), T("scan.piece.tip.1"), T("scan.piece.tip.2"), T("scan.piece.tip.3")]
                : [T("scan.privacy"), T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: isPiece
                ? [ExtraShot(title: T("scan.extra.label"), hint: T("scan.extra.label.hint"))]
                : [ExtraShot(title: T("scan.extra.shoes"), hint: T("scan.extra.shoes.hint"))],
            context: {
                var context: [String: String] = ["mode": modeName, "occasion": occasion.rawValue, "weather": weather.rawValue]
                if let style = answers["style"] { context["style"] = style }
                let colors = answers.list("colors")
                if !colors.isEmpty { context["colors"] = colors.joined(separator: ", ") }
                if let goal = answers["goal"] { context["goal"] = goal }
                let summary = WardrobeContext.summary(wardrobe)
                if !summary.isEmpty { context["wardrobe"] = summary }
                return context
            }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_look", title: T("badge.first_look"), detail: T("badge.first_look.d"), systemImage: "camera.aperture"),
        Badge(id: "first_piece", title: T("badge.first_piece"), detail: T("badge.first_piece.d"), systemImage: "tshirt.fill"),
        Badge(id: "closet_10", title: T("badge.closet_10"), detail: T("badge.closet_10.d"), systemImage: "square.grid.2x2.fill"),
        Badge(id: "closet_25", title: T("badge.closet_25"), detail: T("badge.closet_25.d"), systemImage: "square.grid.3x3.fill"),
        Badge(id: "first_wear", title: T("badge.first_wear"), detail: T("badge.first_wear.d"), systemImage: "wand.and.stars"),
        Badge(id: "sleeper", title: T("badge.sleeper"), detail: T("badge.sleeper.d"), systemImage: "alarm.fill"),
        Badge(id: "streak_7", title: T("badge.streak_7"), detail: T("badge.streak_7.d"), systemImage: "flame.fill"),
        Badge(id: "thirty", title: T("badge.thirty"), detail: T("badge.thirty.d"), systemImage: "rosette")
    ]

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "tshirt.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "style", title: T("q.style.title"), subtitle: T("q.style.sub"),
                kind: .choice([
                    OnboardingOption("classic", title: T("q.style.classic"), subtitle: T("q.style.classic.sub"), systemImage: "crown.fill"),
                    OnboardingOption("casual", title: T("q.style.casual"), subtitle: T("q.style.casual.sub"), systemImage: "cup.and.saucer.fill"),
                    OnboardingOption("minimal", title: T("q.style.minimal"), subtitle: T("q.style.minimal.sub"), systemImage: "circle"),
                    OnboardingOption("sporty", title: T("q.style.sporty"), subtitle: T("q.style.sporty.sub"), systemImage: "figure.run"),
                    OnboardingOption("creative", title: T("q.style.creative"), subtitle: T("q.style.creative.sub"), systemImage: "paintpalette.fill")
                ])
            ),
            OnboardingQuestion(
                id: "occasions", title: T("q.occasions.title"), subtitle: T("q.occasions.sub"),
                kind: .multiChoice(Occasion.allCases.map { OnboardingOption($0.rawValue, title: $0.title, systemImage: $0.symbol) })
            ),
            OnboardingQuestion(
                id: "colors", title: T("q.colors.title"), subtitle: T("q.colors.sub"),
                kind: .multiChoice([
                    OnboardingOption("neutral", title: T("q.colors.neutral")),
                    OnboardingOption("earth", title: T("q.colors.earth")),
                    OnboardingOption("dark", title: T("q.colors.dark")),
                    OnboardingOption("pastel", title: T("q.colors.pastel")),
                    OnboardingOption("bright", title: T("q.colors.bright"))
                ])
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"),
                kind: .choice([
                    OnboardingOption("wear_more", title: T("q.goal.wear_more"), subtitle: T("q.goal.wear_more.sub"), systemImage: "arrow.triangle.2.circlepath"),
                    OnboardingOption("save", title: T("q.goal.save"), subtitle: T("q.goal.save.sub"), systemImage: "eurosign.circle.fill"),
                    OnboardingOption("polished", title: T("q.goal.polished"), subtitle: T("q.goal.polished.sub"), systemImage: "sparkles"),
                    OnboardingOption("morning", title: T("q.goal.morning"), subtitle: T("q.goal.morning.sub"), systemImage: "alarm.fill")
                ])
            ),
            OnboardingQuestion(
                id: "closet", title: T("q.closet.title"), subtitle: T("q.closet.sub"),
                kind: .choice([
                    OnboardingOption("small", title: T("q.closet.small")),
                    OnboardingOption("medium", title: T("q.closet.medium")),
                    OnboardingOption("large", title: T("q.closet.large"))
                ])
            )
        ]
    }

    /// Anlass, mit dem "Heute" startet: der erste aus dem Fragebogen.
    static func defaultOccasion(_ answers: OnboardingAnswers) -> Occasion {
        answers.list("occasions").compactMap(Occasion.init(rawValue:)).first ?? .casual
    }

    /// Wie viele Teile der Fahrplan zuerst vorschlägt, je nach Schrankgröße.
    static func closetTarget(_ answers: OnboardingAnswers) -> Int {
        switch answers["closet"] {
        case "small": return 8
        case "large": return 20
        default: return 12
        }
    }
}
