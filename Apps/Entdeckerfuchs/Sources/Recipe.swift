import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "kids"

    /// Fuchsorange und Tannengrün: warm und verspielt, aber ruhig genug für Eltern.
    static let theme = Theme(
        accent: Color(hex: 0xE2622B),
        accentSecondary: Color(hex: 0x1F7A6C),
        onAccent: .white,
        fontDesign: .rounded,
        cornerRadius: 26,
        scanSymbol: "binoculars.fill",
        surface: .elevated,
        buttonShape: .block,
        buttonFill: .gradient,
        backdrop: .plain,
        headingWeight: .heavy,
        layout: LayoutVariants(
            shell: .classic,
            onboardingProgress: .bar,
            onboardingOptions: .tiles,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .comparison,
            discovery: .rings,
            captureFrame: .rounded,
            roadmap: .cards
        )
    )

    /// Gratis-Entdeckungen pro Tag (die App zählt selbst, siehe `DailyAllowance`).
    static let freePerDay = 3

    static let config = AppConfig(
        id: appID,
        displayName: "Entdeckerfuchs",
        theme: theme,
        freeScans: freePerDay,
        // Bewusst kein Wochenabo (Messlatte A4, Familien zahlen lieber übersichtlich).
        subscriptions: SubscriptionConfig(
            yearlyID: "entdeckerfuchs.premium.yearly",
            monthlyID: "entdeckerfuchs.premium.monthly",
            weeklyID: nil,
            trialDays: 7
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/entdeckerfuchs/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/entdeckerfuchs/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    /// Die Bezahlseite sieht nur ein Erwachsener (hinter der Elternsperre). Alles Gratis ist ehrlich markiert.
    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub", freePerDay),
        benefits: [
            PaywallBenefit(systemImage: "binoculars.fill", text: T("paywall.b.finds"), freeValue: T("paywall.b.finds.free"), premiumValue: "∞"),
            PaywallBenefit(systemImage: "books.vertical.fill", text: T("paywall.b.album"), freeValue: "✓"),
            PaywallBenefit(systemImage: "speaker.wave.2.fill", text: T("paywall.b.read"), freeValue: "✓"),
            PaywallBenefit(systemImage: "questionmark.bubble.fill", text: T("paywall.b.quiz"), freeValue: "✓"),
            PaywallBenefit(systemImage: "chart.bar.doc.horizontal.fill", text: T("paywall.b.week"), freeValue: "✓")
        ],
        symbol: "binoculars.fill"
    )

    static let badges: [Badge] = [
        Badge(id: "first", title: T("badge.first"), detail: T("badge.first.d"), systemImage: "sparkles"),
        Badge(id: "five", title: T("badge.five"), detail: T("badge.five.d"), systemImage: "5.circle.fill"),
        Badge(id: "twenty", title: T("badge.twenty"), detail: T("badge.twenty.d"), systemImage: "books.vertical.fill"),
        Badge(id: "animals", title: T("badge.animals"), detail: T("badge.animals.d"), systemImage: "pawprint.fill"),
        Badge(id: "vehicles", title: T("badge.vehicles"), detail: T("badge.vehicles.d"), systemImage: "car.side.fill"),
        Badge(id: "plants", title: T("badge.plants"), detail: T("badge.plants.d"), systemImage: "leaf.fill"),
        Badge(id: "nature", title: T("badge.nature"), detail: T("badge.nature.d"), systemImage: "mountain.2.fill"),
        Badge(id: "home", title: T("badge.home"), detail: T("badge.home.d"), systemImage: "house.fill"),
        Badge(id: "food", title: T("badge.food"), detail: T("badge.food.d"), systemImage: "carrot.fill"),
        Badge(id: "tech", title: T("badge.tech"), detail: T("badge.tech.d"), systemImage: "gearshape.2.fill"),
        Badge(id: "buildings", title: T("badge.buildings"), detail: T("badge.buildings.d"), systemImage: "building.columns.fill"),
        Badge(id: "toys", title: T("badge.toys"), detail: T("badge.toys.d"), systemImage: "puzzlepiece.fill"),
        Badge(id: "month", title: T("badge.month"), detail: T("badge.month.d"), systemImage: "calendar.badge.checkmark"),
        Badge(id: "allpages", title: T("badge.allpages"), detail: T("badge.allpages.d"), systemImage: "square.grid.3x3.fill"),
        Badge(id: "quiz", title: T("badge.quiz"), detail: T("badge.quiz.d"), systemImage: "star.circle.fill"),
        Badge(id: "mission", title: T("badge.mission"), detail: T("badge.mission.d"), systemImage: "flag.checkered")
    ]

    /// Fragebogen für die Eltern: drei kurze Seiten, jede ändert das Ergebnis.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "binoculars.fill", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "age", title: T("q.age.title"), subtitle: T("q.age.sub"),
                kind: .choice(AgeBand.allCases.map {
                    OnboardingOption($0.rawValue, title: $0.title, subtitle: T("q.age.\($0 == .small ? "small" : $0 == .middle ? "middle" : "big").sub"), systemImage: $0.symbol)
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
                    OnboardingOption("auto", title: T("q.read.auto"), subtitle: T("q.read.auto.sub"), systemImage: "speaker.wave.3.fill"),
                    OnboardingOption("button", title: T("q.read.button"), subtitle: T("q.read.button.sub"), systemImage: "hand.tap.fill")
                ])
            )
        ]
    }
}

/// Gratis-Entdeckungen pro Tag. Unbrauchbare Fotos und abgelehnte Fotos zählen nicht.
enum DailyAllowance {
    private static let dayKey = "kids.allowance.day"
    private static let countKey = "kids.allowance.count"

    static func dayStamp(_ date: Date = .now, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }

    static func used(now: Date = .now, defaults: UserDefaults = .standard) -> Int {
        defaults.string(forKey: dayKey) == dayStamp(now) ? defaults.integer(forKey: countKey) : 0
    }

    static func left(now: Date = .now, defaults: UserDefaults = .standard) -> Int {
        max(0, AppRecipe.freePerDay - used(now: now, defaults: defaults))
    }

    static func record(now: Date = .now, defaults: UserDefaults = .standard) {
        let count = used(now: now, defaults: defaults) + 1
        defaults.set(dayStamp(now), forKey: dayKey)
        defaults.set(count, forKey: countKey)
    }
}
