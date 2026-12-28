import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "zeilenweise"
    static let freePages = 3
    static let packPages = 100
    /// Nur für Bildschirmfotos ohne Antwort von Apple; echte Preise kommen aus dem App Store.
    static let samplePackPrice = 9.99

    /// Aufbau-Variante aus APP.md (quiet · counter · rows · straightToScan · calm · beam · none · timeline ·
    /// outlined · capsule/solid · plain · semibold). Farben aus dem Grundstil „UV-Licht“ (Style.swift, Runde 2).
    static let theme: Theme = {
        var theme = Theme.premium(
            accent: Ink.accent,
            scanSymbol: "text.viewfinder",
            layout: LayoutVariants(
                shell: .quiet,
                onboardingProgress: .counter,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .straightToScan,
                paywall: .calm,
                discovery: .beam,
                captureFrame: .none,
                roadmap: .timeline,
                privacyLine: .belowShutter,
                profile: .card
            )
        )
        theme.accentSecondary = Ink.text
        theme.surface = .outlined
        theme.buttonShape = .capsule
        theme.buttonFill = .solid
        theme.backdrop = .plain
        theme.headingWeight = .semibold
        return theme
    }()

    /// Neu berechnet, wenn die Sprache der App wechselt (auch die Texte des Kerns folgen dann sofort).
    static var config: AppConfig { AppConfig(
        id: appID,
        displayName: "ManuLinea",
        theme: theme,
        freeScans: freePages,
        subscriptions: SubscriptionConfig(
            yearlyID: "zeilenweise.premium.yearly",
            monthlyID: "zeilenweise.premium.monthly",
            // Kein Wochenabo (Messlatte Nr. 23, SOLL.md 8).
            trialDays: 7,
            // Seiten-Paket für Erben, die nur einmal eine Kiste Briefe lesen (SOLL.md 11).
            oneTime: OneTimeOffers(packID: "zeilenweise.pages100", packScans: packPages, listedFirst: false),
            sampleYearlyPrice: 39.99,
            sampleMonthlyPrice: 6.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/zeilenweise/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/zeilenweise/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false,
        texts: CoreWording.texts(for: AppLang.effective)
    ) }

    /// Inhalt für die Bezahlseite des Kerns. Gezeigt wird die eigene (`ManuPaywall`); diese hier erscheint nur, falls der Kern im
    /// Foto-Ablauf selbst eine öffnen muss.
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "text.viewfinder", text: T("paywall.b.pages", MonthlyPages.limit)),
                PaywallBenefit(systemImage: "text.alignleft", text: T("paywall.b.lines")),
                PaywallBenefit(systemImage: "questionmark.square.dashed", text: T("paywall.b.words"))
            ],
            symbol: "signature",
            freeNote: T("paywall.free", freePages)
        )
    }

    /// `onPDF`: Eingang „PDF aus Dateien“ unten an der Kamera, auch wenn die Kamera nicht erlaubt ist.
    static func scanConfig(onPDF: (() -> Void)? = nil) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.page2"), hint: T("scan.extra.hint")),
                ExtraShot(title: T("scan.extra.page3"), hint: T("scan.extra.hint")),
                ExtraShot(title: T("scan.extra.page4"), hint: T("scan.extra.hint"))
            ],
            // Alte Tinte ist oft blass: die Prüfung „zu dunkel/unscharf“ bleibt an, damit schlechte Fotos nichts kosten.
            checksPhotoQuality: true,
            consentNote: T("consent.note"),
            // Feine Handschrift braucht schärfere Fotos (Kosten je Seite: Hürde H4, SOLL.md 13).
            sendsFineDetail: true,
            alternateEntry: onPDF.map { open in AlternateEntry(title: T("scan.pdf"), action: open) },
            context: { ["target_language": TargetLanguage.current] },
            capturePrivacyLine: T("scan.privacy"),
            // Flach über dem Tisch kennt das iPhone seine Lage nicht: von Hand drehen, bevor die Seite eine Lesung kostet.
            offersRotation: true
        )
    }

    /// Kostet diese Lesung eine Seite? Nur, wenn wirklich etwas gelesen wurde.
    static func counts(_ output: HandwritingReading, isDemo: Bool) -> Bool { output.isUsable && !isDemo }

    /// Hinweis statt eines Ergebnisses: Schrift, die niemand lesen konnte, ist etwas anderes als keine Schrift.
    static func rejection(of output: HandwritingReading) -> ScanRejection? {
        if output.isUsable { return nil }
        if output.isUnreadable { return ScanRejection(title: T("result.unreadable.title"), tip: T("result.unreadable.tip")) }
        return ScanRejection(title: T("result.none.title"), tip: output.note.isEmpty ? T("result.none.tip") : output.note)
    }

    static var badges: [Badge] {
        [
            Badge(id: "first_page", title: T("badge.first_page"), detail: T("badge.first_page.d"), systemImage: "text.viewfinder"),
            Badge(id: "pages_10", title: T("badge.pages_10"), detail: T("badge.pages_10.d"), systemImage: "books.vertical"),
            Badge(id: "word_decided", title: T("badge.word_decided"), detail: T("badge.word_decided.d"), systemImage: "checkmark.square"),
            Badge(id: "family_3", title: T("badge.family_3"), detail: T("badge.family_3.d"), systemImage: "person.3")
        ]
    }
}

/// Sprache der Übersetzung („Übersetzen in“), getrennt von der Sprache der App.
enum TargetLanguage {
    static let key = "zeilenweise.target"

    static var current: String {
        if let own = UserDefaults.standard.string(forKey: key), AppLang.codes.contains(own) { return own }
        if let answer = OnboardingStore.load()["target"], AppLang.codes.contains(answer) { return answer }
        return AppLang.effective
    }

    static func choose(_ code: String) {
        guard AppLang.codes.contains(code) else { return }
        UserDefaults.standard.set(code, forKey: key)
    }
}

/// Abzeichen für gelesene Seiten und Familienforschung.
@MainActor
enum Achievements {
    static func evaluate(documents: [SavedDocument], decidedWord: Bool = false, badges: BadgeStore) {
        let people = Set(documents.map(\.person).filter { !$0.isEmpty })
        badges.evaluate("first_page", when: !documents.isEmpty)
        badges.evaluate("pages_10", when: documents.reduce(0) { $0 + max(1, $1.pagesData.count) } >= 10)
        badges.evaluate("family_3", when: people.count >= 3)
        if decidedWord { badges.evaluate("word_decided", when: true) }
    }
}
