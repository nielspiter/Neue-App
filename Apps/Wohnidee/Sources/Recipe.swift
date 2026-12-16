import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "interior"

    /// Grundstil „Etapio leicht“ (DESIGN_STANDARD, 16.12.2026): Weiß/kühles Grau, Systemschrift, Radius 20, feine Linien,
    /// ein Ultramarin-Akzent, Pillen-Knöpfe. Aufbau der Bildschirme aus Fassung 4 bleibt. Farben und Maße der
    /// app-eigenen Bausteine stehen in `Views/Grundriss.swift`.
    static let theme = Theme(
        accent: Grundriss.accentFill,
        accentSecondary: Color(hex: Grundriss.inkHex),
        onAccent: Grundriss.onAccent,
        fontDesign: .default,
        cornerRadius: 20,
        scanSymbol: "camera.fill",
        surface: .filled,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .grouped,
        headingWeight: .semibold,
        layout: LayoutVariants(
            // Klassische Leiste: Wörter unten, Kamera als beschrifteter eckiger Knopf rechts (Menüleiste P1).
            shell: .classic,
            onboardingProgress: .bar,
            onboardingOptions: .tiles,
            onboardingCentered: true,
            entry: .straightToScan,
            paywall: .comparison,
            discovery: .calm,
            captureFrame: .none,
            roadmap: .stepper,
            // Abo im Profil als schlichte Zeilen, kein Werbeband (Profil P1).
            profile: .list
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Etapio",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "wohnidee.premium.yearly",
            monthlyID: "wohnidee.premium.monthly",
            // Bewusst kein Wochenabo (Messlatte A4, Soll X2).
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/wohnidee/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/wohnidee/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    /// Ehrlich: Ohne Abo bleibt alles außer weiteren Vorschlägen.
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "sparkles", text: T("paywall.b.proposals"), freeValue: "3×", premiumValue: "∞"),
                PaywallBenefit(systemImage: "square.grid.2x2", text: T("paywall.b.rooms"), freeValue: "✓"),
                PaywallBenefit(systemImage: "flag.checkered", text: T("paywall.b.plan"), freeValue: "✓"),
                PaywallBenefit(systemImage: "square.and.arrow.up", text: T("paywall.b.share"), freeValue: "✓")
            ],
            symbol: "sofa.fill"
        )
    }

    /// Kamera-Ablauf für ein Werkzeug mit gewähltem Stil und Budget.
    static func scanConfig(tool: Tool, style: Style?, budget: Budget, swapItem: String, styleFromPhoto: Bool = false) -> ScanFlowConfig {
        ScanFlowConfig(
            title: tool.title,
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3")],
            // Mit Inspirationsfoto: erst der eigene Raum, dann das Vorbild (auch aus der Mediathek); nicht schon nach dem ersten Foto auswerten.
            extraShots: styleFromPhoto
                ? [ExtraShot(title: T("scan.extra.inspo"), hint: T("scan.extra.inspo.hint"))]
                : [ExtraShot(title: T("scan.extra.other"), hint: T("scan.extra.other.hint"))],
            autoAnalyzeAfterFirstShot: !styleFromPhoto,
            context: {
                var values: [String: String] = ["tool": tool.rawValue, "budget": String(budget.rawValue)]
                if styleFromPhoto { values["style_source"] = "photo" } else if let style { values["style"] = style.rawValue }
                if tool == .swap, !swapItem.isEmpty { values["swap_item"] = String(swapItem.prefix(80)) }
                if OnboardingStore.load()["housing"] == "rent" { values["housing"] = "rent" }
                return values
            },
            capturePrivacyLine: T("scan.privacy")
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_idea", title: T("badge.first_idea"), detail: T("badge.first_idea.d"), systemImage: "sparkles"),
        Badge(id: "first_step", title: T("badge.first_step"), detail: T("badge.first_step.d"), systemImage: "checkmark.circle.fill"),
        Badge(id: "three_rooms", title: T("badge.three_rooms"), detail: T("badge.three_rooms.d"), systemImage: "square.grid.2x2.fill"),
        Badge(id: "finished", title: T("badge.finished"), detail: T("badge.finished.d"), systemImage: "house.fill")
    ]

    /// Kurze Begrüßung, eine Frage, dann sofort das erste Foto.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "sofa.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "housing", title: T("q.housing.title"), subtitle: T("q.housing.sub"),
                kind: .choice([
                    OnboardingOption("rent", title: T("q.housing.rent"), systemImage: "key.fill"),
                    OnboardingOption("own", title: T("q.housing.own"), systemImage: "house.fill")
                ])
            )
        ]
    }
}

@MainActor
enum Achievements {
    static func evaluate(rooms: [SavedRoom], badges: BadgeStore) {
        badges.evaluate("first_idea", when: !rooms.isEmpty)
        badges.evaluate("first_step", when: rooms.contains { !$0.done.isEmpty })
        badges.evaluate("three_rooms", when: rooms.count >= 3)
        badges.evaluate("finished", when: rooms.contains(where: \.isFinished))
    }
}
