import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "inventory"

    /// Weiße Seite, ein Blau, Systemschrift, keine Karten. Das Bild der App ist das Modell der Wohnung.
    static let theme: Theme = {
        var theme = Theme(
            accent: Tone.line,
            accentSecondary: Tone.line,
            onAccent: Tone.onLine,
            fontDesign: .default,
            cornerRadius: 12,
            scanSymbol: "camera",
            surface: .outlined,
            buttonShape: .capsule,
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
        return CoreServices(config: config, paywall: paywall, demoResult: sampleResult())
    }

    /// Beispiel-Ergebnis nur für automatische Bildschirmfotos (`-shotScan YES`). Sonst gibt es keins: Ist der Dienst nicht eingerichtet,
    /// sagt die App das, statt eine fremde Liste als Ergebnis des eigenen Fotos zu zeigen. `-shotNoService YES` fotografiert diese Meldung.
    static func sampleResult(_ defaults: UserDefaults = .standard) -> Data? {
        guard defaults.bool(forKey: "shotScan"), !defaults.bool(forKey: "shotNoService") else { return nil }
        return DemoInventory.data()
    }

    /// Beispiel für die Bezahlseite: Anzahl und Neuwert aus der mitgelieferten Beispiel-Auswertung, also nie frei erfunden.
    static let example: (count: Int, range: ValueRange)? = {
        guard let demo = DemoInventory.raw() else { return nil }
        return (count: demo.items.count, range: demo.items.reduce(ValueRange.zero) { $0 + $1.range })
    }()

    /// Ehrlich: Das Abo bringt genau eines, beliebig viele Raumfotos. Alles andere ist frei und steht als Satz dabei.
    /// Gezeigt wird die eigene Seite `HabgutPaywall`; der Kern braucht den Inhalt trotzdem.
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [PaywallBenefit(systemImage: "camera", text: T("paywall.sub"), freeValue: "5×", premiumValue: "∞")],
            symbol: "",
            freeNote: T("paywall.free")
        )
    }

    /// Was in diesem Raum schon erfasst ist: kurze Namen, die wertvollsten zuerst. Nur ganze Namen, der Dienst nimmt höchstens 280 Zeichen.
    static func knownItems(_ items: [Item]) -> String {
        var names: [String] = []
        for item in items where !item.name.trimmingCharacters(in: .whitespaces).isEmpty {
            let name = item.shortName
            guard names.count < 20, !names.contains(name) else { continue }
            if (names + [name]).joined(separator: ", ").utf16.count > 280 { continue }
            names.append(name)
        }
        return names.joined(separator: ", ")
    }

    /// - Parameter room: Raum, für den fotografiert wird, sonst nil (die KI schlägt einen vor).
    static func scanConfig(room: Room?) -> ScanFlowConfig {
        let roomName = room?.kind.aiName
        let known = knownItems(room?.sortedItems ?? [])
        return ScanFlowConfig(
            title: room?.name ?? T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.4"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.other"), hint: T("scan.extra.other.hint")),
                ExtraShot(title: T("scan.extra.label"), hint: T("scan.extra.label.hint"))
            ],
            // Ein Foto genügt: Die Auswertung startet sofort. Raumseite und Typenschild kommen über „Weitere Fotos“ dazu (Tipp 4).
            // Ein misslungenes Foto kostet nichts: zu dunkel oder unscharf fällt schon auf dem iPhone auf, eine leere Liste zählt nicht.
            autoAnalyzeAfterFirstShot: true,
            context: {
                var values: [String: String] = [:]
                if let roomName { values["room"] = roomName }
                if !known.isEmpty { values["known_items"] = known }
                return values
            },
            capturePrivacyLine: T("scan.privacy")
        )
    }

    /// Nach der Begrüßung (`WelcomeView`) genau eine Frage: welche Räume es gibt. Die Versicherungssumme fragt die App erst dort, wo sie gebraucht wird.
    static var questions: [OnboardingQuestion] { [roomsQuestion] }

    /// Räume zur Wahl, in dieser Reihenfolge.
    static let roomChoices: [RoomKind] = [.living, .kitchen, .bedroom, .kids, .bathroom, .office, .hallway, .basement, .garage]

    static var roomsQuestion: OnboardingQuestion {
        OnboardingQuestion(
            id: "rooms", title: T("q.rooms.title"), subtitle: T("q.rooms.sub"),
            kind: .multiChoice(roomChoices.map { OnboardingOption($0.rawValue, title: $0.title) }),
            // Ohne Wahl geht es mit einem Antippen weiter: Wohnzimmer, Küche, Schlafzimmer (`Household.chosenRooms`).
            isSkippable: true
        )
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
