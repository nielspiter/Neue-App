import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Calendula (Ordner Zyklus) ist ein reines Tagebuch: keine Fotos, keine KI, kein Server, kein Konto. Nichts verlässt das iPhone,
/// außer die Nutzerin teilt den Bericht selbst.
enum AppRecipe {
    static let appID = "zyklus"

    /// Stil „Der Zyklus wächst, die Periode ist die Blüte“ (25.12.2026): Weiß bzw. echtes Dunkel ohne Karten und Schatten,
    /// Systemschrift SF Pro, Koralle als einzige Handlungsfarbe (STILREGISTER: #F2655A gehört Calendula). Der Kern zeichnet
    /// in Calendula nur noch Abzeichen-Banner und Systemteile: Fragebogen (`StartFlow`), Menüleiste (`RootView`),
    /// Bezahlseite (`CyclePaywall`) und Profil (`MeView`) sind eigene Ansichten.
    /// Aufbau-Variante (SOLL.md Nr. 11): classic · counter · tiles · planThenMain · calm · calm · none · cards · filled ·
    /// capsule, solid · plain · default, semibold.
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
            backdrop: .plain,
            headingWeight: .semibold,
            layout: LayoutVariants(
                shell: .classic,
                onboardingProgress: .counter,
                onboardingOptions: .tiles,
                onboardingCentered: false,
                entry: .planThenMain,
                paywall: .calm,
                discovery: .calm,
                captureFrame: .none,
                roadmap: .cards
            )
        )
        theme.system = .premium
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
            // Wortwahl für die Bezahlseite des Kerns, die Calendula nur als Rückfall kennt (eigene Seite: `CyclePaywall`):
            // überall „gratis“, Abzeichen am Jahresabo mit Zahl (fertig eingesetzt, siehe `yearlySavingFloor`).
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

    /// Inhalt für die Bezahlseite des Kerns. Calendula zeigt ihre eigene (`CyclePaywall`); der Kern verlangt den Inhalt
    /// trotzdem. Berechnet wie `config`, damit er nach dem Umschalten der Sprache stimmt.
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

    /// Antworten übernehmen: Ziel und übliche Längen (bis echte Zyklen eingetragen sind).
    static func apply(_ answers: OnboardingAnswers) {
        var s = CycleSettings.load()
        s.goal = answers["goal"] == "conceive" ? .conceive : .track
        if let c = answers.int("cycle") { s.usualCycle = min(45, max(21, c)) }
        if let p = answers.int("period") { s.usualPeriod = min(10, max(2, p)) }
        s.save()
    }
}

/// Alle Farben der App, je Darstellung (hell, dunkel) getrennt gewählt. Koralle für Handlungen und Periode, Himmelblau für
/// Fruchtbares, sonst neutral. Kontraste prüft ZyklusTests (Schrift mindestens 4,5:1, Zeichen mindestens 3:1).
enum Palette {
    static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    /// Grund aller Seiten.
    static let bg = dyn(0xFFFFFF, 0x0B0B0F)
    /// Ruhige Fläche: Kacheln, Auswahlfelder, zweite Handlung.
    static let soft = dyn(0xF3F4F7, 0x1B1C22)
    /// Tinte: Schrift, heute, Blatt, gewähltes Feld.
    static let ink = dyn(0x111114, 0xF4F4F6)
    /// Schrift auf Tinte.
    static let onInk = bg
    /// Nebentext.
    static let mute = dyn(0x646B78, 0x9BA1AC)
    /// Haarlinien und feine Ränder.
    static let line = dyn(0xE8EAEE, 0x26272E)
    /// Stiel, geschehen.
    static let stem = dyn(0xA9B1BD, 0x69707D)
    /// Stiel, geschätzt; nicht notiert.
    static let stemSoft = dyn(0xCDD2DA, 0x454954)
    /// Graue Zeichen: Stimmungsblumen, vergangene mögliche Tage, leere Kreise.
    static let passed = dyn(0x8A919D, 0x8A919D)
    /// Koralle der Blüten, nie Text auf Hell (3,1:1 auf Weiß).
    static let coral = dyn(0xF2655A, 0xF2655A)
    /// Band der Periodentage im Kalender; darauf stehen die Blüten in `action` (mindestens 3:1).
    static let band = dyn(0xFBCDC7, 0x5A2723)
    /// Koralle für Schrift und Verweise.
    static let coralText = dyn(0xB8392F, 0xFF8A80)
    /// Fläche des Hauptknopfs und der Schalter: hell mit weißer Schrift 4,52:1, dunkel mit dunkler Schrift 6,4:1.
    static let action = dyn(0xD0473C, 0xF2655A)
    /// Schrift auf `action`.
    static let onAction = dyn(0xFFFFFF, 0x0B0B0F)
    /// Akzent für den Kern (Theme `accent`): derselbe Ton wie der Hauptknopf.
    static let coreAccent = action
    static let onCoreAccent = onAction
    /// Vergangene Periode an der Pflanze: blasser als das, was kommt.
    static let coralPast = dyn(0xF7A9A2, 0x9A4A43)
    /// Fruchtbare Tage (geschätzt): überall dieselbe hellblaue Fläche.
    static let fertileBand = dyn(0xC3DEFB, 0x1B4066)
    /// Kräftiges Blau, nur als Punkt: Eisprung, und je Tag im Bild zum Kinderwunsch (Einstieg). Nie Schrift.
    static let fertile = dyn(0x3B8FE8, 0x5AA8F5)
    static let fertileText = dyn(0x1D5FAF, 0x8CC4FA)
}

/// Schrift: überall SF Pro. Diese Stufen wachsen von selbst mit der eingestellten Schriftgröße; die eigenen Größen (32, 44,
/// 60, 68) stehen als `AppTitle` und `BigNumber` in Bausteine.swift.
enum Typo {
    /// Zwischentitel, 20 halbfett.
    static let section = Font.system(.title3, design: .default, weight: .semibold)
    /// Temperatur im Eintragen-Blatt.
    static let figure = Font.system(.title, design: .default, weight: .regular)
    /// Text, 17.
    static let body = Font.system(.body, design: .default, weight: .regular)
    static let bodyStrong = Font.system(.body, design: .default, weight: .semibold)
    /// Nebentext, 15.
    static let label = Font.system(.subheadline, design: .default, weight: .regular)
    static let labelStrong = Font.system(.subheadline, design: .default, weight: .semibold)
    /// Kleingedrucktes, 13.
    static let note = Font.system(.footnote, design: .default, weight: .regular)
}
