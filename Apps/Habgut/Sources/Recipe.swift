import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "inventory"

    /// Tinte auf hellem Papier: Systemschrift, eine Farbe, keine Verläufe. Das Bild der App ist der Grundriss.
    static let theme: Theme = {
        var theme = Theme(
            accent: Tone.line,
            accentSecondary: Tone.line,
            onAccent: Tone.onLine,
            fontDesign: .default,
            cornerRadius: 12,
            scanSymbol: "camera",
            surface: .outlined,
            buttonShape: .rounded,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .classic,
                onboardingProgress: .counter,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .portrait,
                roadmap: .cards,
                consent: .hairline,
                profile: .list
            )
        )
        theme.system = .premium
        theme.page = Tone.page
        return theme
    }()

    /// Neu berechnet bei jedem Sprachwechsel.
    static var config: AppConfig {
        AppConfig(
            id: appID,
            displayName: "Habgut",
            theme: theme,
            freeScans: 5,
            // Kein Wochenabo: Eine Inventarliste pflegt man über Jahre, nicht über Tage.
            subscriptions: SubscriptionConfig(
                yearlyID: "habgut.premium.yearly",
                monthlyID: "habgut.premium.monthly",
                weeklyID: nil,
                trialDays: 7,
                sampleYearlyPrice: 35.99,
                sampleMonthlyPrice: 4.99
            ),
            legal: LegalLinks(
                privacy: URL(string: "https://nielspiter.github.io/Neue-App/habgut/privacy.html")!,
                terms: LegalLinks.appleStandardTerms,
                support: URL(string: "https://nielspiter.github.io/Neue-App/habgut/support.html")
            ),
            minimumAge: nil,
            showsEatingDisorderHelp: false,
            showsMedicalDisclaimer: false,
            texts: KernTexts.own()
        )
    }

    /// Alle Dienste des Kerns in der gewählten Sprache.
    @MainActor
    static func services() -> CoreServices {
        CoreText.apply(language: AppLang.current, overrides: KernTexts.own())
        let demo = Bundle.main.url(forResource: "DemoInventory", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        return CoreServices(config: config, paywall: paywall, demoResult: demo)
    }

    /// Ehrlich: Das Abo bringt genau eines, beliebig viele Raumfotos. Alles andere ist frei und steht als Satz dabei.
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "camera", text: T("paywall.b.scans"), freeValue: "5×", premiumValue: "∞"),
                PaywallBenefit(systemImage: "checklist", text: T("paywall.b.list"), freeValue: "5×", premiumValue: "∞")
            ],
            symbol: "",
            freeNote: T("paywall.free")
        )
    }

    /// - Parameter room: Raum, für den fotografiert wird, sonst nil (die KI schlägt einen vor).
    static func scanConfig(room: Room?) -> ScanFlowConfig {
        let roomName = room?.kind.aiName
        let known = room.map { $0.sortedItems.prefix(20).map(\.name).joined(separator: ", ") } ?? ""
        return ScanFlowConfig(
            title: room?.name ?? T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.other"), hint: T("scan.extra.other.hint")),
                ExtraShot(title: T("scan.extra.label"), hint: T("scan.extra.label.hint"))
            ],
            context: {
                var values: [String: String] = [:]
                if let roomName { values["room"] = roomName }
                if !known.isEmpty { values["known_items"] = String(known.prefix(280)) }
                return values
            },
            capturePrivacyLine: T("scan.privacy")
        )
    }

    /// Begrüßung und eine Frage: welche Räume es gibt. Die Versicherungssumme fragt die App erst dort, wo sie gebraucht wird.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "square.split.2x2", bullets: [])
            ),
            OnboardingQuestion(
                id: "rooms", title: T("q.rooms.title"), subtitle: T("q.rooms.sub"),
                kind: .multiChoice(
                    [RoomKind.living, .kitchen, .bedroom, .kids, .bathroom, .office, .hallway, .basement, .garage].map {
                        OnboardingOption($0.rawValue, title: $0.title)
                    }
                )
            )
        ]
    }
}

/// Versicherungssumme, im Bereich „Versicherung“ eingetragen.
/// Die Wohnfläche bleibt nur für ältere Sicherungen lesbar; Habgut rechnet nicht mehr mit einer Faustregel.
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

    /// Räume, die im Fragebogen gewählt wurden; ohne Wahl Wohnzimmer, Küche, Schlafzimmer.
    static func chosenRooms(_ answers: OnboardingAnswers) -> [RoomKind] {
        let chosen = answers.list("rooms").compactMap(RoomKind.init(rawValue:))
        return chosen.isEmpty ? [.living, .kitchen, .bedroom] : chosen
    }
}
