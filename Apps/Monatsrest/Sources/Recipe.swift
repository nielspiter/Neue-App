import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen der Kern-Bausteine, Abos, Bezahlseite, Fragebogen, Kamera.
/// Aussehen nach Platz 1 der Entwurfsrunde 2 vom 14.12. (Grundstil „Frühlicht“, `entwuerfe/theme-platz1-v2.md`).
/// Alle Stil-Werte zentral in `Views/MRStyle.swift`. Aufbau-Variante laut `SOLL.md` Abschnitt 6.
enum AppRecipe {
    /// Kennung für Kern (Speicher, Bezahlseite). Die Bon-Auswertung nennt ihr Rezept selbst (`ReceiptReading.recipeID`).
    static let appID = "monatsrest"

    /// Gratis: so viele Bon-Fotos je Kalendermonat (danach Bezahlseite). Hand-Eingabe bleibt unbegrenzt.
    static let freeReceiptsPerMonth = 10
    /// Mit Abo: faire Grenze je Kalendermonat (KI-Kosten; Annahme, entscheidet der Inhaber). Nie „unbegrenzt“ versprechen.
    static let premiumReceiptsPerMonth = 150
    /// Gratis: so viele Töpfe.
    static let freePots = 3

    static var theme: Theme {
        let style = MRStyle.make(MRStil.current)
        var theme = Theme(
            // Hauptknopf schwarz (`btn`), Signal Mohn-Koralle (`ac`).
            accent: style.btn,
            accentSecondary: style.ac,
            onAccent: style.onBtn,
            fontDesign: .default,
            cornerRadius: style.radius,
            scanSymbol: "camera",
            surface: .outlined,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .medium,
            layout: LayoutVariants(
                shell: .quiet,
                onboardingProgress: .counter,
                onboardingOptions: .rows,
                entry: .planThenMain,
                paywall: .comparison,
                discovery: .checklist,
                captureFrame: .corners,
                roadmap: .stepper,
                consent: .rows,
                privacyLine: .belowShutter
            )
        )
        theme.system = .premium
        return theme
    }

    static let config = AppConfig(
        id: appID,
        displayName: "Monatsrest",
        theme: theme,
        // Die Gratis-Grenze für Bons zählt die App selbst je Monat (`BudgetStore.receiptsThisMonth`).
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "monatsrest.premium.yearly",
            monthlyID: "monatsrest.premium.monthly",
            trialDays: 7,
            sampleYearlyPrice: 29.99,
            sampleMonthlyPrice: 3.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/monatsrest/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/monatsrest/support.html")
        )
    )

    /// Beispiel-Bon für den Demo-Modus (solange kein Proxy eingerichtet ist).
    static var demoReceipt: Data? {
        guard let url = Bundle.main.url(forResource: "DemoReceipt", withExtension: "json") else { return nil }
        return try? Data(contentsOf: url)
    }

    /// Ehrliche Bezahlseite: was gratis bleibt, was Premium dazu gibt.
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "camera", text: T("paywall.b.receipts"), freeValue: "\(freeReceiptsPerMonth)", premiumValue: "\(premiumReceiptsPerMonth)"),
                PaywallBenefit(systemImage: "square.stack", text: T("paywall.b.pots"), freeValue: "\(freePots)", premiumValue: "∞"),
                PaywallBenefit(systemImage: "keyboard", text: T("paywall.b.hand"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "calendar", text: T("paywall.b.fixed"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "list.bullet.rectangle", text: T("paywall.b.items"), freeValue: "–", premiumValue: "✓")
            ],
            symbol: "doc.text",
            freeNote: T("paywall.free")
        )
    }

    /// Kurzer Fragebogen: Monatsbeginn, grobes Einkommen, Fixkosten-Vorschläge.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "doc.text", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "start", title: T("q.start.title"), subtitle: T("q.start.sub"),
                kind: .choice([
                    OnboardingOption("1", title: T("q.start.1")),
                    OnboardingOption("15", title: T("q.start.15")),
                    OnboardingOption("25", title: T("q.start.25")),
                    OnboardingOption("27", title: T("q.start.27"))
                ])
            ),
            OnboardingQuestion(
                id: "income", title: T("q.income.title"), subtitle: T("q.income.sub"),
                kind: .number(unit: T("q.income.unit"), range: 0...10_000, step: 50, defaultValue: { _ in 2000 }),
                isSkippable: true
            ),
            OnboardingQuestion(
                id: "fixed", title: T("q.fixed.title"), subtitle: T("q.fixed.sub"),
                kind: .multiChoice(FixedSuggestion.onboarding.map {
                    OnboardingOption($0.rawValue, title: $0.title)
                }),
                isSkippable: true
            )
        ]
    }

    /// Antworten übernehmen: Monatsbeginn und Einkommen (als feste Einnahme am Monatsbeginn).
    @MainActor
    static func apply(_ answers: OnboardingAnswers, to store: BudgetStore) {
        if let day = answers.int("start") { store.setMonthStartDay(day) }
        if let income = answers.double("income"), income > 0 {
            store.setMonthlyIncome(Decimal(income).cents)
        }
    }

    /// Kamera und Auswertung des Kassenbons (ein Foto, Rezept `receipt`).
    @MainActor
    static func scanConfig(store: BudgetStore) -> ScanFlowConfig {
        let currency = store.currency
        return ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip1"), T("scan.tip2"), T("scan.tip3")],
            analyzingSteps: [T("scan.step1"), T("scan.step2"), T("scan.step3")],
            consentNote: T("scan.consentNote"),
            // Die Grenze von 10 Bons im Monat prüft die App vor dem Öffnen (nicht die Lebenszeit-Grenze des Kerns).
            isFreeOfCharge: true,
            recipeID: ReceiptReading.recipeID,
            context: {
                ["region": Locale.current.region?.identifier ?? "DE", "currency": currency, "items": "yes"]
            },
            capturePrivacyLine: T("scan.privacy")
        )
    }
}

/// Häufige Fixkosten als Vorschlag (Fragebogen und Fix-Bildschirm).
enum FixedSuggestion: String, CaseIterable, Identifiable {
    case rent, energy, phone, streaming, internet, ticket, insurance, club, savings

    var id: String { rawValue }

    static let onboarding: [FixedSuggestion] = [.rent, .energy, .phone, .streaming, .internet, .ticket]
    /// Gerahmte Wörter unter „＋ Fixkosten“.
    static let quick: [FixedSuggestion] = [.insurance, .club, .savings]

    var title: String { T("fix.s.\(rawValue)") }

    var category: Category {
        switch self {
        case .rent: return .housing
        case .energy: return .energy
        case .phone, .internet: return .phone
        case .streaming: return .subscriptions
        case .ticket: return .transport
        case .insurance: return .insurance
        case .club: return .leisure
        case .savings: return .savings
        }
    }

    var rhythm: FixedCost.Rhythm {
        switch self {
        case .insurance: return .yearly
        default: return .monthly
        }
    }

    /// Fixkosten-Zeile mit Namen und Kategorie, Betrag trägt der Nutzer ein.
    func draft(amount: Decimal = 0, firstDue: Date) -> FixedCost {
        FixedCost(name: title, amount: amount, category: category, rhythm: rhythm, firstDue: firstDue)
    }
}
