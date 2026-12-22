import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "zeilenweise"
    static let freePages = 3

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
            oneTime: OneTimeOffers(packID: "zeilenweise.pages100", packScans: 100, listedFirst: false),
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

    /// Neu berechnet, wenn die Sprache der App wechselt.
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "text.viewfinder", text: T("paywall.b.pages", MonthlyPages.limit)),
                PaywallBenefit(systemImage: "text.alignleft", text: T("paywall.b.lines")),
                PaywallBenefit(systemImage: "questionmark.square.dashed", text: T("paywall.b.words")),
                PaywallBenefit(systemImage: "person.text.rectangle", text: T("paywall.b.people")),
                PaywallBenefit(systemImage: "book.closed", text: T("paywall.b.dictionary"))
            ],
            symbol: "text.viewfinder",
            freeNote: T("paywall.free", freePages)
        )
    }

    static func scanConfig() -> ScanFlowConfig {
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
            context: { ["target_language": TargetLanguage.current] },
            capturePrivacyLine: T("scan.privacy")
        )
    }

    static var badges: [Badge] {
        [
            Badge(id: "first_page", title: T("badge.first_page"), detail: T("badge.first_page.d"), systemImage: "text.viewfinder"),
            Badge(id: "pages_10", title: T("badge.pages_10"), detail: T("badge.pages_10.d"), systemImage: "books.vertical"),
            Badge(id: "word_decided", title: T("badge.word_decided"), detail: T("badge.word_decided.d"), systemImage: "checkmark.square"),
            Badge(id: "family_3", title: T("badge.family_3"), detail: T("badge.family_3.d"), systemImage: "person.3")
        ]
    }

    /// Kurz: Beispiel zeigen, Zielsprache wählen, dann sofort die erste Seite fotografieren.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .showcase(imageName: "demo-feldpost.jpg", lines: [
                    ShowcaseLine(T("q.welcome.l1"), detail: T("q.welcome.l1.detail"), systemImage: "text.alignleft"),
                    ShowcaseLine(T("q.welcome.l2"), detail: T("q.welcome.l2.detail"), systemImage: "questionmark.square.dashed")
                ], footnote: T("q.welcome.foot", freePages))
            ),
            OnboardingQuestion(
                id: "target", title: T("q.target.title"), subtitle: T("q.target.sub"),
                kind: .choice(AppLang.codes.map { code in
                    OnboardingOption(code, title: AppLang.name(code), subtitle: code == "de" ? T("lang.de.modern") : nil)
                })
            )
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
