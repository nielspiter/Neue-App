import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Bezahlseite, Fragebogen, Foto-KI.
/// Aufbau-Variante (Vorschlag, Abstand ≥ 7 von 15 zu jeder vergebenen Zeile in docs/VARIANTEN.md):
/// quiet · counter · rows · links · planThenMain · calm · checklist · none · stepper · outlined · block, solid · tinted ·
/// serif, heavy. Die Menüleiste ist eigen (Vorschlagen in der Mitte statt Kamera), deshalb `quiet` nur als Kennung.
enum AppRecipe {
    /// Kennung im Vermittlungs-Dienst (`proxy/src/recipes/verabredet.ts`): Echtheits-Prüfung und Foto-Rat.
    static let appID = "verabredet"

    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.accent,
            // Gleich wie der Akzent: So zeichnet der Kern nirgends einen Verlauf.
            accentSecondary: Palette.accent,
            onAccent: Palette.onAccent,
            fontDesign: .default,
            cornerRadius: 14,
            scanSymbol: "pencil",
            surface: .outlined,
            buttonShape: .rounded,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .quiet,
                onboardingProgress: .counter,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .checklist,
                captureFrame: .none,
                roadmap: .stepper,
                consent: .rows,
                profile: .list
            )
        )
        theme.system = .premium
        // Fragebogen und Bezahlseite in derselben Schrift und auf demselben Grund wie die App (Inter ist eine variable Datei).
        theme.typeface = Theme.Typeface(regular: "Inter", strong: "Inter")
        theme.page = Palette.paper
        return theme
    }()

    static var config: AppConfig { AppConfig(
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
        minimumAge: AgeRule.minimum,
        texts: CoreWording.table(AppLang.current)
    ) }

    /// Ehrlich: Ganz oben steht, dass es noch keine echten Mitglieder gibt. Bei sehr großer Schrift steht der Satz unter den
    /// Preisen statt darüber, damit der Preis ohne Blättern sichtbar bleibt.
    @MainActor static var paywall: PaywallContent {
        paywall(largeText: UIApplication.shared.preferredContentSizeCategory.isAccessibilityCategory)
    }

    static func paywall(largeText: Bool) -> PaywallContent {
        let free = T("paywall.free", Quota.freePlans, Quota.freeApplications)
        return PaywallContent(
            headline: T("paywall.headline", T("app.name")),
            subheadline: largeText ? nil : T("paywall.preview"),
            benefits: [
                PaywallBenefit(systemImage: "calendar.badge.plus", text: T("paywall.b.plans", Quota.plusPlans, Quota.freePlans)),
                PaywallBenefit(systemImage: "envelope", text: T("paywall.b.applications", Quota.plusApplications, Quota.freeApplications)),
                PaywallBenefit(systemImage: "camera", text: T("paywall.b.advice")),
                PaywallBenefit(systemImage: "equal.circle", text: T("paywall.b.noboost"))
            ],
            symbol: "circle.grid.2x1.fill",
            freeNote: largeText ? T("paywall.preview") + " " + free : free
        )
    }

    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                // Bild und Zeilen kommen aus `WelcomeHero` (über `onboardingHero`).
                kind: .info(systemImage: "circle.grid.2x1.fill", bullets: [])
            ),
            OnboardingQuestion(id: "birthYear", title: T("q.age.title"), subtitle: T("q.age.sub"), kind: .birthYear),
            OnboardingQuestion(
                id: "city", title: T("q.city.title"), subtitle: T("q.city.sub"),
                kind: .choice(Cities.all.map { OnboardingOption($0.id, title: $0.name, systemImage: "mappin") })
            ),
            OnboardingQuestion(
                id: "seeking", title: T("q.seeking.title"), subtitle: T("q.seeking.sub"),
                kind: .choice(Seeking.allCases.map { OnboardingOption($0.rawValue, title: T($0.titleKey)) })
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
            // Keine Vorprüfung auf dem iPhone: Deren „Neues Foto“ öffnet die Kamera des Kerns und schickte nur ein Bild ohne
            // die Profilfotos. Licht und Schärfe beurteilt die Foto-KI selbst.
            checksPhotoQuality: false,
            consentNote: T(mode == .verify ? "consent.note.verify" : "consent.note.advice"),
            startsWithFrontCamera: true,
            isFreeOfCharge: true,
            context: { ["mode": mode.rawValue, "photo_count": "\(photoCount)", "answer_language": AppLang.current] },
            capturePrivacyLine: T(mode == .verify ? "verify.privacy" : "advice.footer")
        )
    }
}

/// Grundstil „Doppelpunkt“: leicht und modern – Weiß, Jade als einziger Akzent, keine Schatten, feine offene Linien.
/// Dunkelmodus nach Verabredet-D3. Alle Farben nur hier.
enum Palette {
    static let accent = dynamic(0x007A5E, 0x3FD0A4)
    static let onAccent = dynamic(0xFFFFFF, 0x06201B)
    /// Zarte Fläche in der Akzentfarbe (gewählte Zustände, Hinweise). Text darauf: `ink`.
    static let soft = dynamic(0xE4F3EE, 0x17332A)
    static let ink = dynamic(0x17211F, 0xF2F5F4)
    static let sub = dynamic(0x586A65, 0x9AA8A3)
    static let hair = dynamic(0xE3EBE8, 0x2A3632)
    static let paper = dynamic(0xFFFFFF, 0x0E1412)
    static let card = dynamic(0xFFFFFF, 0x18211E)
    static let tint = dynamic(0xF3F8F6, 0x18211E)
    static let warn = dynamic(0xC2362B, 0xFF8A80)
    /// Kreise eines Plans, der nicht mehr offen ist.
    static let faint = dynamic(0xA9B6B1, 0x55645F)
    /// Man selbst, in Bild und Kreisen. Weiße Schrift darauf bleibt lesbar (mindestens 4,5:1).
    static let you = dynamic(0x007A5E, 0x148566)
    // Die Farben der anderen Personen (`PersonTint`); weiße Schrift darauf bleibt lesbar.
    static let ochre = hex(0x966010)
    static let blue = hex(0x3F6A9E)
    static let plum = hex(0x94508A)
    static let brick = hex(0xB0492F)
    static let olive = hex(0x66702A)
    /// Ecken von Karten und Feldern.
    static let radius: CGFloat = 14
    /// Ecken der Ortsbilder.
    static let pictureRadius: CGFloat = 20
    /// Linie (Leiste, Trenner) und Haarlinie.
    static let rule: CGFloat = 1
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
