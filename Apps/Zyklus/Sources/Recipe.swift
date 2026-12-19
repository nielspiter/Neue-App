import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Calendula (Ordner Zyklus) ist ein reines Tagebuch: keine Fotos, keine KI, kein Server, kein Konto. Nichts verlässt das iPhone,
/// außer die Nutzerin teilt den Bericht selbst.
enum AppRecipe {
    static let appID = "zyklus"

    /// Stil „Calendula hell“ (Entwürfe v3, entwuerfe/v3/stil.json; Projektstandard Design 14.12.2026): kühles Hellgrau,
    /// weiße Karten mit Radius 20 und sehr leichtem Schatten, Systemschrift, Hauptknopf in Pillenform. Ringelblumen-Orange
    /// ist die einzige Handlungsfarbe (Blindtest v9, 18.12.; vorher Koralle). Der Kern bekommt NICHT das helle App-Orange,
    /// sondern `Palette.coreAccent` (Blindtest v12, 19.12.): Der Kern schreibt mit `theme.accent` auch Text auf Weiß
    /// („7 Tage gratis“ in der Tarif-Zeile der Bezahlseite, Links, „Fertig“ über `tint`). Ein helles Orange hätte dort nur
    /// 2,3:1. Deshalb hell ein tiefes Amber #B35C00 (Text auf Weiß 4,7:1, weiße Knopfschrift 4,7:1), dunkel das helle
    /// Ringelblumen-Orange #F39320 mit dunkler Schrift (8,4:1; Leuchtdichte 0,40, der Kern hellt erst unter 0,26 auf).
    /// Menüleiste `classic` ohne Mittelknopf (Blindtest v10, 18./19.12.): Die Leiste `quiet` zeigt im Kern immer eine
    /// eckige Taste in der Mitte (Form und Größe fest, nur das Zeichen wählbar) und glich damit GainPlate fast deckungsgleich.
    /// `classic` erlaubt, den Knopf auf allen Reitern auszublenden (`hidesScanButtonOn` in RootView): eine ruhige Leiste
    /// mit vier beschrifteten Reitern und Strich über dem aktiven. Eintragen geht über den Knopf „Eintragen“ auf Heute und
    /// im Kalender (je ein Tipp). Vorher: schwebende Pille (glich Leichtraum), dann `quiet` (glich GainPlate).
    /// Aufbau-Variante (SOLL.md Nr. 11): classic · counter · tiles · mittig · planThenMain · calm · calm · none · cards ·
    /// filled · capsule, solid · grouped · default, semibold. Abstand zu jeder Zeile in VARIANTEN.md mindestens 7 von 15
    /// (knappste: Menüwahl, Rasenrat, Hausakte je 7).
    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.coreAccent,
            accentSecondary: Palette.marigoldText,
            onAccent: Palette.onCoreAccent,
            fontDesign: .default,
            cornerRadius: 20,
            scanSymbol: "plus",
            surface: .filled,
            buttonShape: .capsule,
            buttonFill: .solid,
            backdrop: .grouped,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .classic,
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
            sampleYearlyPrice: sampleYearly,
            sampleMonthlyPrice: sampleMonthly
        ),
        legal: LegalLinks(
            privacy: URL(string: "https://nielspiter.github.io/Neue-App/zyklus/privacy.html")!,
            terms: LegalLinks.appleStandardTerms,
            support: URL(string: "https://nielspiter.github.io/Neue-App/zyklus/support.html")
        ),
        minimumAge: 16,
        showsEatingDisorderHelp: false,
        showsMedicalDisclaimer: true,
        // Eigene Wortwahl für Kern-Texte (Blindtest v7 und v9, Bezahlseite): überall „gratis“, der Abbuchungstag steht nur
        // einmal (Kleingedrucktes). „7 Tage gratis“ nur noch zweimal (Tarif-Karte und Kleingedrucktes): Knopf „Gratis
        // testen“ und die Zeile darüber ohne Zahl. Der Kern formatiert diese Texte weiter mit Tagen und Datum; Werte
        // am Ende der Liste ohne Platzhalter werden dabei einfach nicht verwendet.
        // Abzeichen am Jahresabo mit Zahl statt nur „Günstiger pro Monat“ (Kern-Schlüssel ohne Platzhalter, daher fertig
        // eingesetzt, siehe `yearlySavingFloor`).
        texts: [
            "paywall.calm.cancel": T("paywall.cancel"),
            "paywall.cta.trial": T("paywall.ctaTrial"),
            "paywall.calm.charge": T("paywall.charge"),
            "plan.cheaperPerMonth": T("paywall.badge", yearlySavingFloor),
            // Erinnerung vor Testende kurz genug für eine Zeile (Blindtest v15: der Satz brach an der festen Fußfläche
            // mitten ab). Platzhalter %d wie im Kern (Tag der Erinnerung), der Kern setzt die Zahl ein.
            "paywall.trialNote": T("paywall.trialNote"),
            "paywall.trialNote.ask": T("paywall.trialNote.ask")
        ]
    )

    /// Ersparnis des Jahresabos gegenüber zwölf Monatsabos, abgerundet auf volle 10 %: 35,99 € ÷ 12 = 3,00 € statt
    /// 6,99 € = 57 % günstiger, angezeigt „über 50 %“. Abgerundet, weil die echten Preise je Land leicht anders gestuft
    /// sein können; das Abzeichen erscheint im Kern nur, wenn das Jahr ÷ 12 wirklich unter dem Monatspreis liegt.
    static let yearlySavingFloor: Int = {
        let saving = (1 - sampleYearly / 12 / sampleMonthly) * 100
        return max(0, Int(saving / 10) * 10)
    }()
    static let sampleYearly = 35.99
    static let sampleMonthly = 6.99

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
        // Rosette statt Blatt (Blindtest v13: `leaf` ist fast das Bezahlseiten-Symbol von Ketoblick, `leaf.circle.fill`).
        // Die Rosette ist rund mit gewelltem Rand wie eine Blüte von vorn und steht zugleich für „Auszeichnung/Premium“.
        // Der Kern nimmt hier nur ein SF-Symbol, kein Bild. Geprüft: Ringelblume/Korbblüte gibt es in den SF Symbols
        // nicht; `camera.macro` ist eine Tulpe (Blindtest v11), `sun.max` ist Ketoblicks Heute-Reiter, `rays` sieht aus
        // wie ein Lade-Kreisel, `sparkles` steht für KI. Die eigene Ringelblume (CalendulaMark) braucht eine
        // Kern-Änderung (offen, BEGRUENDUNG.md).
        symbol: "rosette",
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
/// Markenfarbe aus dem Namen (Blindtest v9, 18.12.): Calendula = Ringelblume, also EIN warmes Ringelblumen-Orange für
/// Handlungen UND Periode statt Koralle/Ziegelrot. Blindtest v12 (19.12.): Das bisherige Knopf-Orange #B4520E las sich
/// als Rost/Braun (fast der Ton von Ketoblick); jetzt gelblicher (Farbton 31–33° statt 22–26°) und die App-eigenen
/// Knopfflächen hell mit dunkler Schrift.
/// Kontraste (WCAG 2.1, gerechnet mit relativer Leuchtdichte, nachgerechnet 19.12.):
/// - Tinte auf Grund 17,6:1 (dunkel 17,9:1); Nebentext auf Karte 4,8:1, auf Grund 4,5:1 (dunkel 6,2:1 bzw. 6,8:1).
/// - Knopf `action` hell und dunkel #F39320 mit dunkler Schrift `onAction`: hell #111114 8,1:1, dunkel #0B0B0F 8,4:1.
///   Die Fläche hat auf Weiß 2,3:1 und trägt deshalb nie orange Schrift; Knöpfe erkennt man an der Schrift darauf.
/// - Fläche `marigold` hell #E27900: auf Weiß 3,0:1, auf Grund 2,8:1 – nur Fläche und Strich (Periode, Bogen, Streifen,
///   Punkte, Rand), nie Text; dunkel #F39320 auf Karte #16171C 7,7:1.
/// - Text `marigoldText` hell #9D4F00: auf Weiß 5,9:1, auf Grund 5,5:1, auf Tönung #FEF1E0 5,3:1; dunkel #F7A94A: auf
///   Karte 9,1:1, auf Grund 10,0:1, auf der neutralen dunklen Tönung #1E1F25 8,4:1 (Blindtest v13, vorher #3B2912).
/// Abstand zu Ketoblick (Blindtest v13, nachgerechnet CIELAB ΔE76): Ketoblicks Akzent #8A4B2A (Kakao-Braun, L 39,
///   Buntheit 39) liegt zu `coreAccent` #B35C00 bei ΔE 29, zu `marigold` #E27900 bei 45, zu `action` #F39320 bei 49.
///   Gelber geht `coreAccent` nur mit gleicher Helligkeit (weiße Schrift und Text auf Weiß je ≥ 4,5:1): #A86200 (35°)
///   hätte ΔE 27 – also näher, nicht ferner. Darum keine Farbänderung; getrennt wird über Zeichen (Menüleiste,
///   Bezahlseiten-Symbol) und die neutrale dunkle Knopffläche.
/// - Kern-Akzent `coreAccent` (Weiter, Gratis testen, Tarifwahl, Kern-Texte in Akzentfarbe): hell #B35C00, weiße Schrift
///   4,7:1 und als Text auf Weiß 4,7:1; dunkel #F39320 mit dunkler Schrift 8,4:1.
/// Drei Farben: Ringelblumen-Orange, Himmelblau (fruchtbar, Eisprung), neutral. Kein zweites Rot.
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
    /// Tinte: Schrift, heutiger Tag im Kalender, Heute-Marker.
    static let ink = dyn(0x111114, 0xF4F4F6)
    /// Schrift auf Tinte.
    static let onInk = dyn(0xFFFFFF, 0x0B0B0F)
    /// Nebentext (mindestens 4,5:1 auf Grund und Karte).
    static let mute = dyn(0x6B7280, 0x9298A3)
    /// Feine Linien und Ränder.
    static let line = dyn(0xECEDF0, 0x26272E)
    /// Leere Spur im Zyklus-Band. Dunkel #3A3C45 statt #2C2D34 (Blindtest v10: Spur auf der fast schwarzen Karte kaum zu
    /// sehen; jetzt 1,6:1 zur Karte statt 1,3:1, bleibt ruhiger als Periode und fruchtbar).
    static let track = dyn(0xE6E7EB, 0x3A3C45)
    /// Ringelblumen-Orange als Fläche und Strich: Periode, Bogen, Streifen, Punkte, Ränder (nie Text, siehe oben). Hell
    /// #E27900 statt #E8731C (Blindtest v12: gelblicher, Farbton 32° statt 26°, weiter 3,0:1 auf Weiß); dunkel #F39320.
    static let marigold = dyn(0xE27900, 0xF39320)
    /// Dunkles Orange für Text und Links (mindestens 4,5:1 auf Weiß, Grund und Tönung, siehe oben).
    static let marigoldText = dyn(0x9D4F00, 0xF7A94A)
    /// Handlungs-Orange der App-eigenen Knöpfe und Schalter: hell und dunkel dasselbe helle Ringelblumen-Orange #F39320
    /// mit dunkler Schrift (Blindtest v12: #B4520E mit weißer Schrift las sich als Rost/Braun wie Ketoblick). Hell und
    /// dunkel gleich, damit es nur eine Markenfarbe gibt (Blindtest v10). Leuchtdichte 0,40: Weiß wäre nur 2,3:1, daher
    /// immer `onAction`.
    static let action = dyn(0xF39320, 0xF39320)
    /// Schrift auf `action`: dunkel in beiden Ansichten (hell 8,1:1, dunkel 8,4:1).
    static let onAction = dyn(0x111114, 0x0B0B0F)
    /// Akzent für den Kern (Theme `accent`): hell tiefes Amber #B35C00, weil der Kern damit auch Text auf Weiß schreibt
    /// und weiße Knopfschrift setzt (beides 4,7:1); dunkel wie `action`. Nur dort, wo der Kern zeichnet (Begrüßung,
    /// Fragebogen, Bezahlseite, Menüleiste, System-`tint`); App-eigene Flächen nehmen `action`.
    static let coreAccent = dyn(0xB35C00, 0xF39320)
    /// Schrift auf `coreAccent`: hell Weiß (4,7:1), dunkel fast Schwarz (8,4:1).
    static let onCoreAccent = dyn(0xFFFFFF, 0x0B0B0F)
    /// Helle Orange-Tönung: gewählter Kalendertag und der getönte Knopf „Eintragen“ (Schrift `marigoldText` 5,3:1).
    /// Dunkel neutral #1E1F25 statt Braun #3B2912 (Blindtest v13: „Eintragen“ wirkte schmutzig-braun): eine Stufe
    /// heller als die Karte, Farbe tragen nur der orange Rand `marigold` (7,1:1) und die Schrift #F7A94A (8,4:1).
    static let marigoldTint = dyn(0xFEF1E0, 0x1E1F25)
    /// Gewähltes Auswahlfeld im Eintragen-Blatt und bei „Mein Ziel“ (Blindtest v11: die blasse Tönung war kaum von
    /// ungewählt zu unterscheiden). Fläche hell #FCE1BE (Rand `marigold` 3,0:1 zu Weiß), dunkel #50340F (Blindtest v12:
    /// gelblicher wie das Orange).
    static let marigoldSelect = dyn(0xFCE1BE, 0x50340F)
    /// Schrift auf `marigoldSelect`: hell #874400 5,8:1, dunkel #F7A94A 5,8:1.
    static let marigoldSelectText = dyn(0x874400, 0xF7A94A)
    /// Gewähltes Auswahlfeld in Himmelblau (Ausfluss, Kinderwunsch): hell #D6E7FB, Schrift `fertileText` 5,0:1; dunkel
    /// #1A3A5C, Schrift 6,3:1.
    static let fertileSelect = dyn(0xD6E7FB, 0x1A3A5C)
    /// Rest des Zyklus im Verlauf-Balken (deutlich sichtbar neben dem Endpunkt in `marigold`).
    static let barRest = dyn(0xF9DBB5, 0x4A3418)
    /// Fruchtbare Tage (geschätzt): eigene kühle Farbe Himmelblau (18.12.: statt Türkis, Abstand zu Flo), nur Fläche und Strich.
    static let fertile = dyn(0x3B8FE8, 0x5AA8F5)
    /// Helle Himmelblau-Fläche (fruchtbare Tage im Kalender, Symbol-Grund).
    static let fertileTint = dyn(0xE3F0FD, 0x142A40)
    /// Himmelblau für Schrift und gefüllte Auswahl (#1D5FAF auf Weiß ca. 6:1; dunkel hell auf dunkel).
    static let fertileText = dyn(0x1D5FAF, 0x8CC4FA)
    /// Eisprung (geschätzt, überall eine Raute): kräftiges, dunkles Himmelblau im Ton der fruchtbaren Tage; dunkel ein
    /// klares Hellblau (#8CC4FA, nicht fast Weiß wie vorher #CFE6FD), damit es sich vom weißen Heute-Marker unterscheidet
    /// (Blindtest v9: zwei weiße Punkte auf dem Bogen).
    static let ovulation = dyn(0x1D5FAF, 0x8CC4FA)
    /// Schrift auf `fertileText`.
    static let onFertile = dyn(0xFFFFFF, 0x0B0B0F)
    /// Sehr leichter Schatten der Karten (nur hell; dunkel zeichnet `cardEdge` die Kante).
    static let shadow = dyn(0x000000, 0x000000, alpha: 0.05, darkAlpha: 0)
    /// Feine Kante der Karten (nur dunkel; Blindtest v10: #1F2026 war fast unsichtbar).
    static let cardEdge = dyn(0x2A2B33, 0x2A2B33, alpha: 0, darkAlpha: 1)
    /// Dunkle Mitte der Ringelblume (Markenzeichen, nur Fläche): hell Tiefbraun, dunkel etwas heller, damit sie sich von
    /// der fast schwarzen Karte und den orangen Blättern abhebt.
    static let bloomCore = dyn(0x7A3608, 0x8E4410)
}

/// Schrift-Rangordnung „Calendula hell“. Eigene Bildsprache (Blindtest v7, Maßnahme 1): Titel, Kalender-Ziffern und große
/// Zahlen samt Einheit in der Serifen-Variante der Systemschrift (New York), Fließtext, Knöpfe und Beschriftungen in SF Pro. Serif statt
/// Rounded, weil Rounded nah an Flo und an Leichtraum (Schrift rounded) liegt; die Serife wirkt wie ein
/// gedrucktes Tagebuch und passt zum Pflanzennamen. Keine eingebettete Schrift: kostet nichts, wächst mit der Schriftgröße.
/// Alle Stufen wachsen mit der eingestellten Schriftgröße.
enum Typo {
    /// Feste Größe, die mit der eingestellten Schriftgröße mitwächst.
    private static func scaled(_ size: CGFloat, _ style: UIFont.TextStyle) -> CGFloat {
        UIFontMetrics(forTextStyle: style).scaledValue(for: size)
    }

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
    /// Wort neben einer großen Zahl („Ø 29 Tage“): dieselbe Serife wie die Zahl (Blindtest v9: „29“ Serife, „Tage“ Sans).
    static let figureUnit = Font.system(.title3, design: .serif, weight: .regular)
    /// Ziffern im Kalender, Serife wie alle Zahlen der App (Blindtest v9: eine Schrift-Linie).
    static let calendarDay = Font.system(.title3, design: .serif, weight: .regular)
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
