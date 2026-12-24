import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
enum AppRecipe {
    static let appID = "pregnancy"

    /// Zeile „Trinota“ in docs/VARIANTEN.md (Welle 2).
    /// Grundstil „Trinota leicht“ (Projektstandard Design 23:25): Weiß/kühles Grau, Akzent Malve, feine Karten, Pillen-Knöpfe.
    /// App-eigene Bildschirme nehmen Farben und Schriften aus `Pass` (Style.swift); der Kern nimmt diese Werte.
    /// Zweite Akzentfarbe gleich der ersten: dann gibt es nirgends einen Farbverlauf.
    static let theme: Theme = {
        var theme = Theme(
        accent: Color(hex: 0xB23A7A),
        accentSecondary: Color(hex: 0xB23A7A),
        onAccent: .white,
        fontDesign: .default,
        cornerRadius: 20,
        scanSymbol: "camera.viewfinder",
        surface: .outlined,
        buttonShape: .rounded,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .semibold,
        layout: LayoutVariants(
            shell: .dock,
            onboardingProgress: .bar,
            onboardingOptions: .tiles,
            onboardingCentered: true,
            entry: .planThenMain,
            paywall: .timeline,
            discovery: .checklist,
            captureFrame: .rounded,
            roadmap: .timeline,
            consent: .panel,
            privacyLine: .belowTitle
            )
        )
        // Ruhige Kern-Bausteine: einfarbige Tasten, kein Leuchten, keine Schatten.
        theme.system = .premium
        // Begrüßung und Bezahlseite auf demselben Grund wie der Rest der App; Akzentschrift auch im Dunkeln lesbar.
        theme.page = Pass.background
        theme.accentInk = Pass.stamp
        return theme
    }()

    /// Neu gelesen bei jedem Sprachwechsel (`texts`).
    static var config: AppConfig { AppConfig(
        id: appID,
        displayName: "Trinota",
        theme: theme,
        freeScans: 3,
        subscriptions: SubscriptionConfig(
            yearlyID: "bauchgefuehl.premium.yearly",
            monthlyID: "bauchgefuehl.premium.monthly",
            trialDays: 7,
            // Nur für Bildschirmfotos; Käuferinnen sehen immer den Preis von Apple.
            sampleYearlyPrice: 29.99,
            sampleMonthlyPrice: 5.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/bauchgefuehl/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/bauchgefuehl/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: true,
        texts: coreTexts
    ) }

    /// Texte des Kerns in der Sprache, die in der App gewählt ist (der Kern selbst kennt nur die des iPhones),
    /// darüber die eigenen Wortlaute dieser App (`core.<Schlüssel>`).
    static var coreTexts: [String: String] {
        var texts = CoreStrings.table(language: AppLanguage.code)
        for key in ownCoreKeys { texts[key] = T("core.\(key)") }
        return texts
    }

    /// „Alles löschen“ nennt genau, was weg ist; „Sprache“ meint hier die iPhone-Einstellungen (die App hat eine eigene Wahl).
    static let ownCoreKeys = ["consent.title", "settings.delete.message", "settings.language"]

    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "fork.knife", text: T("paywall.b.checks"), freeValue: "3×", premiumValue: "∞"),
            PaywallBenefit(systemImage: "doc.richtext", text: T("paywall.b.report"), freeValue: "–", premiumValue: "✓"),
            PaywallBenefit(systemImage: "list.clipboard", text: T("paywall.b.lists"), freeValue: "–", premiumValue: "✓"),
            PaywallBenefit(systemImage: "camera", text: T("paywall.b.bump"), freeValue: "–", premiumValue: "✓"),
            PaywallBenefit(systemImage: "calendar.day.timeline.left", text: T("paywall.b.free"), freeValue: "✓", premiumValue: "✓")
        ],
        symbol: "fork.knife"
    ) }

    static func scanConfig(caffeineToday: Int) -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [ExtraShot(title: T("scan.extra.label"), hint: T("scan.extra.label.hint"))],
            consentNote: T("consent.note"),
            context: {
                var context: [String: String] = [:]
                if let due = Pregnancy.storedDue {
                    let progress = Pregnancy.progress(due: due)
                    context["week"] = "\(progress.week)+\(progress.day) (trimester \(Pregnancy.trimester(week: progress.week)))"
                }
                switch UserDefaults.standard.string(forKey: Pregnancy.dietKey) {
                case "vegetarian": context["diet"] = "vegetarian"
                case "vegan": context["diet"] = "vegan"
                case "pescetarian": context["diet"] = "pescetarian"
                default: break
                }
                switch UserDefaults.standard.string(forKey: Pregnancy.toxoKey) {
                case "immune": context["toxoplasmosis"] = "immune (antibodies found)"
                case "not_immune": context["toxoplasmosis"] = "not immune"
                default: break
                }
                // Antwort in der Sprache der App, auch wenn das iPhone eine andere hat.
                context["answer_language"] = AppLanguage.code
                if caffeineToday > 0 { context["caffeine_today_mg"] = String(caffeineToday) }
                return context
            }
        )
    }

    static var badges: [Badge] { [
        Badge(id: "first_check", title: T("badge.first_check"), detail: T("badge.first_check.d"), systemImage: "fork.knife.circle.fill"),
        Badge(id: "label_reader", title: T("badge.label_reader"), detail: T("badge.label_reader.d"), systemImage: "text.viewfinder"),
        Badge(id: "checks_10", title: T("badge.checks_10"), detail: T("badge.checks_10.d"), systemImage: "list.bullet.clipboard.fill"),
        Badge(id: "supplement_7", title: T("badge.supplement_7"), detail: T("badge.supplement_7.d"), systemImage: "pills.fill"),
        Badge(id: "supplement_30", title: T("badge.supplement_30"), detail: T("badge.supplement_30.d"), systemImage: "calendar.badge.checkmark"),
        Badge(id: "caffeine_calm", title: T("badge.caffeine_calm"), detail: T("badge.caffeine_calm.d"), systemImage: "cup.and.saucer.fill")
    ] }

    /// Nur die Begrüßung. Der Termin folgt auf einer eigenen Seite mit vier Wegen (`DueDateSetupPage`);
    /// Ernährung und Toxoplasmose-Test stehen im Profil, weil sie erst bei der Foto-Prüfung zählen.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "fork.knife", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3"), T("q.welcome.b4")])
            )
        ]
    }
}
