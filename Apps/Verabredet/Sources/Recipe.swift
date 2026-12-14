import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Bezahlseite, Fragebogen, Foto-KI.
/// Aufbau-Variante (Vorschlag, Abstand ≥ 7 von 15 zu jeder vergebenen Zeile in docs/VARIANTEN.md):
/// quiet · counter · rows · links · planThenMain · comparison · checklist · none · stepper · outlined · block, solid · tinted ·
/// serif, heavy. Die Menüleiste ist eigen (Vorschlagen in der Mitte statt Kamera), deshalb `quiet` nur als Kennung.
enum AppRecipe {
    /// Kennung im Vermittlungs-Dienst (`proxy/src/recipes/verabredet.ts`): Echtheits-Prüfung und Foto-Rat.
    static let appID = "verabredet"

    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.accent,
            accentSecondary: Palette.accent,
            onAccent: Palette.onAccent,
            fontDesign: .serif,
            cornerRadius: 0,
            scanSymbol: "pencil",
            surface: .outlined,
            buttonShape: .block,
            buttonFill: .solid,
            backdrop: .tinted,
            headingWeight: .heavy,
            layout: LayoutVariants(
                shell: .quiet,
                onboardingProgress: .counter,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .planThenMain,
                paywall: .comparison,
                discovery: .checklist,
                captureFrame: .none,
                roadmap: .stepper
            )
        )
        theme.system = .premium
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: T("app.name"),
        theme: theme,
        // Echtheits-Prüfung ist immer frei, den Foto-Rat zählt die App selbst (1× im Monat gratis, `Quota`).
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "verabredet.plus.yearly",
            monthlyID: "verabredet.plus.monthly",
            trialDays: 0,
            sampleYearlyPrice: 59.99,
            sampleMonthlyPrice: 9.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/verabredet/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/verabredet/support.html")
        ),
        minimumAge: AgeRule.minimum
    )

    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline", T("app.name")),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "doc.text", text: T("paywall.b.plans"),
                           freeValue: "\(Quota.freePlans)", premiumValue: "\(Quota.plusPlans)"),
            PaywallBenefit(systemImage: "envelope", text: T("paywall.b.applications"),
                           freeValue: "\(Quota.freeApplications)", premiumValue: "\(Quota.plusApplications)"),
            PaywallBenefit(systemImage: "camera", text: T("paywall.b.advice"),
                           freeValue: T("paywall.advice.free"), premiumValue: T("paywall.advice.plus")),
            PaywallBenefit(systemImage: "checkmark.shield", text: T("paywall.b.verify"),
                           freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "arrow.up", text: T("paywall.b.noboost"),
                           freeValue: T("common.no"), premiumValue: T("common.no"))
        ],
        symbol: "cup.and.saucer",
        freeNote: T("paywall.free", Quota.freePlans, Quota.freeApplications)
    ) }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "cup.and.saucer", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3")])
            ),
            OnboardingQuestion(id: "birthYear", title: T("q.age.title"), subtitle: T("q.age.sub"), kind: .birthYear),
            OnboardingQuestion(
                id: "city", title: T("q.city.title"), subtitle: T("q.city.sub"),
                kind: .choice(Cities.all.map { OnboardingOption($0.id, title: $0.name, systemImage: "mappin") })
            ),
            OnboardingQuestion(
                id: "intent", title: T("q.intent.title"),
                kind: .choice([
                    OnboardingOption(Intent.serious.rawValue, title: T("intent.serious"), subtitle: T("intent.serious.sub")),
                    OnboardingOption(Intent.open.rawValue, title: T("intent.open"), subtitle: T("intent.open.sub"))
                ])
            )
        ]
    }

    enum CheckMode: String {
        case verify
        case advice = "photo_advice"
    }

    /// Foto-KI über den Analyse-Ablauf des Kerns. Die Fotos kommen immer schon fertig mit (`presetImages`):
    /// Echtheits-Prüfung = Selfie + bis zu 3 Profilfotos, Foto-Rat = bis zu 4 Profilfotos.
    static func checkConfig(_ mode: CheckMode, photoCount: Int) -> ScanFlowConfig {
        ScanFlowConfig(
            title: mode == .verify ? T("verify.title") : T("advice.title"),
            tips: mode == .verify ? [T("verify.tip1"), T("verify.tip2"), T("verify.tip3")] : [T("advice.tip1")],
            analyzingSteps: mode == .verify
                ? [T("verify.step1"), T("verify.step2"), T("verify.step3")]
                : [T("advice.step1"), T("advice.step2")],
            consentNote: T("consent.note"),
            startsWithFrontCamera: true,
            isFreeOfCharge: true,
            context: { ["mode": mode.rawValue, "photo_count": "\(photoCount)"] },
            capturePrivacyLine: T("verify.privacy")
        )
    }
}

/// Grundstil „Programmheft“ (Platz 1 aller Bildschirme, `entwuerfe/bewertung.md`): Flaschengrün für Zusagen,
/// Leuchtmarker-Gelb nur für das, was diese Woche zählt, kühles Grau als Papier, 0-px-Ecken, Haarlinien, keine Schatten.
/// Alle Farben nur hier.
enum Palette {
    static let accent = dynamic(0x0B6E4F, 0x4FC79A)
    static let onAccent = dynamic(0xFFFFFF, 0x06140F)
    /// Leuchtmarker. Text darauf immer dunkel (`onMarker`), auch im Dunkelmodus.
    static let marker = dynamic(0xFFE03A, 0xFFE03A)
    static let onMarker = hex(0x101214)
    static let ink = dynamic(0x101214, 0xEEF0F1)
    static let sub = dynamic(0x50565D, 0xA9B0B7)
    static let hair = dynamic(0xC8CDD2, 0x3A3F45)
    static let paper = dynamic(0xEEF0F1, 0x101214)
    static let card = dynamic(0xFFFFFF, 0x1A1D20)
    static let tint = dynamic(0xE2EFE9, 0x16332A)
    static let warn = dynamic(0xB3261E, 0xFF8A80)
    /// Dicke Linie (Kopflinie, Rahmen) und Haarlinie.
    static let rule: CGFloat = 2
    static let hairline: CGFloat = 1

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }

    static func hex(_ v: UInt32) -> Color {
        Color(red: Double((v >> 16) & 0xFF) / 255, green: Double((v >> 8) & 0xFF) / 255, blue: Double(v & 0xFF) / 255)
    }
}

/// Städte des Beispiel-Dienstes mit ihren Stadtteilen (nur Stadtteil wird je gezeigt, nie ein genauer Ort).
struct City: Identifiable, Hashable {
    let id: String
    let name: String
    let districts: [String]
}

enum Cities {
    static let vienna = City(id: "wien", name: "Wien", districts: [
        "Innere Stadt", "Leopoldstadt", "Landstraße", "Wieden", "Margareten", "Mariahilf", "Neubau",
        "Josefstadt", "Alsergrund", "Favoriten", "Ottakring", "Währing", "Döbling"
    ])
    static let berlin = City(id: "berlin", name: "Berlin", districts: [
        "Mitte", "Kreuzberg", "Neukölln", "Prenzlauer Berg", "Friedrichshain", "Schöneberg",
        "Charlottenburg", "Wedding", "Moabit"
    ])
    static let all = [vienna, berlin]

    static func city(_ id: String) -> City { all.first { $0.id == id } ?? vienna }
}
