import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "cards"

    /// Grundstil „Valtago leicht“ (Projektstandard Design 23:25), vorher „Grading-Etikett“. Stilwechsel = nur `Style.swift` (`KWStyle`) und dieses `theme` tauschen;
    /// die anderen Entwürfe liegen in `entwuerfe/` (`kartenwert-entwuerfe.json`, `theme-empfehlung.md`). Der Kern kennt nur
    /// `fontDesign`; die eigenen Schriften (Encode Sans) nutzen die eigenen Bildschirme über `KWStyle`.
    static let theme = Theme(
        accent: KWStyle.ac,
        accentSecondary: KWStyle.ac2,
        onAccent: KWStyle.onAc,
        fontDesign: .default,
        cornerRadius: KWStyle.radius,
        scanSymbol: "viewfinder",
        surface: .elevated,
        buttonShape: .capsule,
        buttonFill: .solid,
        // Kern-Bildschirme (Bezahlseite, Fragebogen, Profil-Liste) auf Grau; die eigenen Bildschirme legen das Acrylgrau
        // `KWStyle.bg` selbst darunter (`.kwScreen()`).
        backdrop: .grouped,
        headingWeight: .semibold,
        layout: LayoutVariants(
            // Menüleiste A1 (Entwurf): Start · Sammlung · [Kamera, erhöht] · Wert · Profil, Wörter unter allen Zeichen.
            shell: .dock,
            onboardingProgress: .counter,
            onboardingOptions: .tiles,
            onboardingCentered: true,
            entry: .straightToScan,
            paywall: .spotlight,
            discovery: .beam,
            captureFrame: .portrait,
            roadmap: .cards,
            // Abo-Block des Kerns als schlichte Zeilen; der Beleg darüber kommt aus `SubscriptionReceipt`.
            profile: .list
        )
    )

    /// Goldton für besondere Karten (Top-Karten, Grading lohnt sich) = Urteilsfarbe „Wertvoll“.
    static let gold = KWStyle.v1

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
        // Kern-Texte in der in der App gewählten Sprache (der Kern hat bisher nur de/en; wirkt ab dem Start).
        texts: [
            "trust.confidence.high": T("core.trust.confidence.high"),
            "trust.confidence.medium": T("core.trust.confidence.medium"),
            "trust.confidence.low": T("core.trust.confidence.low")
        ]
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "camera.viewfinder", text: T("paywall.b.scans"), freeValue: "5×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "chart.line.uptrend.xyaxis", text: T("paywall.b.live"), freeValue: "✓"),
            PaywallBenefit(systemImage: "checkmark.seal.fill", text: T("paywall.b.grading"), freeValue: "✓"),
            PaywallBenefit(systemImage: "books.vertical.fill", text: T("paywall.b.binder"), freeValue: "✓")
        ],
        symbol: "sparkles.rectangle.stack.fill"
    )

    /// Kamera für Karten. `focusCondition`: Weg „Zustand schätzen“ (Nahaufnahme der Ecken zuerst angeboten). Es geht dabei
    /// keine zusätzliche Angabe ins Netz (Datenblatt unverändert, neue Felder nur mit Ja des Inhabers).
    static func scanConfig(answers: OnboardingAnswers, focusCondition: Bool = false) -> ScanFlowConfig {
        ScanFlowConfig(
            title: focusCondition ? T("scan.title.condition") : T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: focusCondition ? [
                ExtraShot(title: T("scan.extra.corners"), hint: T("scan.extra.corners.hint")),
                ExtraShot(title: T("scan.extra.back"), hint: T("scan.extra.back.hint"))
            ] : [
                ExtraShot(title: T("scan.extra.back"), hint: T("scan.extra.back.hint")),
                ExtraShot(title: T("scan.extra.corners"), hint: T("scan.extra.corners.hint"))
            ],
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

    /// Kamera für Münzen (eigenes Proxy-Rezept `coins`): Vorderseite, dann Rückseite. Der Kern kennt keine Pflicht-Zusatzfotos;
    /// deshalb fragt die Kamera die Rückseite als erstes Zusatzfoto ab und die Auswertung sagt ohne Rückseite nie „sicher“.
    static func coinScanConfig(answers: OnboardingAnswers, focusCondition: Bool = false) -> ScanFlowConfig {
        ScanFlowConfig(
            title: focusCondition ? T("coin.scan.title.condition") : T("coin.scan.title"),
            tips: [T("coin.scan.tip.1"), T("coin.scan.tip.2"), T("coin.scan.tip.3")],
            analyzingSteps: [T("coin.scan.step.1"), T("coin.scan.step.2"), T("coin.scan.step.3")],
            descriptionPrompt: T("coin.scan.describe"),
            extraShots: [
                ExtraShot(title: T("coin.scan.back"), hint: T("coin.scan.back.hint")),
                ExtraShot(title: T("coin.scan.edge"), hint: T("coin.scan.edge.hint"))
            ],
            recipeID: "coins",
            context: {
                var context: [String: String] = [:]
                if answers["goal"] == "sell" { context["goal"] = "selling some coins" }
                return context
            }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_card", title: T("badge.first_card"), detail: T("badge.first_card.d"), systemImage: "rectangle.portrait.fill"),
        Badge(id: "binder_page", title: T("badge.binder_page"), detail: T("badge.binder_page.d"), systemImage: "square.grid.3x3.fill"),
        Badge(id: "cards_50", title: T("badge.cards_50"), detail: T("badge.cards_50.d"), systemImage: "books.vertical.fill"),
        Badge(id: "protected", title: T("badge.protected"), detail: T("badge.protected.d"), systemImage: "shield.fill"),
        Badge(id: "gem", title: T("badge.gem"), detail: T("badge.gem.d"), systemImage: "diamond.fill"),
        Badge(id: "value_100", title: T("badge.value_100"), detail: T("badge.value_100.d"), systemImage: "eurosign.circle.fill"),
        Badge(id: "value_500", title: T("badge.value_500"), detail: T("badge.value_500.d"), systemImage: "trophy.fill"),
        Badge(id: "two_games", title: T("badge.two_games"), detail: T("badge.two_games.d"), systemImage: "square.stack.3d.up.fill")
    ]

    /// Kurze Begrüßung: höchstens drei Seiten, dann direkt das erste Foto.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .showcase(imageName: "demo-scan.jpg", lines: [
                    ShowcaseLine(T("q.welcome.l1"), detail: T("q.welcome.l1.detail"), systemImage: "checkmark.seal.fill"),
                    ShowcaseLine(T("q.welcome.l2"), detail: T("q.welcome.l2.detail"), systemImage: "link"),
                    ShowcaseLine(T("q.welcome.l3"), detail: T("q.welcome.l3.detail"), systemImage: "square.grid.3x3.fill")
                ], footnote: T("q.welcome.privacy"))
            ),
            OnboardingQuestion(
                id: "collects", title: T("q.collects.title"), subtitle: T("q.collects.sub"),
                kind: .multiChoice([
                    OnboardingOption("game cards", title: T("q.collects.game"), systemImage: "sparkles"),
                    OnboardingOption("sports cards", title: T("q.collects.sports"), systemImage: "sportscourt.fill"),
                    OnboardingOption("vintage cards", title: T("q.collects.vintage"), systemImage: "clock.arrow.circlepath"),
                    OnboardingOption("mixed", title: T("q.collects.mixed"), systemImage: "square.stack.3d.up.fill")
                ])
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"), subtitle: T("q.goal.sub"),
                kind: .choice([
                    OnboardingOption("value", title: T("q.goal.value"), subtitle: T("q.goal.value.sub"), systemImage: "chart.pie.fill"),
                    OnboardingOption("sell", title: T("q.goal.sell"), subtitle: T("q.goal.sell.sub"), systemImage: "arrow.left.arrow.right"),
                    OnboardingOption("grade", title: T("q.goal.grade"), subtitle: T("q.goal.grade.sub"), systemImage: "checkmark.seal.fill")
                ])
            )
        ]
    }
}

/// Abzeichen.
@MainActor
enum Achievements {
    static func evaluate(cards: [CollectedCard], badges: BadgeStore) {
        let summary = Valuation.summary(of: cards)
        badges.evaluate("first_card", when: summary.uniqueCount >= 1)
        badges.evaluate("binder_page", when: summary.uniqueCount >= 9)
        badges.evaluate("cards_50", when: summary.uniqueCount >= 50)
        badges.evaluate("protected", when: cards.contains { $0.storage != "binder" })
        badges.evaluate("gem", when: cards.contains { Valuation.basis(of: $0).isProven && Valuation.rankValue(of: $0) >= 50 })
        badges.evaluate("value_100", when: summary.low >= 100)
        badges.evaluate("value_500", when: summary.low >= 500)
        badges.evaluate("two_games", when: Set(cards.map(\.game)).count >= 2)
    }
}
