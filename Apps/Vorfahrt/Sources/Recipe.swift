import SwiftUI
import PhotoCore

/// Gratis-Grenzen (ehrliche Bezahlseite: was gratis bleibt, steht auf der Bezahlseite und im Profil).
enum FreeLimits {
    static let legQuestions = 15
    static let examsPerDay = 1
    static let signPhotos = 3
}

/// Rezept der App: Aussehen, Einmalkauf, Bezahlseite, Fragebogen. Aussehen im Detail: `Views/Style.swift`.
enum AppRecipe {
    /// Gleich der Kennung des Proxy-Rezepts `proxy/src/recipes/fuehrerschein.ts` (Schild-Kamera).
    static let appID = "fuehrerschein"

    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.accent,
            accentSecondary: Palette.accent,
            onAccent: Palette.onAccent,
            fontDesign: .default,
            cornerRadius: 16,
            scanSymbol: "triangle",
            surface: .outlined,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .classic,
                onboardingProgress: .counter,
                onboardingOptions: .rows,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .corners,
                roadmap: .stepper,
                consent: .panel,
                privacyLine: .belowShutter
            )
        )
        theme.system = .premium
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Etavo",
        theme: theme,
        freeScans: FreeLimits.signPhotos,
        subscriptions: SubscriptionConfig(oneTime: OneTimeOffers(lifetimeID: "vorfahrt.bis.zur.pruefung", listedFirst: true)),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/vorfahrt/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/vorfahrt/support.html")
        ),
        // Die ruhige Bezahlseite des Kerns nennt sonst „Kündigen … während der Gratis-Tage“ – bei einem Einmalkauf falsch.
        texts: ["paywall.calm.cancel": T("paywall.cancel.own")]
    )

    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "road.lanes", text: T("paywall.b.legs"), freeValue: "\(FreeLimits.legQuestions)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "octagon", text: T("paywall.b.exams"), freeValue: "\(FreeLimits.examsPerDay)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "camera", text: T("paywall.b.photos"), freeValue: "\(FreeLimits.signPhotos)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "triangle", text: T("paywall.b.signs"), freeValue: "✓", premiumValue: "✓")
        ],
        symbol: "road.lanes",
        freeNote: T("paywall.free")
    ) }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "road.lanes", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "country", title: T("q.country.title"),
                kind: .choice([
                    OnboardingOption("de", title: T("q.country.de")),
                    OnboardingOption("at", title: T("q.country.at"))
                ])
            ),
            OnboardingQuestion(
                id: "when", title: T("q.when.title"), subtitle: T("q.when.sub"),
                kind: .choice([
                    OnboardingOption("2w", title: T("q.when.2w")),
                    OnboardingOption("1m", title: T("q.when.1m")),
                    OnboardingOption("2m", title: T("q.when.2m")),
                    OnboardingOption("none", title: T("q.when.none"))
                ])
            )
        ]
    }

    /// Ungefährer Prüfungstermin aus dem Fragebogen (im Profil genau einstellbar).
    static func examDate(_ answers: OnboardingAnswers) -> Date? {
        let days: Int
        switch answers["when"] {
        case "2w": days = 14
        case "1m": days = 30
        case "2m": days = 60
        default: return nil
        }
        return Calendar.current.date(byAdding: .day, value: days, to: .now)
    }

    /// Beispiel-Ergebnis für den Demo-Modus (ohne Proxy, z. B. Bildschirmfotos).
    static let demoResult: Data? = """
    {"found":"sign","signs":[{"number":"205","name":"Vorfahrt gewähren","category":"priority",
    "meaning":"Du musst Fahrzeugen auf der kreuzenden Straße Vorfahrt lassen.","what_to_do":"Anhalten nur, wenn jemand kommt.",
    "certainty":"high"}],"country_hint":"DE","confidence":0.95,"note":"Nicht verwechseln: Bei „Stopp“ (Zeichen 206) musst du immer anhalten."}
    """.data(using: .utf8)
}
