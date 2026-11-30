import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "letter"

    static let theme = Theme(
        // Stempelviolett wie auf Amtsbriefen: eigener Charakter statt Standard-Blau (hell und dunkel lesbar).
        accent: Color(UIColor { $0.userInterfaceStyle == .dark
            ? UIColor(red: 0.663, green: 0.604, blue: 0.937, alpha: 1)
            : UIColor(red: 0.290, green: 0.231, blue: 0.561, alpha: 1) }),
        accentSecondary: Color(hex: 0x0F9F8F),
        onAccent: .white,
        fontDesign: .default,
        cornerRadius: 12,
        scanSymbol: "doc.text.viewfinder",
        surface: .outlined,
        buttonShape: .block,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .dock,
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .straightToScan,
            paywall: .timeline,
            discovery: .checklist,
            captureFrame: .portrait,
            roadmap: .stepper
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
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/briefklar/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/briefklar/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "doc.text.magnifyingglass", text: T("paywall.b.letters"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "calendar.badge.clock", text: T("paywall.b.deadlines"), freeValue: "✓"),
            PaywallBenefit(systemImage: "square.and.pencil", text: T("paywall.b.reply"), freeValue: "✓"),
            PaywallBenefit(systemImage: "globe", text: T("paywall.b.language"), freeValue: "✓"),
            PaywallBenefit(systemImage: "lock.iphone", text: T("paywall.b.private"), freeValue: "✓")
        ],
        symbol: "envelope.open.fill"
    )

    static func scanConfig() -> ScanFlowConfig {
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
            // Schärfere Fotos (sendsFineDetail) erst nach der Modellentscheidung des Inhabers (Mehrkosten).
            // Nur Felder schwärzen, die Briefklar nicht braucht. Aktenzeichen, Kundennummer und IBAN bleiben lesbar,
            // weil Antwortschreiben und Betrugs-Prüfung sie brauchen; weitere Balken zieht der Nutzer selbst.
            redaction: RedactionConfig(
                keywords: ["geburtsdatum", "geb.", "versichertennummer", "sozialversicherungsnummer", "rentenversicherungsnummer",
                           "date of birth", "social security"],
                searchedTopShare: 1
            ),
            context: {
                var context: [String: String] = ["country": Letters.country, "today": Letters.dayString(.now)]
                let language = OnboardingStore.load()["language"] ?? "app"
                if language != "app" { context["explain_language"] = language }
                return context
            }
        )
    }

    static let badges: [Badge] = [
        Badge(id: "first_letter", title: T("badge.first_letter"), detail: T("badge.first_letter.d"), systemImage: "envelope.open.fill"),
        Badge(id: "first_closed", title: T("badge.first_closed"), detail: T("badge.first_closed.d"), systemImage: "checkmark.seal.fill"),
        Badge(id: "on_time_5", title: T("badge.on_time_5"), detail: T("badge.on_time_5.d"), systemImage: "clock.badge.checkmark.fill"),
        Badge(id: "inbox_zero", title: T("badge.inbox_zero"), detail: T("badge.inbox_zero.d"), systemImage: "tray.fill"),
        Badge(id: "letters_10", title: T("badge.letters_10"), detail: T("badge.letters_10.d"), systemImage: "folder.fill"),
        Badge(id: "replied", title: T("badge.replied"), detail: T("badge.replied.d"), systemImage: "paperplane.fill")
    ]

    /// Kurze Begrüßung: drei Seiten, dann direkt das erste Foto.
    static var questions: [OnboardingQuestion] {
        [
            // Begrüßung mit echtem Beispielbrief (erfunden, siehe beispielbrief.py) und dem, was daraus wird.
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .showcase(imageName: "demo-scan.jpg", lines: [
                    ShowcaseLine(T("q.welcome.l1"), detail: T("q.welcome.l1.detail"), systemImage: "calendar.badge.clock"),
                    ShowcaseLine(T("q.welcome.l2"), detail: T("q.welcome.l2.detail"), systemImage: "text.bubble.fill")
                ], footnote: T("q.welcome.b4"))
            ),
            OnboardingQuestion(
                id: "language", title: T("q.language.title"), subtitle: T("q.language.sub"),
                kind: .choice(Letters.languageOptions.prefix(8).map { option in
                    OnboardingOption(option.id, title: Letters.languageTitle(option.id),
                                     subtitle: option.id == "simple_german" ? T("lang.simple.sub") : nil,
                                     systemImage: option.id == "app" ? "text.bubble.fill" : (option.id == "simple_german" ? "text.badge.checkmark" : "globe"))
                })
            ),
            OnboardingQuestion(
                id: "country", title: T("q.country.title"), subtitle: T("q.country.sub"),
                kind: .choice([
                    OnboardingOption("DE", title: T("country.DE"), systemImage: "mappin.circle.fill"),
                    OnboardingOption("AT", title: T("country.AT"), systemImage: "mappin.circle.fill"),
                    OnboardingOption("CH", title: T("country.CH"), systemImage: "mappin.circle.fill")
                ])
            )
        ]
    }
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
