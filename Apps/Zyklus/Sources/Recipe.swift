import SwiftUI
import PhotoCore

/// Das "Rezept" dieser App: alles, was sie vom Kern unterscheidet.
/// Zyklusbuch ist ein reines Tagebuch: keine Fotos, keine KI, kein Server, kein Konto. Nichts verlässt das iPhone,
/// außer die Nutzerin teilt den Bericht selbst.
enum AppRecipe {
    static let appID = "zyklus"

    /// Stil „Taschenkalender“ (Entwurfssatz 2, entwuerfe/v2/stile.json, Empfehlung): kühles Graupapier, Stempelrot,
    /// Kopierstift-Blau, Senf; Lineatur statt Karten, 3-pt-Ecken, keine Schatten, keine Verläufe.
    /// Aufbau-Variante (SOLL.md Nr. 11): floating · counter · tiles · mittig · planThenMain · calm · calm · none · cards ·
    /// outlined · block, solid · grouped · default, heavy.
    static let theme: Theme = {
        var theme = Theme(
            accent: Palette.stampText,
            accentSecondary: Palette.pencil,
            onAccent: Palette.onStamp,
            fontDesign: .default,
            cornerRadius: 3,
            scanSymbol: "plus",
            surface: .outlined,
            buttonShape: .block,
            buttonFill: .solid,
            backdrop: .grouped,
            headingWeight: .heavy,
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
        displayName: "Zyklusbuch",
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
        texts: [
            "paywall.calm.cancel": T("paywall.cancel")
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
            PaywallBenefit(systemImage: "thermometer.medium", text: T("paywall.b.fertility"), premiumValue: "✓"),
            PaywallBenefit(systemImage: "doc.richtext", text: T("paywall.b.reportAll"), premiumValue: "✓")
        ],
        symbol: "calendar.circle",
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
            OnboardingQuestion(
                id: "welcome", title: T("q.welcome.title"), subtitle: T("q.welcome.sub"),
                kind: .info(systemImage: "calendar.circle", bullets: [T("q.welcome.b1"), T("q.welcome.b2"), T("q.welcome.b3"), T("q.welcome.b4")])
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

/// Farben „Taschenkalender“ je Ansicht (hell, dunkel) getrennt gewählt (Handbuch Schritt 6). Alle Farben nur hier.
/// Kontraste (WCAG, gerechnet): Tinte auf Papier 15,4:1; Bleistiftgrau auf Papier 4,9:1 (dunkel 7,7:1);
/// Stempelrot als Schrift auf Papier 5,0:1 (dunkel 7,1:1); Weiß auf Stempelrot-Schrift 5,9:1; Kopierstift-Blau auf Papier 6,4:1.
enum Palette {
    static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    /// Kühles Graupapier: Hintergrund aller Bildschirme.
    static let paper = dyn(0xEDEDE7, 0x161615)
    /// Etwas helleres Blatt (Eingabefelder).
    static let sheet = dyn(0xF8F8F4, 0x232321)
    /// Tinte: Schrift und Linien.
    static let ink = dyn(0x1B1B1D, 0xEDEDE7)
    /// Bleistiftgrau: Nebentexte (mindestens 4,5:1 auf Papier).
    static let mute = dyn(0x66665F, 0xA9A9A0)
    /// Stempelrot als Fläche: Periode, Stempel.
    static let stamp = dyn(0xE2462C, 0xFF7A5E)
    /// Stempelrot als Schrift (dunkler für 4,5:1) und Akzent des Kerns.
    static let stampText = dyn(0xB8341C, 0xFF7A5E)
    /// Schrift auf Stempelrot und Kopierstift-Blau.
    static let onStamp = dyn(0xFFFFFF, 0x161615)
    /// Kopierstift-Blau: fruchtbare Tage (immer „geschätzt“), Schalter.
    static let pencil = dyn(0x2E46C4, 0x93A3FF)
    /// Senf: Eisprung (geschätzt).
    static let mustard = dyn(0xE9B925, 0xE0B23A)
    /// Ruhige Tage im Zyklusband und in den Zyklus-Zeilen.
    static let quiet = dyn(0xD3D3CC, 0x3A3A37)
}

/// Schrift-Rangordnung „Taschenkalender“: Schibsted Grotesk für Text, Sofia Sans Extra Condensed für Titel und Zahlen.
/// Alle Stufen wachsen mit der eingestellten Schriftgröße (`relativeTo:`). Fehlt eine Schrift, gilt die Systemschrift.
enum Typo {
    static let textRegular = "SchibstedGrotesk-Regular"
    static let textSemiBold = "SchibstedGrotesk-SemiBold"
    static let textExtraBold = "SchibstedGrotesk-ExtraBold"
    static let headExtraBold = "SofiaSansExtraCondensed-ExtraBold"
    static let headBlack = "SofiaSansExtraCondensed-Black"

    private static let hasText: Bool = UIFont(name: textRegular, size: 12) != nil
    private static let hasHead: Bool = UIFont(name: headBlack, size: 12) != nil

    private static func text(_ name: String, _ size: CGFloat, _ style: Font.TextStyle, _ weight: Font.Weight) -> Font {
        hasText ? Font.custom(name, size: size, relativeTo: style) : Font.system(size: size, weight: weight)
    }

    private static func head(_ name: String, _ size: CGFloat, _ style: Font.TextStyle, _ weight: Font.Weight) -> Font {
        hasHead ? Font.custom(name, size: size, relativeTo: style) : Font.system(size: size, weight: weight).width(.condensed)
    }

    /// Stufe 1: geschriebene Vorausschau auf „Heute“ (sehr groß, schmal).
    static let display = head(headBlack, 84, .largeTitle, .black)
    /// Stufe 2: Titel eines Bildschirms („Dezember“, „Regelmäßig.“, „Ich“).
    static let title = head(headBlack, 60, .largeTitle, .black)
    /// Titel im Eintragen-Blatt (Tag).
    static let sheetTitle = head(headBlack, 38, .title, .black)
    /// Zahl im Stempel.
    static let stampNumber = head(headBlack, 40, .title, .black)
    /// Kennzahl in Zeilen (Zyklustage, Temperatur).
    static let figure = head(headBlack, 28, .title2, .black)
    /// Ziffern im Kalender.
    static let calendarDay = head(headExtraBold, 22, .title3, .heavy)
    /// Stufe 3: Fließtext.
    static let body = text(textRegular, 17, .body, .regular)
    /// Einleitender Satz unter großen Titeln.
    static let lead = text(textRegular, 17, .body, .regular)
    /// Betonter Text, Knöpfe.
    static let bodyStrong = text(textExtraBold, 17, .body, .heavy)
    /// Beschriftung links in Zeilen.
    static let label = text(textSemiBold, 14, .subheadline, .semibold)
    /// Stufe 4: Zusatz, Legende.
    static let note = text(textRegular, 13, .footnote, .regular)
    /// Kleine Überzeile (mit Sperrung).
    static let kicker = text(textExtraBold, 12, .caption, .heavy)
}
