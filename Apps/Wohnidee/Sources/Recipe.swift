import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "interior"

    /// Helles Aussehen: Weiß und kühles Grau, schwarze Hauptknöpfe, Blau nur für Erledigtes, eigene Schrift (Schibsted Grotesk), feine Linien.
    /// Farben und Maße der app-eigenen Bausteine stehen in `Views/Grundriss.swift`.
    static let theme: Theme = {
        var theme = Theme(
            accent: Grundriss.ink,
            accentSecondary: Grundriss.ink,
            onAccent: Grundriss.onInk,
            fontDesign: .default,
            cornerRadius: 20,
            scanSymbol: "camera.fill",
            surface: .filled,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .semibold,
            layout: LayoutVariants(
                // Klassische Leiste mit vier gleich breiten Feldern. Die Kamera steckt nicht in der Leiste, sondern im Hauptknopf der Seite.
                shell: .classic,
                // Eine einzige Frage: „1 von 1“ wäre Unsinn, ein voller Strich genügt.
                onboardingProgress: .segments,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .straightToScan,
                // Eigene Bezahlseite der App: `EtapioPaywall`.
                paywall: .calm,
                discovery: .calm,
                captureFrame: .none,
                roadmap: .stepper,
                profile: .card
            )
        )
        theme.typeface = Theme.Typeface(regular: Grundriss.regularFont, strong: Grundriss.strongFont)
        return theme
    }()

    /// Für Kamera, Zustimmung und Auswertung: Dort liegen die Knöpfe teils auf Schwarz, darum das Blau der App.
    static let cameraTheme: Theme = {
        var copy = AppRecipe.theme
        copy.accent = Grundriss.done
        copy.accentSecondary = Grundriss.done
        copy.onAccent = Grundriss.onDone
        return copy
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Etapio",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "wohnidee.premium.yearly",
            monthlyID: "wohnidee.premium.monthly",
            // Bewusst kein Wochenabo (Messlatte A4, Soll X2).
            trialDays: 7,
            // Nur für die Vorschau ohne App Store; der echte Preis kommt immer von Apple.
            sampleMonthlyPrice: 5.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/wohnidee/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/wohnidee/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        texts: CoreWording.texts(for: AppLanguage.current)
    )

    /// Was es nur mit Abo gibt; steht so auf der Bezahlseite.
    static var benefits: [String] { [T("paywall.b.style"), T("paywall.b.outside"), T("paywall.b.photo")] }

    /// Grundangaben für den Kern; gezeigt wird die eigene Seite `EtapioPaywall`.
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: benefits.map { PaywallBenefit(systemImage: "checkmark", text: $0) },
            symbol: "",
            freeNote: T("paywall.free")
        )
    }

    /// Was mit dem Foto zur Auswertung geht. Muss zum Datenblatt im Profil und zur Datenschutzseite passen.
    static func scanContext(_ request: ScanRequest, housing: String?) -> [String: String] {
        var values: [String: String] = ["tool": request.tool.rawValue, "budget": String(request.budget)]
        if request.styleFromPhoto {
            values["style_source"] = "photo"
        } else if let style = request.style {
            values["style"] = style.rawValue
        }
        let item = request.swapItem.trimmingCharacters(in: .whitespacesAndNewlines)
        if request.tool == .swap, !item.isEmpty { values["swap_item"] = String(item.prefix(80)) }
        if let kind = request.kind, request.tool.asksRoomKind { values["room"] = kind }
        let typed = request.wish.trimmingCharacters(in: .whitespacesAndNewlines)
        let wish = Keep.wish(request.keeps, typed)
        if !wish.isEmpty { values["wish"] = String(wish.prefix(200)) }
        if housing == "rent" { values["housing"] = "rent" }
        return values
    }

    /// Kamera-Ablauf für das, was vorher gewählt wurde.
    static func scanConfig(_ request: ScanRequest) -> ScanFlowConfig {
        ScanFlowConfig(
            title: request.tool.title,
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3")],
            // Mit Vorbild: erst der eigene Raum, dann das Vorbild (auch aus der Mediathek); nicht schon nach dem ersten Foto auswerten.
            extraShots: request.styleFromPhoto
                ? [ExtraShot(title: T("scan.extra.inspo"), hint: T("scan.extra.inspo.hint"))]
                : [ExtraShot(title: T("scan.extra.other"), hint: T("scan.extra.other.hint"))],
            autoAnalyzeAfterFirstShot: !request.styleFromPhoto,
            context: { scanContext(request, housing: OnboardingStore.load()["housing"]) },
            capturePrivacyLine: T("scan.privacy")
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_idea", title: T("badge.first_idea"), detail: T("badge.first_idea.d"), systemImage: "photo"),
        Badge(id: "first_step", title: T("badge.first_step"), detail: T("badge.first_step.d"), systemImage: "checkmark.circle.fill"),
        Badge(id: "three_rooms", title: T("badge.three_rooms"), detail: T("badge.three_rooms.d"), systemImage: "square.grid.2x2.fill"),
        Badge(id: "finished", title: T("badge.finished"), detail: T("badge.finished.d"), systemImage: "house.fill")
    ]

    /// Eine Frage, dann sofort das erste Foto. Die Begrüßung davor ist `EinstiegView`.
    static var questions: [OnboardingQuestion] {
        [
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
        // Ein von Hand angelegter Raum hat keinen Vorschlag.
        badges.evaluate("first_idea", when: rooms.contains { !($0.proposal?.styleTitle.isEmpty ?? true) })
        badges.evaluate("first_step", when: rooms.contains { !$0.done.isEmpty })
        badges.evaluate("three_rooms", when: rooms.count >= 3)
        badges.evaluate("finished", when: rooms.contains(where: \.isFinished))
    }
}
