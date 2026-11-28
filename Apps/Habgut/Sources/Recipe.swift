import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "inventory"

    /// Tintenblau und Messing auf reinem Weiß, feine Ränder: wirkt wie ein ordentliches Hausbuch.
    static let theme = Theme(
        accent: Color(hex: 0x2B4C7E),
        accentSecondary: Color(hex: 0xB8893B),
        onAccent: .white,
        fontDesign: .rounded,
        cornerRadius: 14,
        scanSymbol: "camera.viewfinder",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .heavy,
        layout: LayoutVariants(
            shell: .classic,
            onboardingProgress: .bar,
            onboardingOptions: .rows,
            onboardingCentered: true,
            entry: .planThenMain,
            paywall: .timeline,
            discovery: .checklist,
            captureFrame: .portrait,
            roadmap: .cards
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Habgut",
        theme: theme,
        freeScans: 5,
        // Kein Wochenabo: Eine Inventarliste pflegt man über Jahre, nicht über Tage.
        subscriptions: SubscriptionConfig(
            yearlyID: "habgut.premium.yearly",
            monthlyID: "habgut.premium.monthly",
            weeklyID: nil,
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/habgut/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/habgut/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    /// Ehrlich: Ohne Abo bleibt alles außer weiteren Foto-Erfassungen frei, auch jeder Export.
    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "camera.viewfinder", text: T("paywall.b.scans"), freeValue: "5×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "square.and.pencil", text: T("paywall.b.manual"), freeValue: "✓"),
            PaywallBenefit(systemImage: "doc.richtext", text: T("paywall.b.export"), freeValue: "✓"),
            PaywallBenefit(systemImage: "shield.lefthalf.filled", text: T("paywall.b.check"), freeValue: "✓"),
            PaywallBenefit(systemImage: "lock.fill", text: T("paywall.b.local"), freeValue: "✓")
        ],
        symbol: "house.lodge.fill"
    )

    /// - Parameter room: Raum, für den fotografiert wird, sonst nil (die KI schlägt einen vor).
    static func scanConfig(room: Room?) -> ScanFlowConfig {
        let roomName = room?.kind.aiName
        let known = room.map { $0.sortedItems.prefix(20).map(\.name).joined(separator: ", ") } ?? ""
        return ScanFlowConfig(
            title: room.map { T("scan.title.room", $0.name) } ?? T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.other"), hint: T("scan.extra.other.hint")),
                ExtraShot(title: T("scan.extra.label"), hint: T("scan.extra.label.hint"))
            ],
            context: {
                var values = AppRecipe.context(answers: OnboardingStore.load())
                if let roomName { values["room"] = roomName }
                if !known.isEmpty { values["known_items"] = String(known.prefix(280)) }
                return values
            }
        )
    }

    /// Was die KI wissen soll: nichts Persönliches, nur der Raum und was dort schon steht.
    static func context(answers: OnboardingAnswers) -> [String: String] { [:] }

    static let badges: [Badge] = [
        Badge(id: "first_room", title: T("badge.first_room"), detail: T("badge.first_room.d"), systemImage: "camera.viewfinder"),
        Badge(id: "ten_items", title: T("badge.ten_items"), detail: T("badge.ten_items.d"), systemImage: "list.number"),
        Badge(id: "first_receipt", title: T("badge.first_receipt"), detail: T("badge.first_receipt.d"), systemImage: "doc.text.fill"),
        Badge(id: "three_rooms", title: T("badge.three_rooms"), detail: T("badge.three_rooms.d"), systemImage: "house.fill"),
        Badge(id: "checked", title: T("badge.checked"), detail: T("badge.checked.d"), systemImage: "checkmark.shield.fill"),
        Badge(id: "exported", title: T("badge.exported"), detail: T("badge.exported.d"), systemImage: "square.and.arrow.up.fill"),
        Badge(id: "valuables", title: T("badge.valuables"), detail: T("badge.valuables.d"), systemImage: "diamond.fill"),
        Badge(id: "half_receipts", title: T("badge.half_receipts"), detail: T("badge.half_receipts.d"), systemImage: "rosette")
    ]

    /// Begrüßung und drei kurze Fragen; jede Antwort wird benutzt (Räume, Versicherungs-Check).
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "house.lodge.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "rooms", title: T("q.rooms.title"), subtitle: T("q.rooms.sub"),
                kind: .multiChoice(
                    [RoomKind.living, .kitchen, .bedroom, .kids, .bathroom, .office, .hallway, .basement, .garage].map {
                        OnboardingOption($0.rawValue, title: $0.title, systemImage: $0.symbol)
                    }
                )
            ),
            OnboardingQuestion(
                id: "area", title: T("q.area.title"), subtitle: T("q.area.sub"),
                kind: .number(unit: "m²", range: 15...400, step: 5, defaultValue: { _ in 70 })
            ),
            OnboardingQuestion(
                id: "insured", title: T("q.insured.title"), subtitle: T("q.insured.sub"),
                kind: .number(unit: "€", range: 0...400_000, step: 2_500, defaultValue: { answers in
                    let area = answers.double("area") ?? 70
                    return (area * InsuranceCheck.flatRatePerSqm / 2_500).rounded() * 2_500
                })
            )
        ]
    }
}

/// Wohnfläche und Versicherungssumme: aus dem Fragebogen übernommen, im Bereich "Versicherung" änderbar.
enum Household {
    static let areaKey = "habgut.area"
    static let insuredKey = "habgut.insured"

    static var area: Double {
        get { UserDefaults.standard.double(forKey: areaKey) }
        set { UserDefaults.standard.set(newValue, forKey: areaKey) }
    }

    static var insured: Double {
        get { UserDefaults.standard.double(forKey: insuredKey) }
        set { UserDefaults.standard.set(newValue, forKey: insuredKey) }
    }

    static func adopt(_ answers: OnboardingAnswers) {
        if let area = answers.double("area") { self.area = area }
        if let insured = answers.double("insured") { self.insured = insured }
    }

    /// Räume, die im Fragebogen gewählt wurden; ohne Wahl Wohnzimmer, Küche, Schlafzimmer.
    static func chosenRooms(_ answers: OnboardingAnswers) -> [RoomKind] {
        let chosen = answers.list("rooms").compactMap(RoomKind.init(rawValue:))
        return chosen.isEmpty ? [.living, .kitchen, .bedroom] : chosen
    }
}

/// Abzeichen auswerten.
@MainActor
enum Achievements {
    static func evaluate(rooms: [Room], badges: BadgeStore) {
        let items = rooms.flatMap(\.items)
        let totals = Totals(items: items)
        badges.evaluate("first_room", when: rooms.contains { !$0.items.isEmpty })
        badges.evaluate("ten_items", when: items.count >= 10)
        badges.evaluate("first_receipt", when: totals.receiptCount >= 1)
        badges.evaluate("three_rooms", when: rooms.filter { !$0.items.isEmpty }.count >= 3)
        badges.evaluate("valuables", when: items.contains { $0.isValuable && $0.hasReceipt })
        badges.evaluate("half_receipts", when: totals.itemCount >= 6 && totals.receiptShare >= 0.5)
    }
}
