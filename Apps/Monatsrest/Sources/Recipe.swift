import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen der Kern-Bausteine, Abos, Bezahlseite, Fragebogen, Kamera.
/// Alle Stil-Werte zentral in `Views/MRStyle.swift`.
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
        var theme = Theme(
            // Knöpfe und Akzent der Kamera- und Zustimmungsseiten des Kerns.
            accent: MR.btn,
            accentSecondary: MR.ac,
            onAccent: MR.onBtn,
            fontDesign: .default,
            cornerRadius: 18,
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
        displayName: "Quedo",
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
        var name = "DemoReceipt"
        #if DEBUG
        // Bildschirmfotos mit langen Namen und großen Beträgen.
        if UserDefaults.standard.string(forKey: "demo") == "lang" { name = "DemoReceiptLang" }
        #endif
        guard let url = Bundle.main.url(forResource: name, withExtension: "json") else { return nil }
        return try? Data(contentsOf: url)
    }

    /// Ehrliche Bezahlseite: nur, was Premium wirklich dazu gibt; alles andere steht im Satz darunter als gratis.
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: nil,
            benefits: [
                PaywallBenefit(systemImage: "square.stack", text: T("paywall.b.pots"), freeValue: "\(freePots)", premiumValue: "∞"),
                PaywallBenefit(systemImage: "camera", text: T("paywall.b.receipts", premiumReceiptsPerMonth), freeValue: "\(freeReceiptsPerMonth)",
                               premiumValue: "\(premiumReceiptsPerMonth)")
            ],
            symbol: "doc.text",
            freeNote: T("paywall.free")
        )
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
