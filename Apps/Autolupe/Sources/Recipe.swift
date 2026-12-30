import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Texte des Kerns, Rundgang.
/// Farben und Schriften zentral in `Style/Stil.swift`. Einstieg, Bezahlseite und Profil sind eigene Seiten (`Views/`).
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
        // Zustimmung und Kamera-Ablauf des Kerns auf demselben Grund wie die eigenen Seiten.
        theme.page = Lupe.bg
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
        texts: coreTexts,
        // Sicherheit am Auto: Auch für dasselbe Foto wird immer neu gefragt, keine Antwort bleibt aufgehoben.
        reusesAnswers: false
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

    /// Kern-Texte, die hier etwas anderes sagen müssen: „Alles löschen“ nennt genau, was weg ist, und ohne KI-Adresse steht dort, dass nichts verschickt wurde.
    static let ownCoreKeys = ["settings.delete.message", "settings.language", "paywall.restore", "paywall.terms", "error.notConfigured"]

    /// Inhalt für die Bezahlseite des Kerns. Gezeigt wird überall `LupePaywall`; der Kern verlangt ihn beim Anlegen der Dienste.
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: "",
            benefits: [PaywallBenefit(systemImage: "car.side", text: T("paywall.b.walks", Rules.carsPerDay, Rules.dailyAnalysisCap))],
            symbol: "",
            freeNote: T("paywall.free.label") + " " + T("paywall.free")
        )
    }

    /// Beispiel-Ergebnis nur für automatische Bildschirmfotos (`-shotScan`). Sonst nie: Ohne Adresse des KI-Dienstes stünde es als
    /// Ergebnis unter dem eigenen Foto.
    static func demoResult(isShot: Bool) -> Data? { isShot ? StationAnalysis.demoJSON : nil }

    /// Schwärzen vor dem Senden anbieten: überall, wo ein Kennzeichen im Bild sein kann. Gesucht wird nichts, deshalb verspricht der
    /// Text auch nichts. Die Fahrgestellnummer hat einen eigenen Scan, der das iPhone nie verlässt.
    static func redaction(for station: StationID) -> RedactionConfig? {
        guard UserDefaults.standard.object(forKey: redactKey) as? Bool ?? true, station.mayShowPlate else { return nil }
        return RedactionConfig(keywords: [], hint: T("scan.redact.hint"))
    }

    /// Profil: „Kennzeichen vor dem Senden schwärzen“, ab Werk an.
    static let redactKey = "al.redact"

    /// Kilometer laut Inserat für die Auswertung. Unsinnige Eingaben (zwanzig Ziffern) gehen nicht mit; `Int` stürzte daran ab.
    static func listedMileage(_ km: Double) -> String? {
        (0...10_000_000).contains(km) ? String(Int(km)) : nil
    }

    /// Einstellungen für die Auswertung einer Station: bis zu vier Fotos (ein Hauptfoto, drei Zusatzfotos).
    static func scanConfig(station: StationID, car: Car?, isFree: Bool) -> ScanFlowConfig {
        let seller = OnboardingStore.load()["seller"] ?? ""
        return ScanFlowConfig(
            title: T("scan.title", station.number, station.title),
            tips: station.tipKeys.map { T($0) },
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3")],
            extraShots: [
                // Ein Foto zeigt fast immer nur eine Achse.
                station == .tires ? ExtraShot(title: T("scan.extra.rear"), hint: T("tip.tires.1")) : ExtraShot(title: T("scan.extra.1"), hint: T("scan.extra.hint")),
                ExtraShot(title: T("scan.extra.2"), hint: T("scan.extra.hint")),
                ExtraShot(title: T("scan.extra.3"), hint: T("scan.extra.hint"))
            ],
            // Lack, Spalten und Unterboden sind oft dunkel oder flächig: keine Ablehnung wegen „zu dunkel“.
            checksPhotoQuality: false,
            consentNote: T("scan.consent"),
            isFreeOfCharge: isFree,
            sendsFineDetail: station == .interior || station == .tires,
            redaction: redaction(for: station),
            context: {
                var ctx: [String: String] = [
                    "station": station.rawValue,
                    "station_name": station.promptName,
                    "answer_language": LupeLanguage.answerCode
                ]
                if let car {
                    if !car.name.isEmpty { ctx["car_model"] = String(car.name.prefix(80)) }
                    if let year = car.registrationYear { ctx["first_registration_year"] = String(year) }
                    if let km = car.mileageKm, let listed = listedMileage(km) { ctx["listed_mileage_km"] = listed }
                }
                if !seller.isEmpty { ctx["seller_type"] = seller }
                return ctx
            },
            capturePrivacyLine: T("scan.privacy")
        )
    }
}

extension StationID {
    /// Kann hier ein Kennzeichen im Bild sein? Alle Außenstationen und der Kofferraum; nicht Motorraum, Innenraum und Reifen.
    var mayShowPlate: Bool { ![StationID.engine, .interior, .tires].contains(self) }
}
