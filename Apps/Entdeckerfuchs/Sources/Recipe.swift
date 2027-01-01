import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "kids"

    /// Eine Aktionsfarbe, heller Himmel, runde Schrift. Zweite Farbe gleich der ersten = nirgends ein Verlauf.
    static let theme: Theme = {
        var theme = Theme(
            accent: Color(hex: 0xD9480F),
            accentSecondary: Color(hex: 0xD9480F),
            onAccent: .white,
            fontDesign: .rounded,
            cornerRadius: 28,
            scanSymbol: "camera.fill",
            surface: .filled,
            buttonShape: .rounded,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .heavy,
            layout: LayoutVariants(
                onboardingProgress: .bar,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .planThenMain,
                paywall: .comparison
            )
        )
        // Die Fragen liegen in der Erde unter der Wiese (`FoxQuestions`).
        theme.page = .earth
        theme.accentInk = .foxAccentText
        return theme
    }()

    /// Gratis-Entdeckungen pro Tag (die App zählt selbst, siehe `DailyAllowance`).
    static let freePerDay = 3

    static let aiService = AIService.fromInfoPlist()

    static let subscriptions = SubscriptionConfig(
        yearlyID: "entdeckerfuchs.premium.yearly",
        monthlyID: "entdeckerfuchs.premium.monthly",
        // Bewusst kein Wochenabo (Messlatte A4, Familien zahlen lieber übersichtlich).
        weeklyID: nil,
        trialDays: 7,
        sampleYearlyPrice: 24.99,
        sampleMonthlyPrice: 3.99
    )

    static let legal = LegalLinks(
        privacy: URL(string: "https://nielspiter.github.io/Neue-App/entdeckerfuchs/privacy.html")!,
        terms: LegalLinks.appleStandardTerms,
        support: URL(string: "https://nielspiter.github.io/Neue-App/entdeckerfuchs/support.html")
    )

    /// Wird bei jedem Sprachwechsel neu gebaut, damit auch die Seiten des Kerns in der gewählten Sprache sprechen.
    static var config: AppConfig {
        AppConfig(
            id: appID,
            displayName: "Entdeckerfuchs",
            theme: theme,
            freeScans: freePerDay,
            subscriptions: subscriptions,
            legal: legal,
            minimumAge: nil,
            showsEatingDisorderHelp: false,
            showsMedicalDisclaimer: false,
            aiService: aiService,
            texts: coreTexts,
            // Rat zu Sicherheit nie aus einer alten Antwort: Jede Auswertung fragt neu.
            reusesAnswers: false
        )
    }

    private static var coreTexts: [String: String] {
        var texts = CoreTexts.all(for: AppLang.effective)
        // Im Fragebogen kann ein Kind dabei sein: Preise stehen erst hinter der Elternsperre (Seite „Was es kostet“).
        for key in ["onboarding.price", "onboarding.price.trial", "onboarding.price.free"] { texts[key] = T("q.free") }
        return texts
    }

    /// Nur für den Kern nötig; die App zeigt ihre eigene Bezahlseite (`FamilyPlanView`) hinter der Elternsperre.
    static var paywall: PaywallContent {
        PaywallContent(headline: T("paywall.headline"), subheadline: nil, benefits: [], symbol: "camera.fill")
    }

    static var badges: [Badge] {
        let symbols: [(String, String)] = [
            ("first", "sparkles"), ("five", "hand.raised.fingers.spread.fill"), ("twenty", "books.vertical.fill"),
            ("animals", "pawprint.fill"), ("vehicles", "car.side.fill"), ("plants", "leaf.fill"), ("nature", "mountain.2.fill"),
            ("home", "house.fill"), ("food", "carrot.fill"), ("tech", "gearshape.2.fill"), ("buildings", "building.columns.fill"),
            ("toys", "puzzlepiece.fill"), ("month", "calendar"), ("allpages", "square.grid.3x3.fill"), ("quiz", "star.fill"),
            ("mission", "flag.checkered")
        ]
        return symbols.map { Badge(id: $0.0, title: T("badge.\($0.0)"), detail: T("badge.\($0.0).d"), systemImage: $0.1) }
    }

    /// Fragebogen für die Eltern: drei kurze Seiten, jede ändert das Ergebnis. Davor steht `WelcomePage`.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "age", title: T("q.age.title"), subtitle: T("q.age.sub"),
                kind: .choice(AgeBand.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title, subtitle: T("q.age.\($0.word).sub"), systemImage: $0.symbol)
                })
            ),
            OnboardingQuestion(
                id: "interests", title: T("q.interests.title"), subtitle: T("q.interests.sub"),
                kind: .multiChoice(Interest.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title, systemImage: $0.symbol)
                })
            ),
            OnboardingQuestion(
                id: "read", title: T("q.read.title"), subtitle: T("q.read.sub"),
                kind: .choice([
                    OnboardingOption("auto", title: T("q.read.auto"), subtitle: T("q.read.auto.sub"), systemImage: "speaker.wave.2"),
                    OnboardingOption("button", title: T("q.read.button"), subtitle: T("q.read.button.sub"), systemImage: "hand.tap")
                ])
            )
        ]
    }
}

/// Schalter der Familie, die mehrere Ansichten lesen.
enum Prefs {
    /// Sticker aus dem Foto ausschneiden (ab Werk an; die Eltern sehen den Schalter vor der ersten Entdeckung).
    static let keepPhotos = "kids.keepPhotos"
    static let seenIntro = "kids.seenIntro"
    static let resets = "kids.resets"
    static let seenWelcome = "kids.seenWelcome"
}

/// Gratis-Entdeckungen pro Tag. Unbrauchbare Fotos und abgelehnte Fotos zählen nicht.
enum DailyAllowance {
    private static let dayKey = "kids.allowance.day"
    private static let countKey = "kids.allowance.count"

    static func dayStamp(_ date: Date = .now, calendar: Calendar = TextLanguage.calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }

    static func used(now: Date = .now, defaults: UserDefaults = .standard) -> Int {
        defaults.string(forKey: dayKey) == dayStamp(now) ? defaults.integer(forKey: countKey) : 0
    }

    static func left(now: Date = .now, defaults: UserDefaults = .standard) -> Int {
        max(0, AppRecipe.freePerDay - used(now: now, defaults: defaults))
    }

    /// Ohne Abo und alle Gratis-Entdeckungen des Tages verbraucht: Der Fuchs schläft.
    static func isUsedUp(hasAccess: Bool, now: Date = .now, defaults: UserDefaults = .standard) -> Bool {
        !hasAccess && left(now: now, defaults: defaults) == 0
    }

    static func record(now: Date = .now, defaults: UserDefaults = .standard) {
        let count = used(now: now, defaults: defaults) + 1
        defaults.set(dayStamp(now), forKey: dayKey)
        defaults.set(count, forKey: countKey)
    }

    static func clear(defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: dayKey)
        defaults.removeObject(forKey: countKey)
    }
}
