import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "cards"

    /// Alle Farben und Maße kommen aus `KWStyle` (`Style.swift`). Hauptknöpfe sind überall fast schwarz.
    static let theme = Theme(
        accent: KWStyle.fg,
        accentSecondary: KWStyle.fg,
        onAccent: KWStyle.onFg,
        fontDesign: .default,
        cornerRadius: KWStyle.radius,
        scanSymbol: "viewfinder",
        surface: .elevated,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .grouped,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .quiet,
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .straightToScan,
            paywall: .calm,
            discovery: .beam,
            captureFrame: .portrait,
            roadmap: .cards,
            profile: .list
        )
    )

    /// Kamera und Auswertung haben einen schwarzen Grund: Dort trägt der Akzent die Knöpfe, nicht die dunkle Schriftfarbe.
    static var scanTheme: Theme {
        var copy = theme
        copy.accent = KWStyle.ac
        copy.accentSecondary = KWStyle.ac
        copy.onAccent = KWStyle.onAc
        return copy
    }

    /// Lieblingskarten und „Grading lohnt sich“.
    static let gold = KWStyle.gold

    static let config = AppConfig(
        id: appID,
        displayName: "Valtago",
        theme: theme,
        freeScans: 5,
        subscriptions: SubscriptionConfig(
            yearlyID: "kartenwert.premium.yearly",
            monthlyID: "kartenwert.premium.monthly",
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/kartenwert/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/kartenwert/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        texts: coreTexts
    )

    /// Eigene Wortlaute für Texte des Kerns, in der gewählten Sprache.
    static var coreTexts: [String: String] {
        // Die Sprache stellt man hier in der App um; der Knopf des Kerns führt in die iPhone-Einstellungen.
        ["settings.language": T("core.settings.language")]
    }

    static var paywall: PaywallContent {
        var content = PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            // Das Abo bringt genau eine Sache, sie steht in der Überschrift. Alles andere ist frei und steht im Satz darunter.
            benefits: [],
            symbol: "",
            freeNote: T("paywall.free")
        )
        content.monthlyPriceFormat = T("paywall.perMonth")
        content.isBrief = true
        return content
    }

    /// Kamera für Karten. `alternateEntry`: Wechsel zur Münze.
    static func scanConfig(answers: OnboardingAnswers, alternateEntry: AlternateEntry? = nil) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.back"), hint: T("scan.extra.back.hint")),
                ExtraShot(title: T("scan.extra.corners"), hint: T("scan.extra.corners.hint"))
            ],
            alternateEntry: alternateEntry,
            context: {
                var context: [String: String] = [:]
                let collects = answers.list("collects").filter { $0 != "mixed" }
                if !collects.isEmpty { context["collects"] = collects.joined(separator: ", ") }
                switch answers["goal"] {
                case "sell": context["goal"] = "selling some cards"
                case "grade": context["goal"] = "finding cards worth grading"
                default: context["goal"] = "knowing the value of the collection"
                }
                return context
            }
        )
    }

    /// Kamera für Münzen (eigenes Proxy-Rezept `coins`): Vorderseite, dann Rückseite. Ohne Rückseite sagt die Auswertung
    /// nie „sicher“.
    static func coinScanConfig(answers: OnboardingAnswers, alternateEntry: AlternateEntry? = nil) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("coin.scan.title"),
            tips: [T("coin.scan.tip.1"), T("coin.scan.tip.2"), T("coin.scan.tip.3")],
            analyzingSteps: [T("coin.scan.step.1"), T("coin.scan.step.2"), T("coin.scan.step.3")],
            descriptionPrompt: T("coin.scan.describe"),
            extraShots: [
                ExtraShot(title: T("coin.scan.back"), hint: T("coin.scan.back.hint")),
                ExtraShot(title: T("coin.scan.edge"), hint: T("coin.scan.edge.hint"))
            ],
            recipeID: "coins",
            alternateEntry: alternateEntry,
            context: {
                var context: [String: String] = [:]
                if answers["goal"] == "sell" { context["goal"] = "selling some coins" }
                return context
            }
        )
    }

    static var badges: [Badge] {
        [
            Badge(id: "first_card", title: T("badge.first_card"), detail: T("badge.first_card.d"), systemImage: "rectangle.portrait.fill"),
            Badge(id: "binder_page", title: T("badge.binder_page"), detail: T("badge.binder_page.d"), systemImage: "square.grid.3x3.fill"),
            Badge(id: "cards_50", title: T("badge.cards_50"), detail: T("badge.cards_50.d"), systemImage: "books.vertical.fill"),
            Badge(id: "protected", title: T("badge.protected"), detail: T("badge.protected.d"), systemImage: "shield.fill"),
            Badge(id: "gem", title: T("badge.gem"), detail: T("badge.gem.d"), systemImage: "diamond.fill"),
            Badge(id: "value_100", title: T("badge.value_100"), detail: T("badge.value_100.d"), systemImage: "eurosign.circle.fill"),
            Badge(id: "value_500", title: T("badge.value_500"), detail: T("badge.value_500.d"), systemImage: "trophy.fill"),
            Badge(id: "two_games", title: T("badge.two_games"), detail: T("badge.two_games.d"), systemImage: "square.stack.3d.up.fill")
        ]
    }

    /// Kurze Begrüßung: höchstens drei Seiten, dann direkt das erste Foto.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                // Das Bild kommt aus `WelcomeHero` (über `onboardingHero`): ein Ergebnis statt Versprechen.
                kind: .info(systemImage: "", bullets: [])
            ),
            OnboardingQuestion(
                id: "collects", title: T("q.collects.title"), subtitle: T("q.collects.sub"),
                kind: .multiChoice([
                    OnboardingOption("game cards", title: T("q.collects.game")),
                    OnboardingOption("sports cards", title: T("q.collects.sports")),
                    OnboardingOption("vintage cards", title: T("q.collects.vintage")),
                    OnboardingOption("mixed", title: T("q.collects.mixed"))
                ])
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"), subtitle: T("q.goal.sub"),
                kind: .choice([
                    OnboardingOption("value", title: T("q.goal.value"), subtitle: T("q.goal.value.sub")),
                    OnboardingOption("sell", title: T("q.goal.sell"), subtitle: T("q.goal.sell.sub")),
                    OnboardingOption("grade", title: T("q.goal.grade"), subtitle: T("q.goal.grade.sub"))
                ])
            )
        ]
    }
}

/// Abzeichen. Gezählt werden Karten und Münzen; für Wert-Abzeichen nur belegte Preise.
@MainActor
enum Achievements {
    static func evaluate(cards: [CollectedCard], coins: [CollectedCoin] = [], badges: BadgeStore) {
        let summary = Valuation.summary(of: cards)
        badges.evaluate("first_card", when: summary.uniqueCount + coins.count >= 1)
        badges.evaluate("binder_page", when: summary.uniqueCount >= 9)
        badges.evaluate("cards_50", when: summary.uniqueCount >= 50)
        badges.evaluate("protected", when: cards.contains { $0.storage != "binder" })
        badges.evaluate("gem", when: cards.contains { ($0.priceBasis.unit ?? 0) >= 50 })
        badges.evaluate("value_100", when: summary.value >= 100)
        badges.evaluate("value_500", when: summary.value >= 500)
        badges.evaluate("two_games", when: Set(cards.map(\.game)).count >= 2)
    }
}
