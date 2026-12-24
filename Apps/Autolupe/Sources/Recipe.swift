import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Bezahlseite, Fragebogen, Rundgang.
/// Aussehen nach Platz 1 der Entwurfsrunde 14.12. (Grundstil „Prüfbericht“, `entwuerfe/theme-platz1.md`).
/// Werte zentral in `Style/Pruefbericht.swift`. Aufbau-Variante laut `SOLL.md` Abschnitt 6.
enum AppRecipe {
    /// Muss zur Kennung des Rezepts im Vermittler passen (`proxy/src/recipes/autolupe.ts`).
    static let appID = "autolupe"

    static let theme: Theme = {
        var theme = Theme(
            accent: Lupe.ac,
            accentSecondary: Lupe.ac,
            onAccent: Lupe.onAc,
            fontDesign: .default,
            cornerRadius: Lupe.radius,
            scanSymbol: "camera",
            surface: .filled,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .grouped,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .classic,
                onboardingProgress: .segments,
                onboardingOptions: .tiles,
                onboardingCentered: true,
                entry: .straightToScan,
                paywall: .calm,
                discovery: .checklist,
                captureFrame: .none,
                roadmap: .timeline,
                privacyLine: .belowShutter
            )
        )
        theme.system = .premium
        // Fragebogen und Bezahlseite auf demselben kühlen Grund wie das Profil; die weißen Karten heben sich davon ab.
        theme.page = Lupe.profileBg
        theme.accentInk = Lupe.ac
        return theme
    }()

    /// Neu gelesen bei jedem Sprachwechsel (`texts`).
    static var config: AppConfig { AppConfig(
        id: appID,
        displayName: "Rondaro",
        theme: theme,
        // Gratis ist genau eine vollständige Besichtigung; das regelt die App selbst (`GarageStore.isFree`).
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "autolupe.premium.yearly",
            monthlyID: "autolupe.premium.monthly",
            trialDays: 3,
            sampleYearlyPrice: 24.99,
            sampleMonthlyPrice: 6.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/autolupe/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/autolupe/support.html")
        ),
        texts: coreTexts
    ) }

    /// Eigene Wortlaute dieser App für Texte des Kerns (`core.<Schlüssel>`). Alle übrigen zeigt der Kern selbst in der
    /// gewählten Sprache (`CoreText.apply` in `AutolupeApp`).
    static var coreTexts: [String: String] {
        var texts: [String: String] = [:]
        for key in ownCoreKeys {
            let own = "core." + key
            texts[key] = T(own)
        }
        return texts
    }

    /// Kern-Texte, die hier etwas anderes sagen müssen: Die erste Besichtigung ist gratis, „Alles löschen“ nennt genau, was weg ist.
    static let ownCoreKeys = [
        "onboarding.price.nofree", "onboarding.price.nofree.trial", "onboarding.price.nofree.unknown", "settings.noFree",
        "settings.getPremium", "settings.delete.message", "settings.language", "paywall.restore", "paywall.terms",
    ]

    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: T("paywall.sub"),
            benefits: [
                PaywallBenefit(systemImage: "car.side", text: T("paywall.b.walks", Rules.dailyAnalysisCap), freeValue: "1", premiumValue: "✓"),
                PaywallBenefit(systemImage: "barcode", text: T("paywall.b.vin"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "list.bullet.clipboard", text: T("paywall.b.lists"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "rectangle.split.3x1", text: T("paywall.b.compare"), freeValue: "✓", premiumValue: "✓"),
                PaywallBenefit(systemImage: "doc.text", text: T("paywall.b.reports"), freeValue: "✓", premiumValue: "✓")
            ],
            // Kein großes Zeichen über der Überschrift: Der Satz steht für sich.
            symbol: "",
            freeNote: T("paywall.free")
        )
    }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "car.side", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(
                id: "seller", title: T("q.seller.title"), subtitle: T("q.seller.sub"),
                kind: .choice([
                    OnboardingOption("private", title: T("q.seller.private"), systemImage: "person"),
                    OnboardingOption("dealer", title: T("q.seller.dealer"), systemImage: "building.2"),
                    OnboardingOption("unknown", title: T("q.seller.unknown"), systemImage: "questionmark")
                ]),
                isSkippable: true
            )
        ]
    }

    /// Einstellungen für die Auswertung einer Station: bis zu vier Fotos (ein Hauptfoto, drei Zusatzfotos).
    static func scanConfig(station: StationID, car: Car?, isFree: Bool) -> ScanFlowConfig {
        let seller = OnboardingStore.load()["seller"] ?? ""
        return ScanFlowConfig(
            title: T("scan.title", station.number, station.title),
            tips: station.tipKeys.map { T($0) },
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3")],
            extraShots: [
                ExtraShot(title: T("scan.extra.1"), hint: T("scan.extra.hint")),
                ExtraShot(title: T("scan.extra.2"), hint: T("scan.extra.hint")),
                ExtraShot(title: T("scan.extra.3"), hint: T("scan.extra.hint"))
            ],
            // Lack, Spalten und Unterboden sind oft dunkel oder flächig: keine Ablehnung wegen „zu dunkel“.
            checksPhotoQuality: false,
            consentNote: T("scan.consent"),
            isFreeOfCharge: isFree,
            sendsFineDetail: station == .interior || station == .tires,
            context: {
                var ctx: [String: String] = [
                    "station": station.rawValue,
                    "station_name": station.promptName,
                    "answer_language": LupeLanguage.answerCode
                ]
                if let car {
                    if !car.name.isEmpty { ctx["car_model"] = String(car.name.prefix(80)) }
                    if let year = car.registrationYear { ctx["first_registration_year"] = String(year) }
                    if let km = car.mileageKm { ctx["listed_mileage_km"] = String(Int(km)) }
                }
                if !seller.isEmpty { ctx["seller_type"] = seller }
                return ctx
            },
            capturePrivacyLine: T("scan.privacy")
        )
    }
}
