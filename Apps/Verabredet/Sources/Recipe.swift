import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Bezahlseite, Fragebogen, Foto-KI.
/// Aufbau-Variante (Vorschlag, Abstand ≥ 7 von 15 zu jeder vergebenen Zeile in docs/VARIANTEN.md):
/// quiet · counter · rows · links · planThenMain · calm · checklist · none · stepper · outlined · capsule, solid. Die Menüleiste ist eigen (Vorschlagen in der Mitte statt Kamera), deshalb `quiet` nur als Kennung.
enum AppRecipe {
    /// Kennung im Vermittlungs-Dienst (`proxy/src/recipes/verabredet.ts`): Echtheits-Prüfung und Foto-Rat.
    static let appID = "verabredet"

    /// DER Schalter für den Verkauf von Plus. Solange es keine echten Mitglieder gibt, bleibt er aus: Mehr Anfragen nützen
    /// niemandem, wenn sie nur erfundene Personen erreichen. Die Plus-Seite sagt das offen. „Käufe wiederherstellen“ gibt es erst
    /// mit dem Verkauf: Vorher kann niemand etwas gekauft haben.
    /// Erst auf `true` stellen, wenn der Server läuft (Hürde H2) und die Abos bei Apple angelegt sind.
    static let plusIsForSale = false

    /// Wird Plus gerade verkauft? In der Entwickler-Fassung zeigt `-shotPlusOpen YES` die Seite, wie sie später aussieht.
    static var sellsPlus: Bool {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "shotPlusOpen") { return true }
        #endif
        return plusIsForSale
    }

    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.accent,
            // Gleich wie der Akzent: So zeichnet der Kern nirgends einen Verlauf.
            accentSecondary: Palette.accent,
            onAccent: Palette.onAccent,
            fontDesign: .default,
            cornerRadius: 20,
            scanSymbol: "plus",
            surface: .outlined,
            buttonShape: .capsule,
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

    /// Die erste Seite („Erst der Plan, dann die Person.“) kommt davor, siehe `WelcomePage`.
    static var questions: [OnboardingQuestion] {
        [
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

/// Grundstil „Zwei Kreise“: Weiß und kühles Grau, Jade als einziger Akzent, keine Schatten. Farbe kommt sonst nur aus den
/// Zeichnungen (Porträts und Orte). Alle Farben der Oberfläche stehen nur hier.
enum Palette {
    static let accent = dynamic(0x007565, 0x65DEB2)
    static let onAccent = dynamic(0xFFFFFF, 0x06251D)
    /// Zarte Fläche in der Akzentfarbe (heute in der Tagesleiste, eigene Nachricht). Text darauf: `ink`.
    static let soft = dynamic(0xE2F4EE, 0x17352D)
    static let ink = dynamic(0x13201D, 0xF1F5F4)
    /// Der dunkle Punkt der anderen Person in der Tagesleiste.
    static let ink2 = dynamic(0x2B3A3F, 0xC9D3D3)
    static let sub = dynamic(0x5C6A6D, 0xA0ADAE)
    static let hair = dynamic(0xE9EDEF, 0x273034)
    static let paper = dynamic(0xFFFFFF, 0x0E1214)
    /// Marken, Auswahlzeilen, Symbolknöpfe, fremde Nachrichten.
    static let card = dynamic(0xF5F7F9, 0x181E21)
    /// Der zweite Knopf hebt sich im Dunkeln etwas stärker ab als ein Feld.
    static let second = dynamic(0xF5F7F9, 0x20282C)
    /// Schalter aus.
    static let off = dynamic(0xDDE3E6, 0x3D484D)
    static let warn = dynamic(0xC2362B, 0xFF8A80)
    /// Kontur einer freien Wahlkapsel.
    static let line = dynamic(0xCBD4D7, 0x3D484D)
    /// Kontur eines Eingabefelds und Ring um eine nicht gewählte Auswahl.
    static let ring = dynamic(0x7F8D90, 0x7F8D90)

    static let margin: CGFloat = 20
    static let pictureRadius: CGFloat = 20
    static let smallPictureRadius: CGFloat = 18
    static let cardRadius: CGFloat = 20

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}

/// Städte des Beispiel-Dienstes mit ihren Stadtteilen. Die App fragt nie nach dem Standort; andere sehen Idee, Zeit und Stadtteil.
struct City: Identifiable, Hashable {
    let id: String
    let name: String
    /// Kennung der Zeitzone: Alle Termine dieser Stadt gelten in ihr.
    let zoneID: String
    let districts: [String]

    var timeZone: TimeZone { TimeZone(identifier: zoneID) ?? .current }

    /// Woche ab Montag, in der Zeitzone der Stadt.
    var calendar: Calendar {
        var cal = Quota.calendar
        cal.timeZone = timeZone
        return cal
    }

    /// „Ortszeit in Wien“, wenn die Uhr des iPhones zu diesem Zeitpunkt anders geht; sonst nichts.
    func timeNote(at date: Date, device: TimeZone = .current) -> String? {
        timeZone.secondsFromGMT(for: date) == device.secondsFromGMT(for: date) ? nil : T("time.city", name)
    }
}

enum Cities {
    static let vienna = City(id: "wien", name: "Wien", zoneID: "Europe/Vienna", districts: [
        "Innere Stadt", "Leopoldstadt", "Landstraße", "Wieden", "Margareten", "Mariahilf", "Neubau",
        "Josefstadt", "Alsergrund", "Favoriten", "Ottakring", "Währing", "Döbling"
    ])
    static let berlin = City(id: "berlin", name: "Berlin", zoneID: "Europe/Berlin", districts: [
        "Mitte", "Kreuzberg", "Neukölln", "Prenzlauer Berg", "Friedrichshain", "Schöneberg",
        "Charlottenburg", "Wedding", "Moabit"
    ])
    static let all = [vienna, berlin]

    static func city(_ id: String) -> City { all.first { $0.id == id } ?? vienna }
}
