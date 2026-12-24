import SwiftUI
import PhotoCore

/// Das „Rezept“ von Wortfang: alles, was die App vom Kern unterscheidet.
/// Foto einer Alltagsszene → Wörter mit Artikel, Satz und Aussprache → tägliche Runde nach Plan (SOLL.md).
enum AppRecipe {
    /// Muss zur Kennung des Proxy-Rezepts passen (`proxy/src/recipes/wortfang.ts`).
    static let appID = "wortfang"

    /// Aufbau-Variante (SOLL Abschnitt 13, docs/VARIANTEN.md): Menü floating · Fortschritt counter · Antworten tiles ·
    /// Titel links · Bezahlseite calm · Analyse rings. Die eigene Fünfer-Leiste steht in `RootView`.
    static let theme: Theme = {
        var theme = Theme(
            // Haupttasten im Kern so schwarz wie in der App; Mohnrot bleibt Schrift- und Zeichenfarbe (`accentInk`).
            accent: Stil.knopf,
            accentSecondary: Stil.knopf,
            onAccent: Stil.aufKnopf,
            fontDesign: .default,
            cornerRadius: Stil.radius,
            scanSymbol: "camera.viewfinder",
            surface: .outlined,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .grouped,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .floating,
                onboardingProgress: .counter,
                onboardingOptions: .tiles,
                onboardingCentered: false,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .rings,
                captureFrame: .none,
                roadmap: .stepper,
                consent: .hairline,
                privacyLine: .belowShutter
            )
        )
        theme.system = .premium
        theme.page = Stil.papier
        theme.accentInk = Stil.akzentText
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Pictolex",
        theme: theme,
        // Gratis: Startpaket, Tagesrunde und 3 Fotos zum Ausprobieren (SOLL V2 nennt 3 Fotos je Tag: Wunsch an den Kern).
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "wortfang.premium.yearly",
            monthlyID: "wortfang.premium.monthly",
            // Kein Wochenabo (Messlatte Nr. 23).
            weeklyID: nil,
            trialDays: 7,
            // Nur Beispielpreise für Bildschirmfotos (SOLL Abschnitt 14); echte Preise stehen in App Store Connect.
            sampleYearlyPrice: 49.99,
            sampleMonthlyPrice: 8.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/wortfang/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/wortfang/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    /// Bezahlseite nach Astra 7-a „Der klare Vertrag“ (Runde 2, Platz 1) im ruhigen Aufbau des Kerns (`calm`):
    /// zuerst der konkrete Nutzen (Kopf und Unterzeile), dann beide Tarife mit ehrlichem Preis (Jahr vorausgewählt),
    /// Tag der ersten Abbuchung, Erinnerung und Kündigen setzt der Kern aus den Angaben bei Apple; was gratis bleibt, steht dabei.
    /// Was der Kern nicht zeigen kann (Nutzen mit fetten Stichworten, „Heute: 0 €“, „Gratis weitermachen“), zeigt die
    /// eigene Seite `VertragView` davor (Ich → Abo und Käufe).
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "text.viewfinder", text: T("paywall.b.text")),
                PaywallBenefit(systemImage: "camera.viewfinder", text: T("paywall.b.photos"), freeValue: "3", premiumValue: "∞"),
                PaywallBenefit(systemImage: "arrow.triangle.2.circlepath", text: T("paywall.b.round"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "books.vertical", text: T("paywall.b.starter"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "nosign", text: T("paywall.b.noads"), freeValue: "✓", premiumValue: "✓")
            ],
            symbol: "text.viewfinder",
            freeNote: T("paywall.free")
        )
    }

    /// Minuten je Tag (Fragebogen, Profil).
    static let minutesKey = "learn.minutes"
    /// Selbsteinschätzung (Fragebogen), wird der KI als Hinweis mitgegeben.
    static let levelKey = "learn.level"
    /// Anlass (Fragebogen), nur auf dem iPhone.
    static let reasonKey = "learn.reason"

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "text.viewfinder", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "target", title: T("q.target.title"), subtitle: T("q.target.sub"),
                kind: .choice(AppSprache.supported.map { OnboardingOption($0, title: Lernsprache.name($0), subtitle: AppSprache.nativeName($0)) })
            ),
            OnboardingQuestion(
                id: "reason", title: T("q.reason.title"),
                kind: .choice([
                    OnboardingOption("travel", title: T("q.reason.travel"), systemImage: "airplane"),
                    OnboardingOption("move", title: T("q.reason.move"), systemImage: "house"),
                    OnboardingOption("partner", title: T("q.reason.partner"), systemImage: "person.2"),
                    OnboardingOption("job", title: T("q.reason.job"), systemImage: "briefcase"),
                    OnboardingOption("fun", title: T("q.reason.fun"), systemImage: "book")
                ])
            ),
            OnboardingQuestion(
                id: "level", title: T("q.level.title"), subtitle: T("q.level.sub"),
                kind: .choice([
                    OnboardingOption("beginner", title: T("q.level.beginner"), systemImage: "1.circle"),
                    OnboardingOption("basics", title: T("q.level.basics"), systemImage: "2.circle"),
                    OnboardingOption("good", title: T("q.level.good"), systemImage: "3.circle")
                ])
            ),
            OnboardingQuestion(
                id: "minutes", title: T("q.minutes.title"), subtitle: T("q.minutes.sub"),
                kind: .choice([5, 10, 15, 20].map { OnboardingOption(String($0), title: T("q.minutes.value", $0), systemImage: "clock") })
            )
        ]
    }

    /// Antworten des Fragebogens übernehmen (nur auf dem iPhone).
    static func apply(_ answers: OnboardingAnswers, defaults: UserDefaults = .standard) {
        if let target = answers["target"], AppSprache.supported.contains(target) {
            defaults.set(target, forKey: Lernsprache.key)
        }
        defaults.set(answers.int("minutes") ?? 10, forKey: minutesKey)
        defaults.set(answers["level"] ?? "beginner", forKey: levelKey)
        defaults.set(answers["reason"] ?? "", forKey: reasonKey)
    }

    /// Kamera und Auswertung. Übertragen werden nur das Foto (verkleinert, vom Kern) und die Angaben in `context`
    /// (Lernsprache, Erklärsprache, Niveau), siehe Datenblatt.
    static func scanConfig() -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("fang.title"),
            tips: [T("fang.tip1"), T("fang.tip2"), T("fang.tip3")],
            analyzingSteps: [T("fang.step1"), T("fang.step2"), T("fang.step3")],
            // Astra P0 Nr. 4: vor dem ersten Hochladen in der Zustimmung des Kerns sagen, was genau übertragen wird.
            consentNote: T("consent.note"),
            // Speisekarten und Fahrpläne haben kleine Schrift: schärfer hochladen (2048 statt 1280 Pixel).
            sendsFineDetail: true,
            autoAnalyzeAfterFirstShot: true,
            context: {
                [
                    "target_language": Lernsprache.code,
                    "native_language": Erklaersprache.code,
                    "level": UserDefaults.standard.string(forKey: levelKey) ?? "beginner"
                ]
            }
        )
    }
}
