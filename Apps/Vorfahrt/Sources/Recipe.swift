import SwiftUI
import PhotoCore

/// Gratis-Grenzen (ehrliche Bezahlseite: was gratis bleibt, steht auf der Bezahlseite und im Profil).
enum FreeLimits {
    /// Übungsantworten am Tag, egal ob Etappe, Thema oder gemerkte Fragen (Übungsprüfungen zählen nicht).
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
        theme.typeface = Theme.Typeface(regular: "NataSans-Regular", strong: "NataSans-SemiBold")
        theme.page = Palette.bg
        theme.buttonArrow = true
        return theme
    }()

    /// Neu berechnet bei jedem Sprachwechsel (die Texte des Kerns hängen an der App-Sprache).
    static var config: AppConfig {
        AppConfig(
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
            texts: KernTexts.all()
        )
    }

    /// Alle Dienste des Kerns. Kein Beispiel-Ergebnis: Ist die Auswertung nicht erreichbar, sagt die App das ehrlich,
    /// statt irgendein Schild zu „erkennen“.
    @MainActor static func services() -> CoreServices {
        let core = CoreServices(config: config, paywall: paywall, demoResult: nil)
        // Etavo zeigt seine eigene Bezahlseite (`PaywallPage`), nie die des Kerns.
        core.isPaywallPresented = false
        return core
    }

    static var paywall: PaywallContent { PaywallContent(
        headline: T("buy.title"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "road.lanes", text: T("paywall.b.legs"), freeValue: "\(FreeLimits.legQuestions)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "octagon", text: T("paywall.b.exams"), freeValue: "\(FreeLimits.examsPerDay)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "camera", text: T("paywall.b.photos"), freeValue: "\(FreeLimits.signPhotos)", premiumValue: "∞")
        ],
        symbol: "road.lanes",
        freeNote: T("paywall.free", FreeLimits.legQuestions, FreeLimits.examsPerDay, FreeLimits.signPhotos)
    ) }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.b1"),
                // Statt einer Häkchenliste zeigt `WelcomeRoad` eine echte Etappe und eine echte Frage.
                kind: .info(systemImage: "road.lanes", bullets: [])
            ),
            OnboardingQuestion(
                id: "kind", title: T("q.kind.title"), subtitle: T("q.kind.sub"),
                kind: .choice([
                    OnboardingOption("first", title: T("q.kind.first")),
                    OnboardingOption("extension", title: T("q.kind.ext"))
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
    static func examDate(_ answers: OnboardingAnswers, now: Date = .now) -> Date? {
        let days: Int
        switch answers["when"] {
        case "2w": days = 14
        case "1m": days = 30
        case "2m": days = 60
        default: return nil
        }
        return Calendar.current.date(byAdding: .day, value: days, to: now)
    }

    /// Prüfungsart aus dem Fragebogen (im Profil änderbar).
    static func examKind(_ answers: OnboardingAnswers) -> ExamKind {
        answers["kind"] == "extension" ? .extended : .first
    }
}
