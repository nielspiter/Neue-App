import SwiftUI
import PhotoCore

/// Entscheidung der App zu einer Rückfrage („nicht selbst entfernen“). Der Vermittler reicht dieses Feld als feststehende Angabe weiter.
final class AskNote {
    static let contextKey = "user_correction"
    var text: String?
}

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "mold"

    /// Weißer Grund ohne Karten, schwarzer Hauptknopf. Himmelblau gehört dem Kringel um den Fleck (`Style.kringel`).
    /// Beide Akzente sind dieselbe Tinte, damit auf den Seiten des Kerns nirgends ein Verlauf entsteht.
    static let theme: Theme = {
        var theme = baseTheme
        theme.page = Style.paper
        return theme
    }()

    private static let baseTheme = Theme(
        accent: Style.ink,
        accentSecondary: Style.ink,
        onAccent: Style.paper,
        fontDesign: .default,
        cornerRadius: 20,
        scanSymbol: "plus",
        surface: .outlined,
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
            paywall: .calm,
            discovery: .calm,
            captureFrame: .none,
            roadmap: .timeline,
            consent: .hairline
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
            trialDays: 7,
            // Dieselben Preise wie im Datenblatt (APP.md); echte Käufer sehen immer die von Apple.
            sampleYearlyPrice: 29.99,
            sampleMonthlyPrice: 5.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/wandklar/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/wandklar/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: true,
        texts: coreTexts
    )

    /// Texte des Kerns, die Murento selbst sagt: passend zu Wänden statt zu beliebigen Fotos.
    static let coreTextKeys = [
        "consent.title", "consent.what.title", "consent.what.lead", "consent.details.text", "settings.delete.message",
        "capture.denied", "capture.unavailable", "capture.loadFailed", "error.offline", "error.rateLimited", "error.server",
        "error.unreadable", "error.paused", "error.notConfigured", "error.consentMissing", "disclaimer.medical", "paywall.unavailable",
        "paywall.calm.free", "consent.fine", "consent.who.lead", "consent.stays.title",
        "consent.stays.lead", "quality.dark.tip", "quality.blurry.tip", "settings.cancel.help", "settings.cancel.helpFree",
        "settings.consent.none", "onboarding.price.free"
    ]

    static var coreTexts: [String: String] {
        Dictionary(uniqueKeysWithValues: coreTextKeys.map { ($0, T("core.\($0)")) })
    }

    /// Ehrlich: Ohne Abo geht alles außer unbegrenzten Einschätzungen neuer Stellen.
    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        benefits: [
            PaywallBenefit(systemImage: "viewfinder", text: T("paywall.b.scans"), freeValue: "3×", premiumValue: "∞")
        ],
        symbol: "viewfinder",
        freeNote: T("paywall.freeNote")
    ) }

    /// - Parameters:
    ///   - spot: Stelle, die erneut fotografiert wird (für den Vergleich), sonst nil.
    ///   - room: beim ersten Start vorher gewählter Raum (nur ohne `spot`); geht wie bei Kontrollfotos als `room` mit.
    ///   - isFollowUp: Foto, um das die Auswertung selbst gebeten hat: Es kostet nichts und führt nie auf die Bezahlseite.
    ///   - note: Entscheidung der App, die bei einer Rückfrage mitgeht.
    ///   - morePhotos: vor dem Auslösen gewählt: Nahaufnahme und Überblick dazu. Sonst wird gleich das erste Foto ausgewertet; ein
    ///     unscharfes fängt die Foto-Prüfung ab, ein unbrauchbares zählt nicht, und ein erbetenes Folgefoto ist frei.
    ///   - onMorePhotos: schaltet um, als sichtbare Zeile unter dem Auslöser. `nil` = keine Zeile.
    static func scanConfig(spot: Spot?, room presetRoom: Room? = nil, isFollowUp: Bool = false, note: AskNote? = nil,
                           morePhotos: Bool = false, onMorePhotos: (() -> Void)? = nil) -> ScanFlowConfig {
        let room = spot?.room ?? presetRoom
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
            // Eine Stelle, deren Foto noch nie ausgewertet wurde, ist keine Nachkontrolle: Ihre erste Einschätzung zählt.
            isFreeOfCharge: isFollowUp || spot?.latestAnalysis != nil,
            // Das letzte Foto der Stelle liegt halb durchscheinend über der Kamera: gleicher Abstand, gleicher Winkel.
            referenceImages: isFollowUp ? [] : (spot?.latest?.photo).flatMap(UIImage.init(data:)).map { [$0] } ?? [],
            autoAnalyzeAfterFirstShot: !morePhotos,
            alternateEntries: onMorePhotos.map { [AlternateEntry(title: morePhotos ? T("scan.single") : T("scan.more"), action: $0)] } ?? [],
            context: {
                var values = AppRecipe.context(answers: OnboardingStore.load())
                if let room { values["room"] = room.aiName }
                if let note = note?.text { values[AskNote.contextKey] = note }
                // Die alte Fläche geht bewusst nicht mit: Sie würde die neue Schätzung in ihre Richtung ziehen.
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
    static var householdKnown: Bool { Rules.householdKnown(OnboardingStore.load()) }

    /// Die Entscheidung zum Selbst-Entfernen mit den Angaben aus dem Profil.
    static func decision(for spot: Spot) -> RemovalDecision? { spot.decision(sensitive: isSensitive, householdKnown: householdKnown) }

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

    /// Nach der Begrüßung (`WelcomePage`) zwei Fragen, dann direkt das erste Foto.
    static var questions: [OnboardingQuestion] {
        [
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
        badges.evaluate("shrinking", when: spots.contains { $0.trend == .shrinking })
    }
}
