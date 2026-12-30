import SwiftUI
import UIKit
import PhotoCore

/// Rezept der App: Aussehen, Abos, Bezahlseite, Fragebogen.
/// Aussehen nach Projektstandard Design (koordination/DESIGN_STANDARD.md): Weiß bzw. echtes Dunkel, feine Linien,
/// Indigo als einziger Akzent, Gold nur für Gelesenes; Systemschrift (SF Pro) für alles, Literata nur für den Bibeltext (`AppFont`).
enum AppRecipe {
    /// Keine KI, kein Proxy-Rezept: die Kennung dient nur dem Kern (Speicher-Schlüssel, Bezahlseite).
    static let appID = "bibelglaube"

    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.accent,
            accentSecondary: Palette.accent,
            onAccent: Palette.onAccent,
            fontDesign: .default,
            cornerRadius: 16,
            scanSymbol: "book.fill",
            surface: .outlined,
            buttonShape: .rounded,
            buttonFill: .solid,
            backdrop: .plain,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .classic,
                // Zähler in der Mitte: Der Balken des Kerns beginnt erst rechts neben dem Platz für „Zurück“ und stünde schief zur Überschrift.
                onboardingProgress: .counter,
                onboardingOptions: .rows,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .none,
                roadmap: .timeline,
                consent: .rows,
                privacyLine: .belowTitle
            )
        )
        theme.system = .premium
        // Derselbe Grund wie auf den eigenen Seiten, auch im Dunkeln.
        theme.page = Palette.paper
        return theme
    }()

    /// Wird bei jedem Sprachwechsel neu gelesen, damit auch die Texte des Kerns (Bezahlseite, Datenschutz) mitwechseln.
    static var config: AppConfig { AppConfig(
        id: appID,
        displayName: "Lucevia",
        theme: theme,
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "bibelglaube.premium.yearly",
            monthlyID: "bibelglaube.premium.monthly",
            trialDays: 7,
            sampleYearlyPrice: 24.99,
            sampleMonthlyPrice: 3.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/bibelglaube/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/bibelglaube/support.html")
        ),
        // Es gibt keinen KI-Dienst (`usesAI: false`); damit der Kern nirgends einen fremden nennt, steht hier die App selbst.
        aiService: AIService(name: "Lucevia", privacy: URL(string: "https://nielspiter.github.io/Neue-App/bibelglaube/privacy.html")!),
        texts: coreTexts(),
        usesAI: false
    ) }

    /// Kern in der Sprache der App: Texte, Datum und Zahlen. Vor dem Zeichnen und nach jedem Sprachwechsel aufrufen.
    @MainActor
    static func makeCore() -> CoreServices {
        let language = AppLang.current
        CoreText.apply(language: language, overrides: coreTexts(language))
        let core = CoreServices(config: config, paywall: paywall)
        // Das Startargument `-showPaywall` (nur Bildschirmfotos) öffnet sonst die Seite des Kerns; hier zeigt `RootView` die eigene.
        core.isPaywallPresented = false
        return core
    }

    /// Eigene Wortlaute für Kern-Texte, die von Fotos und Auswertungen sprechen (Schlüssel „core.<Kern-Schlüssel>“).
    static let ownCoreKeys = [
        "settings.privacy.title", "settings.privacy.body", "settings.consent.none", "settings.consent.withdraw", "consent.privacyOf",
        "settings.delete.message", "settings.noFree", "settings.getPremium", "settings.getPremium.card", "settings.language",
        "settings.premiumActive", "trial.today.detail", "paywall.unavailable", "settings.cancel.help", "settings.cancel.helpFree",
        "onboarding.price.nofree", "onboarding.price.nofree.trial", "onboarding.price.nofree.unknown"
    ]

    /// Der Halbsatz nach dem letzten Komma („spätestens 24 Stunden vor Ablauf.“) bricht nicht um und steht so ganz in der letzten Zeile.
    /// Ist er dafür zu lang, bleiben nur die letzten drei Wörter zusammen.
    static func keepLastClauseTogether(_ text: String, most: Int = 46) -> String {
        if let comma = text.lastIndex(of: ",") {
            let start = text.index(after: comma)
            let clause = text[start...].drop { $0 == " " }
            if !clause.isEmpty && clause.count <= most { return String(text[..<start]) + " " + String(clause).unbroken }
        }
        var words = text.split(separator: " ", omittingEmptySubsequences: false).map(String.init)
        guard words.count > 3 else { return text.unbroken }
        let end = words.suffix(3).joined(separator: "\u{00A0}")
        words.removeLast(3)
        return (words + [end]).joined(separator: " ")
    }

    /// Alle Kern-Texte in der Sprache der App. Die Datei des Kerns wird gelesen, damit das Abo überall
    /// „Lucevia Plus“ heißt statt „Premium“.
    static func coreTexts(_ language: String = AppLang.current) -> [String: String] {
        var texts: [String: String] = [:]
        if let core = Bundle.main.url(forResource: "PhotoCore_PhotoCore", withExtension: "bundle").flatMap(Bundle.init(url:)),
           let url = core.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language),
           let all = NSDictionary(contentsOf: url) as? [String: String] {
            // Das Abo heißt in dieser App überall „Lucevia Plus“.
            texts = all.mapValues { $0.replacingOccurrences(of: "Premium", with: "Lucevia Plus") }
        }
        for key in ownCoreKeys { texts[key] = keepLastWordsTogether(T("core.\(key)")) }
        return texts
    }

    /// Geschütztes Leerzeichen vor dem letzten Wort: Es steht nie allein in der letzten Zeile.
    static func keepLastWordsTogether(_ text: String) -> String {
        guard let gap = text.lastIndex(of: " ") else { return text }
        return text.replacingCharacters(in: gap...gap, with: "\u{00A0}")
    }

    static var paywall: PaywallContent { PaywallContent(
        headline: T("paywall.headline"),
        subheadline: keepLastWordsTogether(T("paywall.sub")),
        benefits: [
            PaywallBenefit(systemImage: "book", text: T("paywall.b.read"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "calendar", text: T("paywall.b.plans"), freeValue: "1", premiumValue: "∞"),
            PaywallBenefit(systemImage: "note.text", text: T("paywall.b.notes"), freeValue: "\(FreeLimits.notes)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "hands.sparkles", text: T("paywall.b.prayers"), freeValue: "\(FreeLimits.prayers)", premiumValue: "∞"),
            PaywallBenefit(systemImage: "square.and.arrow.up", text: T("paywall.b.export"))
        ],
        symbol: "book.closed",
        freeNote: T("paywall.free")
    ) }

    /// Sehr große Schrift: Die Zeichen wachsen über ihren festen Platz im Kern hinaus und stießen an den Text. Dann stehen nur die Worte da,
    /// die dasselbe sagen und so mehr Breite haben.
    static func withoutSymbols(_ questions: [OnboardingQuestion]) -> [OnboardingQuestion] {
        questions.map { (question: OnboardingQuestion) -> OnboardingQuestion in
            guard case .choice(let options) = question.kind else { return question }
            let plain: [OnboardingOption] = options.map {
                OnboardingOption($0.id, title: $0.title, subtitle: $0.subtitle, isExclusive: $0.isExclusive)
            }
            return OnboardingQuestion(id: question.id, title: question.title, subtitle: question.subtitle, kind: .choice(plain),
                                      isSkippable: question.isSkippable, isVisible: question.isVisible)
        }
    }

    /// Drei freiwillige Fragen unter „Pläne“ (`PlanFinder`): Sie bestimmen Planvorschlag und Erinnerung.
    static var questions: [OnboardingQuestion] {
        [
            OnboardingQuestion(
                id: "experience", title: T("q.experience.title"),
                kind: .choice([
                    OnboardingOption("new", title: T("q.experience.new"), systemImage: "leaf"),
                    OnboardingOption("sometimes", title: T("q.experience.sometimes"), systemImage: "book"),
                    OnboardingOption("daily", title: T("q.experience.daily"), systemImage: "sun.max")
                ])
            ),
            OnboardingQuestion(
                id: "minutes", title: T("q.minutes.title"),
                kind: .choice([
                    OnboardingOption("5", title: T("q.minutes.5")),
                    OnboardingOption("10", title: T("q.minutes.10")),
                    OnboardingOption("20", title: T("q.minutes.20"))
                ])
            ),
            OnboardingQuestion(
                id: "time", title: T("q.time.title"), subtitle: T("q.time.sub"),
                kind: .choice([
                    OnboardingOption("morning", title: T("q.time.morning"), systemImage: "sunrise"),
                    OnboardingOption("noon", title: T("q.time.noon"), systemImage: "sun.max"),
                    OnboardingOption("evening", title: T("q.time.evening"), systemImage: "moon"),
                    OnboardingOption("none", title: T("q.time.none"))
                ])
            )
        ]
    }

    /// Vorschlag für den ersten Plan aus dem Fragebogen.
    static func suggestedPlan(_ answers: OnboardingAnswers) -> ReadingPlan {
        let id: String
        switch (answers["experience"], answers["minutes"]) {
        // Umfang am Tag: anfang5, markus16 und johannes21 je ein Kapitel, evangelien40 gut zwei, nt90 drei, psalmen30 fünf Psalmen.
        case ("new", "20"): id = "markus16"
        case ("new", _): id = "anfang5"
        case (_, "20"): id = "nt90"
        case ("daily", "5"): id = "johannes21"
        case ("daily", _): id = "evangelien40"
        case (_, "5"): id = "markus16"
        default: id = "psalmen30"
        }
        return PlanCatalog.plan(id) ?? PlanCatalog.all[0]
    }

    /// Ein weiterer Plan aus denselben Antworten, aber ohne die Frage nach der Erinnerung: Die eingestellte bleibt, wie sie ist.
    static var furtherQuestions: [OnboardingQuestion] { questions.filter { $0.id != "time" } }

    /// Vorschlag, wenn schon Pläne begonnen wurden: der passende, sonst der noch unbekannte, der ihm in der Länge am nächsten kommt.
    static func suggestedPlan(_ answers: OnboardingAnswers, known: Set<String>) -> ReadingPlan {
        let wanted = suggestedPlan(answers)
        guard known.contains(wanted.id) else { return wanted }
        return PlanCatalog.byLength.filter { !known.contains($0.id) }.min { abs($0.length - wanted.length) < abs($1.length - wanted.length) } ?? wanted
    }

    /// Erinnerungszeit aus dem Fragebogen (`nil` = keine Erinnerung).
    static func reminderTime(_ answers: OnboardingAnswers) -> (hour: Int, minute: Int)? {
        switch answers["time"] {
        case "morning": return (7, 0)
        case "noon": return (12, 30)
        case "evening": return (20, 30)
        default: return nil
        }
    }

    /// Merkt die gewählte Erinnerung; geplant wird sie danach von `ReminderPlanner.refresh`. „Ohne Erinnerung“ schaltet eine früher
    /// gewählte auch wirklich aus.
    static func applyReminder(_ answers: OnboardingAnswers, defaults: UserDefaults = .standard) {
        let time = reminderTime(answers)
        if let time {
            defaults.set(time.hour, forKey: Prefs.reminderHourKey)
            defaults.set(time.minute, forKey: Prefs.reminderMinuteKey)
        }
        ReminderPlanner.set(time != nil, defaults: defaults)
    }
}

/// Farben nach Projektstandard Design (14.12. 23:25): weißer bzw. echt dunkler Grund, feine Linien, Indigo als einziger Akzent,
/// Gold nur für Gelesenes. Frühere Laudes-Werte: entwuerfe/frage-entwuerfe.json. Kontrast nach WCAG, gerechnet:
/// hell ink/paper 16,3:1, muted/paper 8,2:1, accent/paper 8,7:1; dunkel ink/paper 15,5:1, muted/paper 8,9:1, accent/paper 7,4:1.
enum Palette {
    /// Grund (--bg).
    static let paper = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Flächen wie Menüleiste und Kalenderblatt (--card).
    static let card = dynamic(0xF4F5F8, 0x191A20)
    /// Schrift (--fg).
    static let ink = dynamic(0x111318, 0xF2F3F5)
    /// Nebentext (--mute).
    static let muted = dynamic(0x5B6170, 0xA1A6B3)
    /// Haarlinien (--line).
    static let line = dynamic(0xE6E8ED, 0x26272E)
    /// Leere Kreise und Ränder von Auswahlfeldern (3,1:1 auf Weiß, 6,3:1 auf Dunkel).
    static let ring = dynamic(0x8A93A3, 0x8A93A3)
    /// Platzhalter und Kleingedrucktes (4,8:1 auf Weiß, 8,1:1 auf Dunkel).
    static let hint = dynamic(0x6B7280, 0xA1A6B3)
    /// Karten der Einstellungen.
    /// Nur „Alle Daten löschen“.
    static let danger = dynamic(0xB3261E, 0xFF8A80)
    /// Leerer Teil von Balken (Schrift 14 % auf Grund).
    static let track = dynamic(0xE5E7EB, 0x2A2B33)
    /// Indigo (--ac).
    static let accent = dynamic(0x2D3A9E, 0x8E9BFF)
    /// Schrift auf Indigo (--onac).
    static let onAccent = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Ungelesenes Blatt als Fläche.
    static let leaf = dynamic(0xF1F2F6, 0x24262E)
    /// Gold: heißt überall „gelesen“, nie etwas anderes und nie für Text.
    static let gold = dynamic(0xFFD05A, 0xF2C04F)
    /// Schrift und Haken auf Gold (10:1).
    static let onGold = dynamic(0x111318, 0x0B0B0F)
    /// Gewählter, vorgelesener oder angesprungener Vers: ruhiges Grau, damit er nie wie eine Markierung aussieht.
    static let selection = dynamic(0xE5E7EC, 0x33353F)
    /// Zeile „Weiterlesen“ und Plan-Hinweis (Indigo 10 % auf Grund).
    static let tint = dynamic(0xEEF0FA, 0x1A1C33)

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}

/// Markierfarben: kühle, helle Töne auf dem hellen Grund, gedämpft im Dunkeln (Schrift darauf jeweils über 8:1). Kein Gelb: Gelb und
/// Gold heißen in dieser App nur „gelesen“.
enum MarkColor {
    static let all: [Color] = [
        Palette.dynamic(0xBFE8EE, 0x17434B),
        Palette.dynamic(0xCFEAD9, 0x1F4431),
        Palette.dynamic(0xD3DCF8, 0x2A3568),
        Palette.dynamic(0xF9D6E0, 0x552A3D),
        Palette.dynamic(0xE3D8F8, 0x41325F)
    ]
    /// Dieselben Farben kräftiger, für die Farbpunkte in Listen und die Reiter an der Bibel.
    private static let tabs: [Color] = [
        Palette.dynamic(0x1C93A3, 0x5CC3CF),
        Palette.dynamic(0x3E9E6C, 0x6FBF93),
        Palette.dynamic(0x5566D6, 0x8E9BFF),
        Palette.dynamic(0xCF5E84, 0xE58AA8),
        Palette.dynamic(0x8A66CC, 0xB49BEB)
    ]
    /// -1 (Notiz oder Lesezeichen ohne Farbe) ist grau: Blau heißt „jetzt dran“.
    static func tab(_ index: Int) -> Color { index < 0 ? Palette.muted : tabs[min(index, tabs.count - 1)] }
    static let nameKeys = ["color.turquoise", "color.green", "color.blue", "color.pink", "color.violet"]
}
