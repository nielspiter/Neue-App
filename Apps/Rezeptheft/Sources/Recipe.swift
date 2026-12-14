import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Bezahlseite, Fragebogen.
/// Aufbau-Variante laut `SOLL.md` §10 (dock · segments · tiles · mittig · planThenMain · calm · rings · rounded · stepper ·
/// outlined · rounded/gradient · grouped · serif/heavy). Farben: Tomate, Basilikum, Papier.
enum AppRecipe {
    /// Keine KI, kein Proxy-Rezept: die Kennung dient nur dem Kern (Speicher-Schlüssel, Bezahlseite).
    static let appID = "rezeptheft"

    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.tomato,
            accentSecondary: Palette.tomatoDeep,
            onAccent: Palette.onAccent,
            fontDesign: .serif,
            cornerRadius: 14,
            scanSymbol: "book.pages",
            surface: .outlined,
            buttonShape: .rounded,
            buttonFill: .gradient,
            backdrop: .grouped,
            headingWeight: .heavy,
            layout: LayoutVariants(
                shell: .dock,
                onboardingProgress: .segments,
                onboardingOptions: .tiles,
                onboardingCentered: true,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .rings,
                captureFrame: .rounded,
                roadmap: .stepper,
                consent: .rows,
                privacyLine: .belowTitle
            )
        )
        theme.system = .premium
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Rezeptheft",
        theme: theme,
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "rezeptheft.premium.yearly",
            monthlyID: "rezeptheft.premium.monthly",
            trialDays: 7,
            sampleYearlyPrice: 35.99,
            sampleMonthlyPrice: 5.49
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/rezeptheft/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/rezeptheft/support.html")
        )
    )

    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "link", text: T("paywall.b.imports"), freeValue: T("paywall.b.imports.free", ImportAllowance.freePerWeek), premiumValue: "∞"),
                PaywallBenefit(systemImage: "camera.viewfinder", text: T("paywall.b.photo"), freeValue: "–", premiumValue: "✓"),
                PaywallBenefit(systemImage: "calendar", text: T("paywall.b.plan"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "cart", text: T("paywall.b.list"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "lock.shield", text: T("paywall.b.private"), freeValue: "✓", premiumValue: "✓")
            ],
            symbol: "book.pages",
            freeNote: T("paywall.free")
        )
    }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "book.pages", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "household", title: T("q.household.title"),
                kind: .choice([
                    OnboardingOption("1", title: T("q.household.1"), systemImage: "person"),
                    OnboardingOption("2", title: T("q.household.2"), systemImage: "person.2"),
                    OnboardingOption("4", title: T("q.household.4"), systemImage: "person.3"),
                    OnboardingOption("6", title: T("q.household.6"), systemImage: "person.3.sequence")
                ])
            ),
            OnboardingQuestion(
                id: "source", title: T("q.source.title"), subtitle: T("q.source.sub"),
                kind: .choice([
                    OnboardingOption("social", title: T("q.source.social"), systemImage: "play.rectangle"),
                    OnboardingOption("web", title: T("q.source.web"), systemImage: "safari"),
                    OnboardingOption("books", title: T("q.source.books"), systemImage: "book"),
                    OnboardingOption("head", title: T("q.source.head"), systemImage: "brain.head.profile")
                ])
            ),
            OnboardingQuestion(
                id: "units", title: T("q.units.title"),
                kind: .choice([
                    OnboardingOption("metric", title: T("q.units.metric"), systemImage: "scalemass"),
                    OnboardingOption("us", title: T("q.units.us"), systemImage: "cup.and.saucer")
                ])
            )
        ]
    }

    /// Antworten aus dem Fragebogen übernehmen (Haushalt → Portionen im Plan, Einheiten).
    static func apply(_ answers: OnboardingAnswers) {
        let d = UserDefaults.standard
        if let h = answers["household"].flatMap(Int.init) { d.set(h, forKey: Prefs.householdKey) }
        if let u = answers["units"] { d.set(u, forKey: Prefs.unitsKey) }
        if let s = answers["source"] { d.set(s, forKey: Prefs.sourceKey) }
    }
}

/// Lokale Einstellungen (UserDefaults).
enum Prefs {
    static let householdKey = "pref.household"
    static let unitsKey = "pref.units"
    static let sourceKey = "pref.source"
    static let mealsKey = "pref.meals"

    static var household: Int { max(1, UserDefaults.standard.object(forKey: householdKey) as? Int ?? 2) }
    static var units: UnitSystem { UnitSystem(rawValue: UserDefaults.standard.string(forKey: unitsKey) ?? "") ?? .metric }

    /// Mahlzeiten, die der Plan zeigt (Standard: Frühstück, Mittag, Abend).
    static var meals: [Meal] {
        let raw = UserDefaults.standard.string(forKey: mealsKey) ?? "breakfast,lunch,dinner"
        let list = raw.split(separator: ",").compactMap { Meal(rawValue: String($0)) }
        return list.isEmpty ? [.dinner] : list
    }

    static func setMeals(_ meals: [Meal]) {
        UserDefaults.standard.set(Meal.allCases.filter { meals.contains($0) }.map(\.rawValue).joined(separator: ","), forKey: mealsKey)
    }
}

/// Farben „Tomate & Basilikum auf Papier“, hell und dunkel.
enum Palette {
    static let paper = dynamic(0xFBF7F0, 0x151311)
    static let card = dynamic(0xFFFFFF, 0x1F1C19)
    static let ink = dynamic(0x2A211C, 0xF1EBE3)
    static let muted = dynamic(0x6B5E55, 0xB3A79C)
    static let line = dynamic(0xE7DED2, 0x34302B)
    static let tomato = dynamic(0xC2553A, 0xE07A5F)
    static let tomatoDeep = dynamic(0xA8432B, 0xC9614A)
    static let tomatoSoft = dynamic(0xF8E4DC, 0x3A241D)
    static let basil = dynamic(0x3F6B4A, 0x86B892)
    static let basilSoft = dynamic(0xE3EEE5, 0x1F3125)
    static let onAccent = dynamic(0xFFFFFF, 0x1A0F0B)
    static let warn = dynamic(0x8A5A00, 0xE3B451)
    static let warnSoft = dynamic(0xFBF0D9, 0x3A2F17)

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}
