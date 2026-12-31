import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "letter"

    static let theme: Theme = {
        var theme = baseTheme
        theme.typeface = Theme.Typeface(regular: PostFont.regular, strong: PostFont.bold)
        theme.page = Palette.surface
        return theme
    }()

    private static let baseTheme = Theme(
        // Hauptknöpfe überall in dunkler Tinte, auch auf den Seiten des Kerns.
        accent: Palette.button,
        accentSecondary: Palette.button,
        onAccent: Palette.onInk,
        fontDesign: .default,
        cornerRadius: 12,
        scanSymbol: "camera.fill",
        surface: .outlined,
        buttonShape: .capsule,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .quiet,
            entry: .straightToScan,
            paywall: .calm,
            discovery: .calm,
            captureFrame: .portrait,
            roadmap: .timeline,
            consent: .rows,
            profile: .list
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "Briefklar",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "briefklar.premium.yearly",
            monthlyID: "briefklar.premium.monthly",
            // Bewusst kein Wochenabo (Messlatte A4, Soll F5).
            trialDays: 7,
            sampleYearlyPrice: 34.99,
            sampleMonthlyPrice: 5.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/briefklar/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/briefklar/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        texts: coreTexts,
        // Fristen und Warnungen nie aus einer alten Antwort: Jede Auswertung fragt neu.
        reusesAnswers: false
    )

    /// Eigener Wortlaut für Texte des Kerns, in der gewählten Sprache.
    static var coreTexts: [String: String] { ["settings.delete.message": T("settings.delete.message")] }

    /// Texte für den Kern; gezeigt wird die eigene Seite `BriefPaywall`.
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [],
            symbol: "",
            freeNote: T("paywall.free")
        )
    }

    /// Zeilen mit diesen Wörtern überdeckt die App vor dem Senden (klein geschrieben, wie sie auf Briefen aus DE, AT und CH stehen).
    /// Keine Wörter für Adressen: „bis 14.12. zu richten an folgende Anschrift:“ wäre samt Frist schwarz. Adressen verdeckt der Nutzer selbst.
    static let redactedWords: [String] = [
        "geburtsdatum", "geb.", "geb am", "geboren am", "date of birth", "date de naissance", "data di nascita",
        "versichertennummer", "versicherten-nr", "versichertennr", "versicherten nr", "versicherungsnummer", "versicherungs-nr",
        "versicherungsnr", "versicherungs nr", "vers.-nr", "vers.nr", "vers. nr", "vers-nr", "sozialversicherungsnummer", "sozialversicherungsnr", "sozialversicherungs-nr",
        "rentenversicherungsnummer",
        "rentenversicherungsnr", "rentenversicherungs-nr", "rv-nummer", "rv-nr", "vsnr", "kv-nr", "kvnr", "kv-nummer", "krankenversichertennummer", "krankenversicherungsnummer",
        "sv-nr", "svnr", "sv-nummer", "sv nr", "ahv-nr", "ahv-nummer", "ahv nr", "ahvn13", "ahv-versichertennummer", "numéro avs", "numero avs",
        "versicherungs-nummer", "versicherten-nummer", "sv nummer", "kv nr", "kv nummer", "rv nr", "nr. ahv", "nr ahv", "n° avs", "no avs", "no. avs", "n. avs",
        // Mit Leerzeichen davor: sonst träfe es auch „signé le“ und „mandato il“.
        " né le", " née le", "né(e) le", " nato il", " nata il", "social security"
    ]

    /// Beispiel-Ergebnis nur für die automatischen Bildschirmfotos. Ohne Adresse des Dienstes gibt es sonst eine ehrliche Meldung,
    /// nie den Beispielbrief als Ergebnis des eigenen Fotos.
    static func demoResult(defaults: UserDefaults = .standard) -> Data? {
        let isShot = ["shotScan", "shotRedact", "shotCameraPreview"].contains { defaults.bool(forKey: $0) }
        guard isShot else { return nil }
        #if DEBUG
        if defaults.bool(forKey: "shotNoLetter") { return noLetter(BriefklarApp.demoData()) }
        #endif
        return BriefklarApp.demoData()
    }

    /// Dieselbe Antwort, aber ohne erkannten Brief (`-shotNoLetter YES`).
    static func noLetter(_ data: Data?) -> Data? {
        guard let data, var analysis = try? JSONDecoder().decode(LetterAnalysis.self, from: data) else { return data }
        analysis.isLetter = false
        analysis.note = ""
        return try? JSONEncoder().encode(analysis)
    }

    @MainActor static func makeCore(defaults: UserDefaults = .standard, config: AppConfig = AppRecipe.config) -> CoreServices {
        CoreServices(config: config, paywall: paywall, demoResult: demoResult(defaults: defaults))
    }

    /// Kann ein Foto gerade erklärt werden? Sonst öffnet sich die Kamera gar nicht erst.
    @MainActor static func canExplain(_ core: CoreServices) -> Bool { core.config.proxy.isConfigured || core.analysis.isDemo }

    static func scanConfig(onPDF: @escaping () -> Void) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4"), T("scan.step.5")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.page2"), hint: T("scan.extra.page2.hint")),
                ExtraShot(title: T("scan.extra.page3"), hint: T("scan.extra.page3.hint")),
                ExtraShot(title: T("scan.extra.page4"), hint: T("scan.extra.page4.hint"))
            ],
            alternateEntries: [AlternateEntry(title: T("pdf.open"), action: onPDF)],
            // Schärfere Fotos (sendsFineDetail) erst nach der Modellentscheidung des Inhabers (Mehrkosten).
            // Nur Felder schwärzen, die Briefklar nicht braucht. Aktenzeichen, Kundennummer und IBAN bleiben lesbar,
            // weil Antwortschreiben und Betrugs-Prüfung sie brauchen; weitere Balken zieht der Nutzer selbst.
            redaction: RedactionConfig(
                keywords: redactedWords,
                searchedTopShare: 1,
                hint: T("redact.own.hint")
            ),
            context: {
                ["country": Letters.country, "today": Letters.dayString(.now), "explain_language": Letters.explainLanguage]
            }
        )
    }

    static var badges: [Badge] { [
        Badge(id: "first_letter", title: T("badge.first_letter"), detail: T("badge.first_letter.d"), systemImage: "envelope.open.fill"),
        Badge(id: "first_closed", title: T("badge.first_closed"), detail: T("badge.first_closed.d"), systemImage: "checkmark.seal.fill"),
        Badge(id: "on_time_5", title: T("badge.on_time_5"), detail: T("badge.on_time_5.d"), systemImage: "clock.badge.checkmark.fill"),
        Badge(id: "inbox_zero", title: T("badge.inbox_zero"), detail: T("badge.inbox_zero.d"), systemImage: "tray.fill"),
        Badge(id: "letters_10", title: T("badge.letters_10"), detail: T("badge.letters_10.d"), systemImage: "folder.fill"),
        Badge(id: "replied", title: T("badge.replied"), detail: T("badge.replied.d"), systemImage: "paperplane.fill")
    ] }
}

/// Abzeichen für gut erledigte Post.
@MainActor
enum Achievements {
    static func evaluate(cases: [LetterCase], badges: BadgeStore) {
        let closed = cases.filter(\.isClosed)
        let onTime = closed.filter { item in
            guard let deadline = item.deadline, let closedAt = item.closedAt else { return false }
            return Letters.daysLeft(until: deadline, now: closedAt) >= 0
        }
        badges.evaluate("first_letter", when: !cases.isEmpty)
        badges.evaluate("first_closed", when: !closed.isEmpty)
        badges.evaluate("on_time_5", when: onTime.count >= 5)
        badges.evaluate("inbox_zero", when: cases.count >= 3 && closed.count == cases.count)
        badges.evaluate("letters_10", when: cases.count >= 10)
    }
}
