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
            accent: Stil.akzent,
            // Prägeband: Blau als einzige Akzentfarbe im Kern, 3-pt-Ecken, Rand statt Schatten, keine Verläufe.
            accentSecondary: Stil.akzent,
            onAccent: Stil.aufAkzent,
            fontDesign: .default,
            cornerRadius: Stil.radius,
            scanSymbol: "camera.viewfinder",
            surface: .outlined,
            buttonShape: .rounded,
            buttonFill: .solid,
            backdrop: .grouped,
            headingWeight: .bold,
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
                consent: .rows,
                privacyLine: .belowShutter
            )
        )
        theme.system = .premium
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Wortfang",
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

    /// Bezahlseite „Beleg mit Abbuchungstag“ (Entwurf Bezahlseite V2, Platz 1) mit dem ruhigen Aufbau des Kerns (`calm`):
    /// zuerst, was gratis bleibt; dann, was „Voll“ dazu bringt; beide Preise (Jahr vorausgewählt); Tag der Abbuchung,
    /// Erinnerung und Kündigen-Hinweis setzt der Kern aus den Angaben bei Apple. Nichts wird versprochen, was es nicht gibt.
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "camera.viewfinder", text: T("paywall.b.photos"), freeValue: "3", premiumValue: "∞"),
                PaywallBenefit(systemImage: "text.viewfinder", text: T("paywall.b.text")),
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
    /// (Lernsprache, Sprache der App, Niveau), siehe Datenblatt.
    static func scanConfig() -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("fang.title"),
            tips: [T("fang.tip1"), T("fang.tip2"), T("fang.tip3")],
            analyzingSteps: [T("fang.step1"), T("fang.step2"), T("fang.step3")],
            autoAnalyzeAfterFirstShot: true,
            context: {
                [
                    "target_language": Lernsprache.code,
                    "native_language": AppSprache.code,
                    "level": UserDefaults.standard.string(forKey: levelKey) ?? "beginner"
                ]
            }
        )
    }
}
