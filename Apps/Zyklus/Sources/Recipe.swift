import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Calendula (Ordner Zyklus) ist ein reines Tagebuch: keine Fotos, keine KI, kein Server, kein Konto. Nichts verlässt das iPhone,
/// außer die Nutzerin teilt den Bericht selbst.
enum AppRecipe {
    static let appID = "zyklus"

    /// Stil „Calendula hell“ (Entwürfe v3, entwuerfe/v3/stil.json; Projektstandard Design 14.12.2026): kühles Hellgrau,
    /// weiße Karten mit Radius 20 und sehr leichtem Schatten, Systemschrift SF Pro, Hauptknopf in Pillenform. Koralle ist
    /// die einzige Handlungsfarbe: die im STILREGISTER für Calendula eingetragene Familie #F2655A (Tönung #FDEDEB). Prüfung
    /// Zugang 2 (19.12.): Das Ringelblumen-Orange der Blindtests v9–v16 lag in der Familie Orange, die an Setfolio und
    /// Estimaro vergeben ist (DESIGN_STANDARD §2: keine Doppelungen), Bernstein gehört Tintono. Der Kern bekommt
    /// `Palette.coreAccent`, weil er mit `theme.accent` auch Text auf Weiß schreibt („7 Tage gratis“ auf den weißen
    /// Tarif-Karten) und weiße Knopfschrift setzt: hell Knopf-Koralle #D0473C (weiße Knopfschrift und Text auf Weiß je
    /// 4,52:1; Blindtest v19: #C24036 wirkte wie Rotstift #C62E3A), dunkel die Marken-Koralle #F2655A mit dunkler Schrift
    /// (6,4:1; Leuchtdichte 0,29, der Kern hellt erst unter 0,26 auf). System-`tint` in den App-Bildschirmen ist
    /// `coralText` (RootView), damit Akzent-Text nie auf dem Grund steht.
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
            accentSecondary: Palette.coralText,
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
        // Fragebogen und Bezahlseite auf demselben Grund wie die App, Akzent-Schrift in der dunkleren Text-Koralle.
        theme.page = Palette.bg
        theme.accentInk = Palette.coralText
        return theme
    }()

    /// Berechnet statt fest gespeichert: Die `T()`-Texte (auch die Kern-Texte in `texts:`) kommen so in der gerade
    /// gewählten App-Sprache. Beim Umschalten unter „Ich“ setzt `ZyklusApp` sie neu.
    static var config: AppConfig { AppConfig(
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
        texts: coreTexts,
        usesAI: false
    ) }

    /// Kern-Texte in der Wortwahl von Calendula (die Sprache selbst setzt `CoreText.apply` in `ZyklusApp`). Gesetzt sind alle Kern-Schlüssel, die
    /// Calendula zeigen kann (gesucht über `L("…")` in Fragebogen, Altersprüfung, Bezahlseite samt Tarif-Zeilen,
    /// Kauf-Meldungen, Abzeichen-Banner und Test-Erinnerung). Nicht gezeigt und daher nicht gesetzt: Kamera, KI-Zustimmung,
    /// Preis-Bausteine, Kern-Profil (`CoreSettingsView`, Calendula hat `MeView`), Fristen, Einmalkäufe.
    /// Der Kern setzt Werte mit `String(format:)` ein (`CoreText.template`, Platzhalter wie im Kern, auch %1$@ …);
    /// `T(key)` ohne Werte gibt die Vorlage samt Platzhaltern zurück. Werte am Ende der Liste ohne Platzhalter werden
    /// einfach nicht verwendet (z. B. „paywall.calm.charge“). Texte ohne Werte enthalten kein „%“.
    static var coreTexts: [String: String] {
        var texts: [String: String] = [
            // Eigene Wortwahl für die Bezahlseite (Blindtest v7 und v9): überall „gratis“, der Abbuchungstag steht nur
            // einmal (Kleingedrucktes). „7 Tage gratis“ nur zweimal (Tarif-Karte und Kleingedrucktes): Knopf „Gratis
            // testen“ und die Zeile darüber ohne Zahl. Abzeichen am Jahresabo mit Zahl statt nur „Günstiger pro Monat“
            // (Kern-Schlüssel ohne Platzhalter, daher fertig eingesetzt, siehe `yearlySavingFloor`).
            "paywall.calm.cancel": T("paywall.cancel"),
            "paywall.cta.trial": T("paywall.ctaTrial"),
            "paywall.calm.charge": T("paywall.charge"),
            "plan.cheaperPerMonth": T("paywall.badge", yearlySavingFloor),
            // Erinnerung vor Testende kurz genug für eine Zeile (Blindtest v15). Platzhalter %d wie im Kern.
            "paywall.trialNote": T("paywall.trialNote"),
            "paywall.trialNote.ask": T("paywall.trialNote.ask")
        ]
        // Übrige Kern-Texte: App-Schlüssel „core.<Kern-Schlüssel>“. Jeder Schlüssel steht wörtlich da, damit
        // scripts/check_strings.py ihn in allen Sprachen prüft.
        let core: [(String, String)] = [
            ("common.back", T("core.common.back")),
            ("common.continue", T("core.common.continue")),
            ("common.close", T("core.common.close")),
            ("common.ok", T("core.common.ok")),
            ("common.retry", T("core.common.retry")),
            ("onboarding.progress", T("core.onboarding.progress")),
            ("onboarding.counter", T("core.onboarding.counter")),
            ("onboarding.skip", T("core.onboarding.skip")),
            ("onboarding.birthYear.hint", T("core.onboarding.birthYear.hint")),
            ("onboarding.birthYear.choose", T("core.onboarding.birthYear.choose")),
            ("onboarding.price.nofree.trial", T("core.onboarding.price.nofree.trial")),
            ("onboarding.price.nofree", T("core.onboarding.price.nofree")),
            ("onboarding.price.nofree.unknown", T("core.onboarding.price.nofree.unknown")),
            ("age.blocked.title", T("core.age.blocked.title")),
            ("age.blocked.body", T("core.age.blocked.body")),
            ("age.blocked.back", T("core.age.blocked.back")),
            ("disclaimer.medical", T("core.disclaimer.medical")),
            ("period.year", T("core.period.year")),
            ("period.month", T("core.period.month")),
            ("plan.yearly", T("core.plan.yearly")),
            ("plan.monthly", T("core.plan.monthly")),
            ("plan.per", T("core.plan.per")),
            ("plan.trialNote", T("core.plan.trialNote")),
            ("plan.perWeek", T("core.plan.perWeek")),
            ("paywall.unavailable", T("core.paywall.unavailable")),
            ("paywall.devUnlock", T("core.paywall.devUnlock")),
            ("paywall.cta.start", T("core.paywall.cta.start")),
            ("paywall.cta.then", T("core.paywall.cta.then")),
            ("paywall.cta.price", T("core.paywall.cta.price")),
            ("paywall.fine.sample", T("core.paywall.fine.sample")),
            ("paywall.fine.trialDate", T("core.paywall.fine.trialDate")),
            ("paywall.fine.plain", T("core.paywall.fine.plain")),
            ("paywall.restore", T("core.paywall.restore")),
            ("paywall.terms", T("core.paywall.terms")),
            ("paywall.privacy", T("core.paywall.privacy")),
            ("paywall.pending.title", T("core.paywall.pending.title")),
            ("paywall.pending.message", T("core.paywall.pending.message")),
            ("paywall.error.title", T("core.paywall.error.title")),
            ("paywall.restore.none.title", T("core.paywall.restore.none.title")),
            ("paywall.restore.none.message", T("core.paywall.restore.none.message")),
            ("badge.new", T("core.badge.new")),
            ("trial.notification", T("core.trial.notification"))
        ]
        for (key, text) in core { texts[key] = text }
        return texts
    }

    /// Ersparnis des Jahresabos gegenüber zwölf Monatsabos, abgerundet auf volle 10 %: 35,99 € ÷ 12 = 3,00 € statt
    /// 6,99 € = 57 % günstiger, angezeigt „über 50 %“. Abgerundet, weil die echten Preise je Land leicht anders gestuft
    /// sein können; das Abzeichen erscheint im Kern nur, wenn das Jahr ÷ 12 wirklich unter dem Monatspreis liegt.
    static let yearlySavingFloor: Int = {
        let saving = (1 - sampleYearly / 12 / sampleMonthly) * 100
        return max(0, Int(saving / 10) * 10)
    }()
    static let sampleYearly = 35.99
    static let sampleMonthly = 6.99

    /// Berechnet wie `config`, damit die Bezahlseite nach dem Umschalten der Sprache in der neuen Sprache steht.
    static var paywall: PaywallContent { PaywallContent(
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
    ) }

    /// Abzeichen-Symbole als Umriss wie alle Symbole der App (Blindtest v22, Maßnahme 3: ein Symbolstil; vorher
    /// `drop.fill` und `doc.text.fill`).
    static var badges: [Badge] { [
        Badge(id: "first", title: T("badge.first"), detail: T("badge.first.d"), systemImage: "drop"),
        Badge(id: "cycle", title: T("badge.cycle"), detail: T("badge.cycle.d"), systemImage: "arrow.triangle.2.circlepath"),
        Badge(id: "report", title: T("badge.report"), detail: T("badge.report.d"), systemImage: "doc.text")
    ] }

    /// Fragebogen: Begrüßung mit Grenzen, Ziel, übliche Längen, Geburtsjahr (ab 16).
    static var questions: [OnboardingQuestion] {
        [
            // Begrüßung mit App-Namen, drei Zeilen mit eigenen Symbolen statt Haken-Liste und dem Hinweis „nicht zur
            // Verhütung“ als kleiner Fußtext über dem Knopf (Blindtest 15.12.). Bild „Begruessung“ = Blüte der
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
/// Akzent-Familie Koralle, wie im STILREGISTER für Calendula eingetragen („#F2655A Koralle (Tönung #FDEDEB)“, GEWÄHLT).
/// Prüfung Zugang 2 (19.12.): Das Ringelblumen-Orange der Blindtests v9–v16 (#E27900/#F39320/#B35C00) war die Familie
/// Orange, vergeben an Setfolio (#BE450F) und Estimaro (#CC3F0B); DESIGN_STANDARD §2 verbietet Doppelungen. Zurück zur
/// Regel, nicht zu einem Blindtest-Wunsch. Koralle für Handlungen UND Periode, Himmelblau für Fruchtbares, sonst neutral.
/// Kontraste (WCAG 2.1, gerechnet mit relativer Leuchtdichte, nachgerechnet 19.12.):
/// - Tinte auf Grund 17,6:1 (dunkel 17,9:1); Nebentext auf Karte 4,8:1, auf Grund 4,5:1 (dunkel 6,2:1 bzw. 6,8:1).
/// - Fläche `coral` hell und dunkel #F2655A: auf Weiß 3,1:1, auf Grund 2,9:1 – nur Fläche und Strich (Periode, Bogen,
///   Streifen, Punkte, Rand), nie Text auf Hell; dunkel auf Karte #16171C 5,8:1.
/// - Knopf `action` hell #D0473C mit weißer Schrift 4,52:1; dunkel #F2655A mit dunkler Schrift #0B0B0F 6,4:1.
///   Blindtest v19 (19.12.): #C24036 lag mit ΔE2000 4,7 fast auf Rotstift #C62E3A. #D0473C ist die hellste, korallen-
///   ähnlichste Fläche, die weiße Schrift noch mit 4,5:1 trägt (Leuchtdichte 0,182, Grenze 0,183; Farbton Lab 34° wie
///   #F2655A 32°, Rotstift 27°): ΔE2000 zu Rotstift 6,7 (vorher 4,7), zu #F2655A 10,4 (vorher 14,1). Heller geht mit
///   weißer Schrift nicht; #F2655A selbst trägt Weiß nur mit 3,1:1. Der vorgeschlagene Bereich #D2473C–#D64B40 liegt bei
///   4,46–4,25:1 und ist daher zu hell.
/// - Text `coralText` hell #B8392F: auf Weiß 5,7:1, auf Grund 5,4:1, auf Tönung #FDEDEB 5,1:1; dunkel #FF8A80: auf Karte
///   7,8:1, auf Grund 8,6:1, auf der neutralen dunklen Tönung #1E1F25 7,2:1.
/// - Kern-Akzent `coreAccent` (Weiter, Gratis testen, Tarifwahl, Kern-Texte in Akzentfarbe) = `action`: hell #D0473C,
///   weiße Schrift 4,52:1, als Text auf Weiß (Tarif-Karten „7 Tage gratis“) 4,52:1; dunkel #F2655A mit dunkler Schrift
///   6,4:1. Auf dem Grund steht er nur als Zeichen (Kern-Grund #F2F2F7 4,05:1, App-Grund #F6F7F9 4,21:1, Grenze für
///   Zeichen 3:1): Text auf dem Grund schreibt die App in `coralText`, auch über `tint` (RootView). Der Kern schreibt
///   Akzent-Text in Calendula nur auf weiße Karten (Tarif-Zeilen, Abzeichen-Banner).
/// - Auswahl `coralSelect` hell #FBD9D5 mit Schrift #A8322A 5,1:1; dunkel #4A2220 mit Schrift #FF9A90 6,7:1.
/// Abstand zu anderen Apps: Koralle ist im STILREGISTER nur für Calendula gewählt (Wohnidee „Terrazzo“ #E2553F und
/// Pulsbuch „Wochendose“ #FF6F59 sind nur verworfene Vorschläge). Himmelblau bleibt nur für fruchtbare Tage.
enum Palette {
    static func dyn(_ light: UInt32, _ dark: UInt32, alpha: CGFloat = 1, darkAlpha: CGFloat? = nil) -> Color {
        Color(uiColor: UIColor { traits in
            let isDark = traits.userInterfaceStyle == .dark
            let hex = isDark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: isDark ? (darkAlpha ?? alpha) : alpha)
        })
    }

    /// Grund aller Bildschirme: kühles Hellgrau #F6F7F9 (DESIGN_STANDARD §1: „Weiß #FFFFFF oder sehr helles kühles Grau
    /// (#F6F7F9 … #FAFAFB)“), dunkel echtes Dunkel. Blindtest v19 maß #F4F8FB (JPEG ±3, im Rahmen). Der Kern-Grund
    /// (Begrüßung, Bezahlseite) ist mit `backdrop: .grouped` das System-Grau #F2F2F7 und lässt sich über Theme/Rezept nicht
    /// auf #F6F7F9 stellen (nur `.plain` = Weiß, dann stünden die weißen Kern-Karten ohne Kante auf Weiß). #F6F7F9 ist
    /// der erlaubte Wert, der dem Kern-Grund am nächsten liegt. Angleichen braucht eine Kern-Änderung (BEGRUENDUNG.md).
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
    /// Blätter der Blüte ohne besondere Bedeutung.
    static let petal = dyn(0xDDE1E8, 0x454853)
    /// Umriss der kommenden Tage und gesperrte Ziffern: heller als Text, auf Weiß noch gut zu sehen.
    static let petalLine = dyn(0x9AA3B0, 0x6A6E7A)
    /// Koralle als Fläche und Strich: Periode, Bogen, Streifen, Punkte, Ränder (auf Hell nie Text, siehe oben).
    static let coral = dyn(0xF2655A, 0xF2655A)
    /// Dunkle Koralle für Text und Links (mindestens 4,5:1 auf Weiß, Grund und Tönung, siehe oben).
    static let coralText = dyn(0xB8392F, 0xFF8A80)
    /// Handlungs-Koralle der App-eigenen Knöpfe und Schalter (Hauptknopf, „+ Eintragen“, Speichern): hell Knopf-Koralle
    /// #D0473C mit weißer Schrift (4,52:1), dunkel die Marken-Koralle #F2655A mit dunkler Schrift (6,4:1).
    static let action = dyn(0xD0473C, 0xF2655A)
    /// Schrift auf `action`: hell Weiß, dunkel fast Schwarz.
    static let onAction = dyn(0xFFFFFF, 0x0B0B0F)
    /// Akzent für den Kern (Theme `accent`): derselbe Ton wie `action`, damit Kern- und App-Knöpfe gleich aussehen (eine
    /// Markenfarbe, Blindtest v19). Der Kern schreibt damit auch Text auf weißen Karten (4,52:1). Nur dort, wo der Kern
    /// zeichnet (Begrüßung, Fragebogen, Bezahlseite, Menüleiste).
    static let coreAccent = action
    /// Schrift auf `coreAccent`: hell Weiß (4,52:1), dunkel fast Schwarz (6,4:1).
    static let onCoreAccent = onAction
    /// Helle Koralle-Tönung #FDEDEB (STILREGISTER): gewählter Kalendertag (Schrift `coralText` 5,1:1). Dunkel neutral
    /// #1E1F25 statt einer bräunlichen Tönung (Blindtest v13): eine Stufe heller als die Karte, Farbe trägt der Rand.
    static let coralTint = dyn(0xFDEDEB, 0x1E1F25)
    /// Gewähltes Auswahlfeld im Eintragen-Blatt und bei „Mein Ziel“ (Blindtest v11: die blasse Tönung war kaum von
    /// ungewählt zu unterscheiden). Fläche hell #FBD9D5 (Rand `coral`), dunkel #4A2220.
    static let coralSelect = dyn(0xFBD9D5, 0x4A2220)
    /// Schrift auf `coralSelect`: hell #A8322A 5,1:1, dunkel #FF9A90 6,7:1.
    static let coralSelectText = dyn(0xA8322A, 0xFF9A90)
    /// Ungewähltes Auswahlfeld ohne Rand (Blindtest v22, Maßnahme 2: graue Ränder wirkten wie ein Web-Formular): ruhige
    /// helle Fläche auf dem weißen Blatt, hell #F0F1F4, dunkel #24252B (Blatt #16171C). Schrift Tinte (hell 17:1, dunkel
    /// 13:1).
    static let chipFill = dyn(0xF0F1F4, 0x24252B)
    /// Gewähltes Auswahlfeld in Himmelblau (Ausfluss, Kinderwunsch): hell #D6E7FB, Schrift `fertileText` 5,0:1; dunkel
    /// #1A3A5C, Schrift 6,3:1.
    static let fertileSelect = dyn(0xD6E7FB, 0x1A3A5C)
    /// Rest des Zyklus im Verlauf-Balken (deutlich sichtbar neben dem Endpunkt in `coral`).
    static let barRest = dyn(0xF9CFCA, 0x4A2522)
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
    /// Innerer Blätterkranz der Ringelblume (Markenzeichen, nur Fläche): helle Koralle, zweite Farbe der Blüte.
    static let bloomInner = dyn(0xFAB4AC, 0xF59A90)
    /// Kleiner Punkt in der Mitte der Ringelblume: dunkle Koralle (hell #B8392F, dunkel #C24036), keine braune Mitte mehr.
    static let bloomCore = dyn(0xB8392F, 0xC24036)
}

/// Schrift-Rangordnung „Calendula hell“: überall SF Pro (Systemschrift, `design: .default`). Prüfung Zugang 2 (19.12.):
/// DESIGN_STANDARD §1 und §3 „Keine Serifen-Titel“; die Serife (New York) aus Blindtest v7/v9 widersprach dem Standard
/// und brach mit Begrüßung und Bezahlseite (Kern, Sans). Nicht SF Pro Rounded: zu nah an Leichtraum (Schrift rounded)
/// und Flo. Titel halbfett, große Zahlen leicht, Fließtext normal. Keine eingebettete Schrift: kostet nichts, wächst mit
/// der Schriftgröße. Alle Stufen wachsen mit der eingestellten Schriftgröße.
enum Typo {
    /// Feste Größe, die mit der eingestellten Schriftgröße mitwächst.
    private static func scaled(_ size: CGFloat, _ style: UIFont.TextStyle) -> CGFloat {
        UIFontMetrics(forTextStyle: style).scaledValue(for: size)
    }

    /// Titel eines Bildschirms („Heute“, „Verlauf“, „Ich“).
    static let title = Font.system(.largeTitle, design: .default, weight: .semibold)
    /// Titel im Eintragen-Blatt (Tag) und Kartentitel.
    static let sheetTitle = Font.system(.title3, design: .default, weight: .semibold)
    /// Große Kennzahl („Ø 28“), groß und leicht.
    static var stampNumber: Font { .system(size: scaled(56, .largeTitle), weight: .light, design: .default) }
    /// Kennzahl in Zeilen (Temperatur).
    static let figure = Font.system(.title, design: .default, weight: .regular)
    /// Wort neben einer großen Zahl („Ø 29 Tage“): dieselbe Schrift wie die Zahl, normal.
    static let figureUnit = Font.system(.title3, design: .default, weight: .regular)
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
