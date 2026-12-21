import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Bezahlseite, Fragebogen.
/// Aufbau-Variante: quiet · counter · rows · planThenMain · comparison · checklist · corners · stepper · panel,
/// elevated · rounded · solid · plain, medium (Grundstil „Klarwasser“, leicht und modern, Runde 2; Astra-Abstimmung läuft, Brand.swift).
enum AppRecipe {
    /// Kennung für Kern und Proxy-Rezept (proxy/src/recipes/preiswacht.ts: Preisschild/Angebot auslesen).
    static let appID = "preiswacht"

    /// Gratis ausgelesene Fotos ohne Abo (steht so auf der Bezahlseite).
    static let freePhotos = 5

    static let theme: Theme = Theme(
        accent: Palette.accent,
        accentSecondary: Palette.ink,
        onAccent: Palette.onAccent,
        fontDesign: .default,
        cornerRadius: Palette.radius,
        scanSymbol: "tag",
        surface: .elevated,
        buttonShape: .rounded,
        buttonFill: .solid,
        backdrop: .plain,
        headingWeight: .medium,
        layout: LayoutVariants(
            shell: .quiet,
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .comparison,
            discovery: .checklist,
            captureFrame: .corners,
            roadmap: .stepper,
            consent: .panel,
            profile: .list
        )
    )

    static let config = AppConfig(
        id: appID,
        displayName: "LimitBell",
        theme: theme,
        freeScans: freePhotos,
        subscriptions: SubscriptionConfig(
            yearlyID: "preiswacht.plus.yearly",
            monthlyID: "preiswacht.plus.monthly",
            trialDays: 7,
            sampleYearlyPrice: 12.99,
            sampleMonthlyPrice: 1.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/preiswacht/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/preiswacht/support.html")
        )
    )

    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "tag", text: T("paywall.b.unlimited"),
                           freeValue: "\(PriceRules.freeWatches)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "camera", text: T("paywall.b.photos"), freeValue: "\(freePhotos)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "clock.arrow.circlepath", text: T("paywall.b.background")),
            PaywallBenefit(systemImage: "arrow.uturn.backward", text: T("paywall.b.after"), freeValue: "✓"),
            PaywallBenefit(systemImage: "hand.raised", text: T("paywall.b.noads"), freeValue: "✓")
        ],
        symbol: "tag",
        freeNote: T("paywall.free", PriceRules.freeWatches, freePhotos)
    ) }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "tag", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "focus", title: T("q.focus.title"),
                kind: .choice([
                    OnboardingOption("tech", title: T("q.focus.tech"), systemImage: "desktopcomputer"),
                    OnboardingOption("home", title: T("q.focus.home"), systemImage: "sofa"),
                    OnboardingOption("kids", title: T("q.focus.kids"), systemImage: "figure.and.child.holdinghands"),
                    OnboardingOption("all", title: T("q.focus.all"), systemImage: "tag")
                ])
            )
        ]
    }

    /// Beispiel-Ergebnis, solange der Proxy nicht eingerichtet ist (Demo-Modus, Bildschirmfotos).
    static let demoResult: Data? = """
    {"is_offer": true, "product": "Kopfhörer WH-1000XM5, schwarz", "brand": "Sony", "shop": "Elektromarkt Mitte",
     "price": 299.0, "currency": "EUR", "old_price": 379.0, "url": "", "confidence": "high", "note": ""}
    """.data(using: .utf8)
}

/// Ergebnis des Auslesens (Schema in proxy/src/recipes/preiswacht.ts).
struct TagReading: Decodable, Equatable {
    var is_offer: Bool
    var product: String
    var brand: String
    var shop: String
    var price: Double
    var currency: String
    var old_price: Double
    var url: String
    var confidence: String
    var note: String

    var title: String {
        let b = brand.trimmingCharacters(in: .whitespaces)
        return b.isEmpty || product.localizedCaseInsensitiveContains(b) ? product : b + " " + product
    }
}
