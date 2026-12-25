import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Bezahlseite, Fragebogen.
/// Aufbau-Variante laut `SOLL.md` §10 (dock · segments · tiles · mittig · planThenMain · calm · rings · rounded · stepper ·
/// outlined · capsule/solid · grouped). Farben und Schriften: `Palette`, `Typo`, `Look`; Bildwelt „Aufgeschnitten“ in Views/ZutatView.swift.
enum AppRecipe {
    /// Keine KI, kein Proxy-Rezept: die Kennung dient nur dem Kern (Speicher-Schlüssel, Bezahlseite).
    static let appID = "rezeptheft"

    static let theme: Theme = {
        var theme = Theme(
            // Hauptknopf der Kern-Seiten wie in der App: schwarze Kapsel (im Dunkeln hell), kein Verlauf.
            accent: Palette.primary,
            accentSecondary: Palette.primary,
            onAccent: Palette.onPrimary,
            fontDesign: .default,
            cornerRadius: 20,
            scanSymbol: "book.pages",
            surface: .outlined,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .grouped,
            headingWeight: .semibold,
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
        theme.page = Palette.bg
        theme.accentInk = Palette.ink
        theme.onboardingAligned = true
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "CookTab",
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
        ),
        usesAI: false
    )

    /// Der Kern verlangt einen Inhalt; gezeigt wird die eigene Seite `PlusView`.
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("plus.headline"),
            benefits: [
                PaywallBenefit(systemImage: "link", text: T("plus.b.imports")),
                PaywallBenefit(systemImage: "camera", text: T("plus.b.photo")),
                PaywallBenefit(systemImage: "cart", text: T("plus.b.aisles"))
            ],
            symbol: "book.pages",
            freeNote: T("paywall.free")
        )
    }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "", bullets: [])
            ),
            OnboardingQuestion(
                id: "household", title: T("q.household.title"),
                kind: .choice([
                    OnboardingOption("1", title: T("q.household.1")),
                    OnboardingOption("2", title: T("q.household.2")),
                    OnboardingOption("4", title: T("q.household.4")),
                    OnboardingOption("6", title: T("q.household.6"))
                ])
            ),
            OnboardingQuestion(
                id: "source", title: T("q.source.title"), subtitle: T("q.source.sub"),
                kind: .choice([
                    OnboardingOption("social", title: T("q.source.social")),
                    OnboardingOption("web", title: T("q.source.web")),
                    OnboardingOption("books", title: T("q.source.books")),
                    OnboardingOption("head", title: T("q.source.head"))
                ])
            ),
            OnboardingQuestion(
                id: "units", title: T("q.units.title"),
                kind: .choice([
                    OnboardingOption("metric", title: T("q.units.metric")),
                    OnboardingOption("us", title: T("q.units.us"))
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

    /// Woher die Rezepte meistens kommen (Fragebogen): bestimmt den Weg auf der Bereit-Seite.
    static var source: String { UserDefaults.standard.string(forKey: sourceKey) ?? "" }

    /// Mahlzeiten, die beim Einplanen zur Wahl stehen (Standard: Frühstück, Mittag, Abend).
    static var meals: [Meal] {
        let raw = UserDefaults.standard.string(forKey: mealsKey) ?? "breakfast,lunch,dinner"
        let list = raw.split(separator: ",").compactMap { Meal(rawValue: String($0)) }
        return list.isEmpty ? [.dinner] : list
    }

    static func setMeals(_ meals: [Meal]) {
        UserDefaults.standard.set(Meal.allCases.filter { meals.contains($0) }.map(\.rawValue).joined(separator: ","), forKey: mealsKey)
    }
}

/// Farben, hell und dunkel: weißer Grund, damit die Zutaten die einzige bunte Stelle sind.
/// Ein anderer Grundstil braucht nur neue Werte hier sowie in `Typo` und `Look` (Sources/Views/Style.swift).
enum Palette {
    /// Bildschirmgrund: Weiß / echtes Dunkel.
    static let bg = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Eingabefelder, Menüleiste.
    static let card = dynamic(0xFFFFFF, 0x16171C)
    /// Kacheln, Rückfrage, Listenzeilen der Blätter.
    static let tile = dynamic(0xF6F7F9, 0x16171C)
    /// Text, abgehakte Felder.
    static let ink = dynamic(0x111318, 0xF2F3F5)
    /// Nebentext.
    static let sub = dynamic(0x5F6672, 0x9CA3AF)
    /// Nebentext auf `soft`.
    static let subOnSoft = dynamic(0x565D69, 0xA6ADB8)
    /// Trennlinien 1 pt.
    static let line = dynamic(0xECEDF0, 0x26272E)
    /// Ränder von Feldern und Zweitknöpfen.
    static let line2 = dynamic(0xD9DCE1, 0x34363F)
    /// Rand der Abhakfelder und Auswahlkreise (3:1 zum Grund).
    static let checkLine = dynamic(0x8D939F, 0x6B7080)
    /// Zweitknopf-Fläche, Suche, Portionen-Leiste.
    static let soft = dynamic(0xEEF0F3, 0x1F2027)
    /// Punkt: noch frei oder noch nicht dabei.
    static let dot = dynamic(0xC3C9D2, 0x4A4E59)
    /// Safran, nur für den Strich unter dem heutigen Tag und den Timer-Ring. Nie Schrift, nie Fläche.
    static let accent = dynamic(0xF59614, 0xFFAD3D)
    /// Hauptknopf (schwarze Kapsel, im Dunkelmodus hell).
    static let primary = dynamic(0x111318, 0xF2F3F5)
    static let onPrimary = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Schrift auf gesperrten Knöpfen: ruhig, aber lesbar (über 4,5:1 auf `soft`).
    static let disabledInk = dynamic(0x5B626E, 0xA6ADB8)
    /// Teller mit Besteck (freier Eintrag, Views/ZutatView.swift).
    static let plate = dynamic(0xD5DAE2, 0x5A6070)
    static let plateInner = dynamic(0xF1F3F6, 0x2E3039)
    static let cutlery = dynamic(0xAEB6C2, 0x8B919D)
    /// Selten: echte Fehler (Einlesen fehlgeschlagen).
    static let error = dynamic(0xD92D45, 0xFF6B7D)
    /// Selten: gespeichert.
    static let ok = dynamic(0x1E7A3C, 0x4CC27A)

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}
