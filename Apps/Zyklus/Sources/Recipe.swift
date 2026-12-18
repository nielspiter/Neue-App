import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Calendula (Ordner Zyklus) ist ein reines Tagebuch: keine Fotos, keine KI, kein Server, kein Konto. Nichts verlässt das iPhone,
/// außer die Nutzerin teilt den Bericht selbst.
enum AppRecipe {
    static let appID = "zyklus"

    /// Stil „Calendula hell“ (Entwürfe v3, entwuerfe/v3/stil.json; Projektstandard Design 14.12.2026): kühles Hellgrau,
    /// weiße Karten mit Radius 20 und sehr leichtem Schatten, Systemschrift, Hauptknopf in Pillenform. Koralle ist die
    /// einzige Handlungsfarbe (Blindtest v6, 18.12.): Der Kern bekommt die Handlungs-Koralle als Akzent, damit Weiter,
    /// „+“, gewählter Reiter und Bezahl-Knopf Koralle statt Schwarz sind.
    /// Aufbau-Variante (SOLL.md Nr. 11): floating · counter · tiles · mittig · planThenMain · calm · calm · none · cards ·
    /// filled · capsule, solid · grouped · default, semibold.
    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.action,
            accentSecondary: Palette.coralText,
            onAccent: Palette.onAction,
            fontDesign: .default,
            cornerRadius: 20,
            scanSymbol: "plus",
            surface: .filled,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .grouped,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .floating,
                onboardingProgress: .counter,
                onboardingOptions: .tiles,
                onboardingCentered: true,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .none,
                roadmap: .cards
            )
        )
        theme.system = .premium
        return theme
    }()

    static let config = AppConfig(
        id: appID,
        displayName: "Calendula",
        theme: theme,
        // Keine Foto-Auswertungen: eintragen ist immer gratis.
        freeScans: 0,
        subscriptions: SubscriptionConfig(
            yearlyID: "zyklus.premium.yearly",
            monthlyID: "zyklus.premium.monthly",
            // Bewusst kein Wochenabo (Messlatte Nr. 23).
            weeklyID: nil,
            trialDays: 7,
            sampleYearlyPrice: 35.99,
            sampleMonthlyPrice: 6.99
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/zyklus/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/zyklus/support.html")
        ),
        minimumAge: 16,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: true,
        // Eigene Wortwahl für Kern-Texte (Blindtest v7, Bezahlseite): überall „gratis“ wie auf der Tarif-Karte, und der
        // Abbuchungstag steht nur noch einmal (im Kleingedruckten unter dem Knopf), nicht zusätzlich als eigene Zeile.
        texts: [
            "paywall.calm.cancel": T("paywall.cancel"),
            "paywall.cta.trial": T("paywall.ctaTrial"),
            "paywall.calm.charge": T("paywall.charge")
        ]
    )

    static let paywall = PaywallContent(
        headline: T("paywall.headline"),
        subheadline: T("paywall.sub"),
        benefits: [
            PaywallBenefit(systemImage: "drop", text: T("paywall.b.log"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "calendar", text: T("paywall.b.forecast"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "doc.text", text: T("paywall.b.report3"), freeValue: "✓", premiumValue: "✓"),
            PaywallBenefit(systemImage: "chart.bar", text: T("paywall.b.patterns"), premiumValue: "✓"),
            PaywallBenefit(systemImage: "doc.richtext", text: T("paywall.b.reportAll"), premiumValue: "✓")
        ],
        // Blüte (Calendula = Ringelblume) statt Kalender-Symbol (Blindtest 15.12.).
        symbol: "chart.bar.doc.horizontal",
        freeNote: T("paywall.free")
    )

    static let badges: [Badge] = [
        Badge(id: "first", title: T("badge.first"), detail: T("badge.first.d"), systemImage: "drop.fill"),
        Badge(id: "cycle", title: T("badge.cycle"), detail: T("badge.cycle.d"), systemImage: "arrow.triangle.2.circlepath"),
        Badge(id: "report", title: T("badge.report"), detail: T("badge.report.d"), systemImage: "doc.text.fill")
    ]

    /// Fragebogen: Begrüßung mit Grenzen, Ziel, übliche Längen, Geburtsjahr (ab 16).
    static var questions: [OnboardingQuestion] {
        [
            // Begrüßung mit App-Namen, drei Zeilen mit eigenen Symbolen statt Haken-Liste und dem Hinweis „nicht zur
            // Verhütung“ als kleiner Fußtext über dem Knopf (Blindtest 15.12.). Bild „Begruessung“ = Zyklus-Bogen der
            // Startseite (Assets, hell/dunkel, erzeugt von bild/begruessung.py; Blindtest 17.12.).
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .showcase(imageName: "Begruessung", lines: [
                    ShowcaseLine(T("q.welcome.b1"), systemImage: "lock"),
                    ShowcaseLine(T("q.welcome.b2"), systemImage: "calendar"),
                    ShowcaseLine(T("q.welcome.b3"), systemImage: "doc.text")
                ], footnote: T("q.welcome.b4"))
            ),
            OnboardingQuestion(
                id: "goal", title: T("q.goal.title"), subtitle: T("q.goal.sub"),
                kind: .choice([
                    OnboardingOption("track", title: T("q.goal.track"), subtitle: T("q.goal.track.sub"), systemImage: "calendar"),
                    OnboardingOption("conceive", title: T("q.goal.conceive"), subtitle: T("q.goal.conceive.sub"), systemImage: "leaf")
                ])
            ),
            OnboardingQuestion(
                id: "cycle", title: T("q.cycle.title"), subtitle: T("q.cycle.sub"),
                kind: .number(unit: T("unit.days"), range: 21...45, step: 1, defaultValue: { _ in 28 }),
                isSkippable: true
            ),
            OnboardingQuestion(
                id: "period", title: T("q.period.title"), subtitle: T("q.period.sub"),
                kind: .number(unit: T("unit.days"), range: 2...10, step: 1, defaultValue: { _ in 5 }),
                isSkippable: true
            ),
            OnboardingQuestion(id: "birthYear", title: T("q.birth.title"), subtitle: T("q.birth.sub"), kind: .birthYear)
        ]
    }

    /// Antworten übernehmen: Ziel und übliche Längen (bis echte Zyklen eingetragen sind).
    static func apply(_ answers: OnboardingAnswers) {
        var s = CycleSettings.load()
        s.goal = answers["goal"] == "conceive" ? .conceive : .track
        if let c = answers.int("cycle") { s.usualCycle = min(45, max(21, c)) }
        if let p = answers.int("period") { s.usualPeriod = min(10, max(2, p)) }
        s.save()
    }
}

/// Farben „Calendula hell“ (entwuerfe/v3/stil.json) je Ansicht (hell, dunkel) getrennt gewählt. Alle Farben nur hier.
/// Kontraste (WCAG, gerechnet): Tinte auf Grund 17,6:1 (dunkel 17,9:1); Nebentext auf Karte 4,8:1, auf Grund 4,5:1
/// (dunkel 6,2:1 bzw. 6,8:1). Design v3.1 (Astra H5): Koralle #F2655A nur für Flächen und Markierungen (auf Weiß nur
/// 3,1:1), nie für Text. Text in dunkler Koralle #B8392F: auf Weiß 5,7:1, auf Grund 5,4:1, auf Tönung 5,1:1; dunkel
/// #F47A70: auf Karte 6,7:1, auf Grund 7,4:1, auf Tönung 5,5:1. Hauptknöpfe in Handlungs-Koralle (Blindtest v6):
/// hell #C9463C mit weißer Schrift 4,8:1, dunkel #F2655A mit dunkler Schrift 6,3:1. Drei Farben: Koralle, Himmelblau
/// (fruchtbar, Eisprung), neutral.
enum Palette {
    static func dyn(_ light: UInt32, _ dark: UInt32, alpha: CGFloat = 1, darkAlpha: CGFloat? = nil) -> Color {
        Color(uiColor: UIColor { traits in
            let isDark = traits.userInterfaceStyle == .dark
            let hex = isDark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: isDark ? (darkAlpha ?? alpha) : alpha)
        })
    }

    /// Grund aller Bildschirme: kühles Hellgrau, dunkel echtes Dunkel.
    static let bg = dyn(0xF6F7F9, 0x0B0B0F)
    /// Karten und Blätter.
    static let surface = dyn(0xFFFFFF, 0x16171C)
    /// Helle Fläche in einer Karte oder auf einem weißen Blatt (z. B. Kinderwunsch-Karte beim Eintragen).
    static let inset = dyn(0xF6F7F9, 0x202127)
    /// Tinte: Schrift, heutiger Tag im Kalender.
    static let ink = dyn(0x111114, 0xF4F4F6)
    /// Schrift auf Tinte.
    static let onInk = dyn(0xFFFFFF, 0x0B0B0F)
    /// Nebentext (mindestens 4,5:1 auf Grund und Karte).
    static let mute = dyn(0x6B7280, 0x9298A3)
    /// Feine Linien und Ränder.
    static let line = dyn(0xECEDF0, 0x26272E)
    /// Leere Spur im Zyklus-Band.
    static let track = dyn(0xE6E7EB, 0x2C2D34)
    /// Koralle als Fläche und Strich: Periode, Band, Punkte, Schalter.
    static let coral = dyn(0xF2655A, 0xF2655A)
    /// Dunkle Koralle für Text und Links (mindestens 4,5:1 auf Weiß, Grund und Tönung, siehe oben).
    static let coralText = dyn(0xB8392F, 0xF47A70)
    /// Handlungs-Koralle: einzige Farbe für Hauptknöpfe, „+“, gewählte Felder und den gewählten Reiter (hell etwas
    /// tiefer als #F2655A, damit weiße Knopfschrift 4,8:1 erreicht).
    static let action = dyn(0xC9463C, 0xF2655A)
    /// Schrift auf `action` (hell 4,8:1, dunkel 6,3:1).
    static let onAction = dyn(0xFFFFFF, 0x0B0B0F)
    /// Helle Korallen-Tönung: gewählter Kalendertag, Zyklustag-Kapsel (hell und dunkel blass, Schrift `coralText`).
    static let coralTint = dyn(0xFDEDEB, 0x3A2120)
    /// Rest des Zyklus im Verlauf-Balken (deutlich sichtbar neben der Periode).
    static let barRest = dyn(0xF8CDC8, 0x4A2826)
    /// Fruchtbare Tage (geschätzt): eigene kühle Farbe Himmelblau (18.12.: statt Türkis, Abstand zu Flo), nur Fläche und Strich.
    static let fertile = dyn(0x3B8FE8, 0x5AA8F5)
    /// Helle Himmelblau-Fläche (fruchtbare Tage im Kalender, Symbol-Grund).
    static let fertileTint = dyn(0xE3F0FD, 0x142A40)
    /// Himmelblau für Schrift und gefüllte Auswahl (#1D5FAF auf Weiß ca. 6:1; dunkel hell auf dunkel).
    static let fertileText = dyn(0x1D5FAF, 0x8CC4FA)
    /// Eisprung (geschätzt): kräftiges, dunkles Himmelblau im Ton der fruchtbaren Tage (statt Orange, Blindtest v6);
    /// dunkel hell, damit der Punkt auf dem Band und der Fläche sichtbar bleibt.
    static let ovulation = dyn(0x1D5FAF, 0xCFE6FD)
    /// Schrift auf `fertileText`.
    static let onFertile = dyn(0xFFFFFF, 0x0B0B0F)
    /// Sehr leichter Schatten der Karten (nur hell; dunkel zeichnet `cardEdge` die Kante).
    static let shadow = dyn(0x000000, 0x000000, alpha: 0.05, darkAlpha: 0)
    /// Feine Kante der Karten (nur dunkel).
    static let cardEdge = dyn(0x1F2026, 0x1F2026, alpha: 0, darkAlpha: 1)
}

/// Schrift-Rangordnung „Calendula hell“. Eigene Bildsprache ohne neue Farbe (Blindtest v7, Maßnahme 1): Titel und große
/// Zahlen in der Serifen-Variante der Systemschrift (New York), Fließtext, Knöpfe und Beschriftungen in SF Pro. Serif statt
/// Rounded, weil Rounded nah an Flo und an Leichtraum (gleiche Menüleiste, Schrift rounded) liegt; die Serife wirkt wie ein
/// gedrucktes Tagebuch und passt zum Pflanzennamen. Keine eingebettete Schrift: kostet nichts, wächst mit der Schriftgröße.
/// Alle Stufen wachsen mit der eingestellten Schriftgröße.
enum Typo {
    /// Feste Größe, die mit der eingestellten Schriftgröße mitwächst.
    private static func scaled(_ size: CGFloat, _ style: UIFont.TextStyle) -> CGFloat {
        UIFontMetrics(forTextStyle: style).scaledValue(for: size)
    }

    /// Große Zahl in der Vorausschau („4“), Serife.
    static var display: Font { .system(size: scaled(56, .largeTitle), weight: .regular, design: .serif) }
    /// Zeitraum der Vorausschau („18.–20. Dez.“), Serife, normal (nicht zu dünn, Astra N2).
    static var rangeDisplay: Font { .system(size: scaled(40, .largeTitle), weight: .regular, design: .serif) }
    /// Zahl in der Mitte des Zyklus-Bogens („24“).
    static var arcNumber: Font { .system(size: scaled(56, .largeTitle), weight: .regular, design: .serif) }
    /// Titel eines Bildschirms („Heute“, „Verlauf“, „Ich“).
    static let title = Font.system(.largeTitle, design: .serif, weight: .semibold)
    /// Titel im Eintragen-Blatt (Tag) und Kartentitel.
    static let sheetTitle = Font.system(.title3, design: .serif, weight: .semibold)
    /// Große Kennzahl („Ø 28“), Serife.
    static var stampNumber: Font { .system(size: scaled(56, .largeTitle), weight: .regular, design: .serif) }
    /// Kennzahl in Zeilen (Temperatur).
    static let figure = Font.system(.title, design: .serif, weight: .regular)
    /// Ziffern im Kalender.
    static let calendarDay = Font.system(.title3, design: .default, weight: .regular)
    /// Hervorgehobene Zeile in Karten („Beginn etwa 18.–20. Dez.“) und Text neben großen Zahlen.
    static let emphasis = Font.system(.title3, design: .default, weight: .medium)
    /// Fließtext.
    static let body = Font.system(.body, design: .default, weight: .regular)
    /// Satz in Karten (etwas größer als Fließtext, z. B. „Periode voraussichtlich“).
    static let lead = Font.system(.title3, design: .default, weight: .regular)
    /// Betonter Text, Knöpfe.
    static let bodyStrong = Font.system(.body, design: .default, weight: .semibold)
    /// Beschriftung in Zeilen.
    static let label = Font.system(.subheadline, design: .default, weight: .regular)
    /// Zusatz, Legende.
    static let note = Font.system(.footnote, design: .default, weight: .regular)
    /// Kleine betonte Beschriftung (normale Schreibung, keine Großbuchstaben).
    static let kicker = Font.system(.footnote, design: .default, weight: .semibold)
}
