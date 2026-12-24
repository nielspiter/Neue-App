import SwiftUI
import PhotoCore

/// Das „Rezept“ dieser App: alles, was sie vom Kern unterscheidet.
/// Notenpult: Notenblatt fotografieren → Übeplan in Abschnitten → üben mit Metronom, Tempo-Leiter und Stimmgerät.
/// Datenblatt: Zur Auswertung gehen die Fotos der Noten (bis zu vier Seiten), falls angegeben Instrument, Niveau und der Satz aus
/// dem Beschreibungsfeld, dazu Sprache, Land und eine zufällige Kennung (Kern). Tagebuch, Aufnahmen, Stimmgerät und Metronom bleiben auf dem iPhone.
enum AppRecipe {
    static let appID = "sheetmusic"

    /// Ohne Abo: ein eigenes Stück (das Beispielstück zählt nicht).
    static let freePieces = 1

    /// Aussehen der Kern-Bausteine, die NotaVolta noch benutzt (Kamera, Zustimmung, Auswertung). Einstieg, Menüleiste, Profil und
    /// Bezahlseite sind eigene Seiten. Farben und Ecken kommen aus `NotenpultStyle`.
    static let theme: Theme = {
        var theme = Theme(
            accent: Stil.accentFill,
            accentSecondary: Stil.accent,
            onAccent: Stil.onAccent,
            fontDesign: Stil.titleDesign,
            cornerRadius: Stil.corner,
            scanSymbol: "music.note",
            surface: .outlined,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: Stil.titleWeight,
            layout: LayoutVariants(
                shell: .quiet,
                onboardingProgress: .counter,
                onboardingOptions: .rows,
                onboardingCentered: false,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .checklist,
                captureFrame: .portrait,
                roadmap: .timeline,
                consent: .rows,
                privacyLine: .belowTitle,
                profile: .list
            )
        )
        theme.system = .premium
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "NotaVolta",
        theme: theme,
        freeScans: 1,
        subscriptions: SubscriptionConfig(
            yearlyID: "notenpult.premium.yearly",
            monthlyID: "notenpult.premium.monthly",
            // Kein Wochenabo (Messlatte Nr. 23).
            weeklyID: nil,
            trialDays: 7,
            // Nur Beispielpreise für Bildschirmfotos (SOLL.md Abschnitt 4, Annahme bis zur Preis-Entscheidung).
            sampleYearlyPrice: 29.99,
            sampleMonthlyPrice: 4.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/notenpult/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/notenpult/support.html")
        ),
        minimumAge: nil,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: false
    )

    /// Ehrliche Bezahlseite: nur, was Plus wirklich dazu gibt; alles andere steht im Satz darunter als gratis.
    static var paywall: PaywallContent {
        PaywallContent(
            headline: T("paywall.headline"),
            subheadline: nil,
            benefits: [
                PaywallBenefit(systemImage: "music.note.list", text: T("paywall.b.pieces"), freeValue: "\(freePieces)", premiumValue: "∞"),
                PaywallBenefit(systemImage: "calendar", text: T("paywall.b.plan")),
                PaywallBenefit(systemImage: "waveform", text: T("paywall.b.compare"))
            ],
            symbol: "music.note",
            freeNote: T("paywall.free")
        )
    }

    static func scanConfig() -> ScanFlowConfig {
        ScanFlowConfig(
            title: T("scan.title"),
            tips: [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")],
            analyzingSteps: [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")],
            descriptionPrompt: T("scan.describe"),
            extraShots: [
                ExtraShot(title: T("scan.extra.2"), hint: T("scan.extra.hint")),
                ExtraShot(title: T("scan.extra.3"), hint: T("scan.extra.hint")),
                ExtraShot(title: T("scan.extra.4"), hint: T("scan.extra.hint"))
            ],
            // Notenköpfe und Taktzahlen sind klein: schärfer hochladen.
            sendsFineDetail: true,
            context: { context() },
            capturePrivacyLine: T("scan.privacy")
        )
    }

    /// Was die App dem Foto mitgibt: Instrument und Niveau aus Einstieg und Profil. Sprache, Land und Kennung ergänzt der Kern.
    static func context(defaults: UserDefaults = .standard) -> [String: String] {
        var values: [String: String] = [:]
        if let instrument = Instrument(rawValue: defaults.string(forKey: Instrument.key) ?? "") {
            values["instrument"] = instrument.aiName
        }
        if let level = defaults.string(forKey: levelKey), !level.isEmpty {
            values["level"] = level
        }
        return values
    }

    static let levelKey = "profile.level"
    static let minutesKey = "profile.minutes"
}

/// Instrument des Nutzers (für die Auswertung und die Texte). Jedes Instrument ist willkommen.
enum Instrument: String, CaseIterable, Identifiable {
    case piano, guitar, violin, cello, flute, clarinet, saxophone, trumpet, recorder, voice, other

    static let key = "profile.instrument"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .piano: return T("instrument.piano")
        case .guitar: return T("instrument.guitar")
        case .violin: return T("instrument.violin")
        case .cello: return T("instrument.cello")
        case .flute: return T("instrument.flute")
        case .clarinet: return T("instrument.clarinet")
        case .saxophone: return T("instrument.saxophone")
        case .trumpet: return T("instrument.trumpet")
        case .recorder: return T("instrument.recorder")
        case .voice: return T("instrument.voice")
        case .other: return T("instrument.other")
        }
    }

    /// Englischer Name für die Auswertung (das Rezept schreibt trotzdem in der Sprache des Nutzers).
    var aiName: String {
        switch self {
        case .voice: return "voice / choir"
        case .other: return "other instrument"
        default: return rawValue
        }
    }
}
