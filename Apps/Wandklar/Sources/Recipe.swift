import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "mold"

    /// Projektstandard Design (koordination/DESIGN_STANDARD.md): hell und leicht, Himmelblau als einzige Akzentfarbe,
    /// weiße Karten mit Radius 20, Systemschrift, Pillen-Knöpfe. Farben und Bausteine stehen zentral in `Style.swift`.
    static let theme = Theme(
        accent: Color(hex: 0x0EA5E9),
        accentSecondary: Color(hex: 0xE6F6FD),
        onAccent: .white,
        fontDesign: .default,
        cornerRadius: 20,
        scanSymbol: "plus",
        surface: .elevated,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .grouped,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .dock,
            onboardingProgress: .bar,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .straightToScan,
            paywall: .comparison,
            discovery: .beam,
            captureFrame: .none,
            roadmap: .timeline
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Murento",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "wandklar.premium.yearly",
            monthlyID: "wandklar.premium.monthly",
            // Bewusst kein Wochenabo (Messlatte A4, Soll V4).
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/wandklar/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/wandklar/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: true
    )

    /// Ehrlich: Ohne Abo geht alles außer unbegrenzten Einschätzungen.
    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "viewfinder", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "photo.stack", text: T("paywall.b.history"), freeValue: "✓"),
            PaywallBenefit(systemImage: "checklist", text: T("paywall.b.cause"), freeValue: "✓"),
            PaywallBenefit(systemImage: "wind", text: T("paywall.b.air"), freeValue: "✓"),
            PaywallBenefit(systemImage: "envelope.fill", text: T("paywall.b.letter"), freeValue: "✓")
        ],
        symbol: "house.and.flag.fill"
    ) }

    /// - Parameters:
    ///   - spot: Stelle, die erneut fotografiert wird (für den Vergleich), sonst nil.
    ///   - room: beim ersten Start vorher gewählter Raum (nur ohne `spot`); geht wie bei Kontrollfotos als `room` mit.
    static func scanConfig(spot: Spot?, room presetRoom: Room? = nil) -> ScanFlowConfig {
        let room = spot?.room ?? presetRoom
        let previous = spot?.latest?.areaCm2
        return ScanFlowConfig(
            title: spot == nil ? T("scan.title") : T("scan.title.recheck"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3"), T("scan.tip.scale")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.close"), hint: T("scan.extra.close.hint")),
                ExtraShot(title: T("scan.extra.room"), hint: T("scan.extra.room.hint"))
            ],
            // Nachkontrollen einer gespeicherten Stelle sind immer frei (Soll B6.4): der Fotoverlauf bleibt ohne Abo nutzbar.
            isFreeOfCharge: spot != nil,
            // Das letzte Foto der Stelle liegt halb durchscheinend über der Kamera: gleicher Abstand, gleicher Winkel.
            referenceImages: (spot?.latest?.photo).flatMap(UIImage.init(data:)).map { [$0] } ?? [],
            context: {
                var values = AppRecipe.context(answers: OnboardingStore.load())
                if let room { values["room"] = room.aiName }
                if let previous, previous > 0 { values["previous_area"] = String(Int(previous.rounded())) }
                return values
            }
        )
    }

    /// Was die KI wissen soll: nur Antworten aus dem Fragebogen, nichts Persönliches.
    static func context(answers: OnboardingAnswers) -> [String: String] {
        var context: [String: String] = [:]
        switch answers["housing"] {
        case "rent": context["housing"] = "rents the home (tenant)"
        case "own_flat": context["housing"] = "owns a flat in a shared building"
        case "own_house": context["housing"] = "owns a house"
        default: break
        }
        let names: [String: String] = [
            "kids": "baby or small children", "lungs": "asthma, allergies or other lung condition",
            "pregnant": "pregnancy", "immune": "older people or weak immune system"
        ]
        let sensitive = answers.list("household").compactMap { names[$0] }
        if !sensitive.isEmpty { context["sensitive"] = sensitive.joined(separator: ", ") }
        return context
    }

    static var isTenant: Bool { OnboardingStore.load()["housing"] == "rent" }
    static var isSensitive: Bool { Rules.isSensitive(OnboardingStore.load()) }

    static var badges: [Badge] { [
        Badge(id: "first_spot", title: T("badge.first_spot"), detail: T("badge.first_spot.d"), systemImage: "viewfinder"),
        Badge(id: "detective", title: T("badge.detective"), detail: T("badge.detective.d"), systemImage: "magnifyingglass"),
        Badge(id: "recheck", title: T("badge.recheck"), detail: T("badge.recheck.d"), systemImage: "photo.stack"),
        Badge(id: "air_week", title: T("badge.air_week"), detail: T("badge.air_week.d"), systemImage: "wind"),
        Badge(id: "hygrometer", title: T("badge.hygrometer"), detail: T("badge.hygrometer.d"), systemImage: "humidity.fill"),
        Badge(id: "letter", title: T("badge.letter"), detail: T("badge.letter.d"), systemImage: "envelope.fill"),
        Badge(id: "resolved", title: T("badge.resolved"), detail: T("badge.resolved.d"), systemImage: "checkmark.seal.fill"),
        Badge(id: "shrinking", title: T("badge.shrinking"), detail: T("badge.shrinking.d"), systemImage: "arrow.down.right.circle.fill")
    ] }

    /// Drei Seiten, dann direkt das erste Foto.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "viewfinder", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3"), T("q.welcome.b4")])
            ),
            OnboardingQuestion(
                id: "housing", title: T("q.housing.title"), subtitle: T("q.housing.sub"),
                kind: .choice([
                    OnboardingOption("rent", title: T("q.housing.rent"), subtitle: T("q.housing.rent.sub"), systemImage: "key.fill"),
                    OnboardingOption("own_flat", title: T("q.housing.own_flat"), systemImage: "building.2.fill"),
                    OnboardingOption("own_house", title: T("q.housing.own_house"), systemImage: "house.fill")
                ])
            ),
            OnboardingQuestion(
                id: "household", title: T("q.household.title"), subtitle: T("q.household.sub"),
                kind: .multiChoice([
                    OnboardingOption("kids", title: T("q.household.kids"), systemImage: "figure.and.child.holdinghands"),
                    OnboardingOption("lungs", title: T("q.household.lungs"), systemImage: "lungs.fill"),
                    OnboardingOption("pregnant", title: T("q.household.pregnant"), systemImage: "heart.fill"),
                    OnboardingOption("immune", title: T("q.household.immune"), systemImage: "cross.case.fill"),
                    OnboardingOption("none", title: T("q.household.none"), systemImage: "checkmark.circle")
                ])
            )
        ]
    }
}

/// Abzeichen auswerten.
@MainActor
enum Achievements {
    static func evaluate(spots: [Spot], readings: Int, badges: BadgeStore) {
        badges.evaluate("first_spot", when: !spots.isEmpty)
        badges.evaluate("detective", when: spots.contains { CauseCheck.answeredCount($0.causeAnswers) >= CauseCheck.minimumAnswered })
        badges.evaluate("recheck", when: spots.contains { $0.checks.count >= 2 })
        badges.evaluate("air_week", when: Streaks.compute(dates: AiringLog.fullDays()).best >= 7)
        badges.evaluate("hygrometer", when: readings >= 3)
        badges.evaluate("letter", when: spots.contains { $0.landlordNotifiedAt != nil })
        badges.evaluate("resolved", when: spots.contains(where: \.isResolved))
        badges.evaluate("shrinking", when: spots.contains { $0.trend == .shrinking || $0.trend == .gone })
    }
}
