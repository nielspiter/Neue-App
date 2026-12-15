import SwiftUI
import UIKit
import PhotoCore

// Zentrale Stil-Werte von Monatsrest. Alle Bildschirme nehmen Farben, Schriften, Radien und Linien NUR von hier
// (`MR.ac`, `.mr(.body)` …). Standard ist „Tagspur“ (Ergebnis der Design-Abstimmung, `entwuerfe/abstimmung.md`;
// Werte aus Astras Entwurf: DM Sans + Manrope, Weiß, Irisviolett, keine schwarzen Knöpfe).
// Die vier Grundstile der Runde 2 (`entwuerfe/entwuerfe.json → stile[].vars / .dark`) bleiben wählbar.
// Gewählt wird im Profil (oder zum Ausprobieren `-mr.stil glashaus`).

/// Die Grundstile. Standard = Tagspur.
enum MRStil: String, CaseIterable, Identifiable, Sendable {
    case tagspur
    case fruehlicht
    case glashaus
    case himbeere
    case kobaltluft

    var id: String { rawValue }

    static let key = "mr.stil"
    static let standard: MRStil = .tagspur

    /// Gewählter Stil; unbekannte (alte) Werte fallen auf den Standard zurück.
    static var current: MRStil {
        MRStil(rawValue: UserDefaults.standard.string(forKey: key) ?? "") ?? standard
    }

    /// Gespeicherter Wert (Standard = leer).
    var storedValue: String { self == MRStil.standard ? "" : rawValue }

    /// Schlüssel für den Namen (`T("style.<raw>")`).
    var titleKey: String { "style.\(rawValue)" }
}

/// Farb-Paar hell/dunkel als Hex-Werte.
struct MRHex: Sendable {
    let light: UInt32
    let dark: UInt32

    init(_ light: UInt32, _ dark: UInt32) {
        self.light = light
        self.dark = dark
    }

    init(_ both: UInt32) {
        self.light = both
        self.dark = both
    }

    var color: Color {
        let light = light
        let dark = dark
        return Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}

/// Woher eine Schriftfamilie kommt: eingebettete Datei (PostScript-Vorsilbe) oder Systemschrift.
enum MRFontSource {
    /// Eingebettet, z. B. "Onest" → "Onest-Light". `weights` = vorhandene Schnitte.
    case custom(String, weights: [MRWeight])
    /// Systemschrift mit Gestaltung und Breite.
    case system(Font.Design, Font.Width?)
}

/// Schnitte (Namen = Teil des PostScript-Namens).
enum MRWeight: String, Sendable, CaseIterable {
    case extralight = "ExtraLight"
    case light = "Light"
    case regular = "Regular"
    case medium = "Medium"
    case semibold = "SemiBold"
    case bold = "Bold"

    var rank: Int {
        switch self {
        case .extralight: return 200
        case .light: return 300
        case .regular: return 400
        case .medium: return 500
        case .semibold: return 600
        case .bold: return 700
        }
    }

    var system: Font.Weight {
        switch self {
        case .extralight: return .ultraLight
        case .light: return .light
        case .regular: return .regular
        case .medium: return .medium
        case .semibold: return .semibold
        case .bold: return .bold
        }
    }
}

/// Schrift-Rangordnung (Dynamic Type über `relativeTo`).
enum MRType: Sendable {
    /// Monatsrest groß (68 pt, leicht).
    case big
    /// Betrag beim Tippen (84 pt, leicht).
    case hero
    /// Summen in Fix, Bon (44 pt, leicht).
    case figure
    /// Satz im Profil (27 pt, leicht) und seine hervorgehobenen Werte (mittel).
    case sentence
    case sentenceStrong
    /// Währungszeichen neben `big`/`figure` (30 pt).
    case unit
    /// Währungszeichen neben `hero` (36 pt).
    case unitLarge
    /// Seitentitel (28 pt).
    case title
    /// Kopf in Vollbild-Ansichten („Dezember“, „Bon gelesen“, 17 pt).
    case titleSmall
    /// Tageskopf in Buchungen (15 pt).
    case dayHead
    /// Abschnittsname („Monatsrest“, „Fix kommt noch“, 13 pt).
    case section
    /// Feldname über einem Wert (13 pt, wie `section`).
    case field
    /// Grundtext.
    case body
    case bodyStrong
    case bodyBold
    /// Etwas größerer Grundtext (16 pt, „im Monat“).
    case bodyLarge
    /// Pillen, Umschalter (14 pt).
    case pill
    /// Nebentext.
    case note
    case noteStrong
    /// Achse, kleine Hinweise (11 pt).
    case caption
    case captionStrong
    /// Beträge in Zeilen (gleich breite Ziffern).
    case money
    case moneySmall
    /// Werte im Bon-Ergebnis (17 pt).
    case value
    /// „pro Tag noch“ (17 pt, mittel).
    case moneyStrong
    /// „Danach pro Tag noch“ (22 pt).
    case moneyLarge
    /// „47,05 € pro Tag noch“ auf „Monat“ (25 pt, halbfett).
    case perDay
    /// Abschnittstitel („Ausgaben im Monat“, „Zahlungstage“, 19 pt, halbfett).
    case sectionHead
    /// Ziffern der Tastatur (26 pt).
    case digit
    /// Menüleiste.
    case tab
    /// Knopf.
    case button

    enum Family { case head, text, number }

    var family: Family {
        switch self {
        case .big, .hero, .figure, .sentence, .sentenceStrong, .unit, .unitLarge, .title, .titleSmall, .dayHead, .sectionHead: return .head
        case .money, .moneySmall, .value, .moneyStrong, .moneyLarge, .digit, .perDay: return .number
        default: return .text
        }
    }

    var size: CGFloat {
        switch self {
        case .big: return 68
        case .hero: return 84
        case .figure: return 44
        case .sentence, .sentenceStrong: return 27
        case .unit: return 30
        case .unitLarge: return 36
        case .title: return 28
        case .titleSmall: return 17
        case .dayHead: return 15
        case .section, .field: return 13
        case .body, .bodyStrong, .bodyBold: return 15
        case .bodyLarge: return 16
        case .pill: return 14
        case .note, .noteStrong: return 13
        case .caption, .captionStrong: return 11
        case .money: return 15
        case .moneySmall: return 13
        case .value, .moneyStrong: return 17
        case .moneyLarge: return 22
        case .perDay: return 25
        case .sectionHead: return 19
        case .digit: return 26
        case .tab: return 10.5
        case .button: return 16
        }
    }

    var textStyle: Font.TextStyle {
        switch self {
        case .big, .hero: return .largeTitle
        case .figure, .sentence, .sentenceStrong, .unit, .unitLarge, .title: return .title
        case .digit, .moneyLarge, .perDay: return .title2
        case .sectionHead: return .title3
        case .titleSmall, .button, .value, .moneyStrong, .bodyLarge: return .headline
        case .dayHead, .body, .bodyStrong, .bodyBold, .money, .pill: return .subheadline
        case .section, .field, .note, .noteStrong, .moneySmall: return .footnote
        case .caption, .captionStrong, .tab: return .caption2
        }
    }

    /// Schnitt; `light` ist der leichte Schnitt des Stils (Frühlicht 300, Kobaltluft 200).
    func weight(light: MRWeight) -> MRWeight {
        switch self {
        case .big, .hero, .figure, .sentence, .unit, .unitLarge: return light
        case .title, .titleSmall, .dayHead, .section, .field, .bodyStrong, .pill, .tab, .button, .moneyStrong, .sentenceStrong: return .medium
        case .bodyBold, .noteStrong, .captionStrong, .perDay, .sectionHead: return .semibold
        case .body, .bodyLarge, .note, .caption, .money, .moneySmall, .value, .moneyLarge, .digit: return .regular
        }
    }

    /// Laufweite in em.
    var trackingEm: CGFloat {
        switch self {
        case .big, .hero, .figure, .unit, .unitLarge: return -0.045
        case .sentence, .sentenceStrong, .title, .titleSmall, .sectionHead: return -0.02
        case .money, .moneySmall, .value, .moneyStrong, .moneyLarge, .perDay: return -0.01
        default: return 0
        }
    }

    /// Gleich breite Ziffern.
    var tabular: Bool {
        switch self {
        case .big, .hero, .figure, .money, .moneySmall, .value, .moneyStrong, .moneyLarge, .digit, .perDay: return true
        default: return false
        }
    }
}

/// Alle Werte eines Grundstils.
struct MRStyle {
    let stil: MRStil

    // Farben (CSS-Variablen der Entwürfe, hell / dunkel)
    let bgHex: MRHex      // --bg     Bildschirmgrund, Menüleiste
    let surfHex: MRHex    // --surf   wenige Flächen: Pille, Suchfeld, Tasten, Umschalter
    let inkHex: MRHex     // --ink    Text, große Zahlen, heutige Säule
    let subHex: MRHex     // --sub    Nebentext, Abschnittsnamen
    let muteHex: MRHex    // --mute   dritte Textstufe
    let hairHex: MRHex    // --hair   Trennlinien 1 pt
    let lineHex: MRHex    // --line   Umrisse (Rahmen-Knopf, Glas, Zukunfts-Säule)
    let acHex: MRHex      // --ac     Heute-Punkt, Cursor, Signal
    let overHex: MRHex    // --over   „über Plan“, knapp, „bitte prüfen“
    let acsoftHex: MRHex  // --acsoft Markierung auf dem Bon-Abbild
    let btnHex: MRHex     // --btn    Hauptknopf, ＋ in der Menüleiste
    let onBtnHex: MRHex   // --onbtn
    let barHex: MRHex     // --bar    Säulen im Plan
    let okHex: MRHex      // --ok     nur Erfolgsmeldung
    /// Sanfte Akzentfläche (`--tint`): ＋ in der Menüleiste, gewählte Kategorie, Hinweisleiste (nur Tagspur;
    /// die übrigen Stile nehmen hier `acsoft`).
    var tintHex: MRHex? = nil

    let headFont: MRFontSource
    let textFont: MRFontSource
    let numberFont: MRFontSource
    /// Leichter Schnitt für große Zahlen (`--wbig`).
    let lightWeight: MRWeight
    /// Ecken der Flächen (`--r`).
    let radius: CGFloat
    /// Ecken kleiner Flächen und Tasten (`--rs`).
    let radiusSmall: CGFloat
    /// Schatten für Hauptknopf und aktiven Umschalter (`--sh`, nur hell).
    let shadow: Bool
    /// Trennlinien.
    let hairline: CGFloat = 1
    /// Strichstärke der eigenen Symbole.
    let glyphStroke: CGFloat = 1.5

    var bg: Color { bgHex.color }
    var surf: Color { surfHex.color }
    var ink: Color { inkHex.color }
    var sub: Color { subHex.color }
    var mute: Color { muteHex.color }
    var hair: Color { hairHex.color }
    var line: Color { lineHex.color }
    var ac: Color { acHex.color }
    var over: Color { overHex.color }
    var acsoft: Color { acsoftHex.color }
    var btn: Color { btnHex.color }
    var onBtn: Color { onBtnHex.color }
    var bar: Color { barHex.color }
    var ok: Color { okHex.color }
    var tint: Color { (tintHex ?? acsoftHex).color }

    /// Tagspur: Violett für Handlung und Auswahl, Text-Verweise statt Rund-Knöpfen.
    var isTagspur: Bool { stil == .tagspur }
    /// Farbe aktiver Elemente (Menüleiste, gewählter Wert): Tagspur `ac`, sonst `ink`.
    var active: Color { isTagspur ? ac : ink }
    /// Gewählte Pille: Fläche und Schrift.
    var selectedFill: Color { isTagspur ? tint : ink }
    var selectedText: Color { isTagspur ? ac : bg }
    /// ＋ in der Menüleiste: Tagspur hell-violette Fläche mit violettem Zeichen, sonst Hauptknopf-Farben.
    var plusFill: Color { isTagspur ? tint : btn }
    var plusText: Color { isTagspur ? ac : onBtn }
    /// Hinweisleiste „… gebucht · Rückgängig“: Tagspur hell, sonst dunkel.
    var toastFill: Color { isTagspur ? tint : ink }
    var toastText: Color { isTagspur ? ink : bg }
    var toastAction: Color { isTagspur ? ac : bg }
    /// Ecken des Hauptknopfs (Tagspur `--radius`, sonst Kapsel).
    func buttonRadius(height: CGFloat) -> CGFloat { isTagspur ? radius : height / 2 }
    /// Papier des Bon-Abbilds: hell weiß, dunkel wie `surf`.
    var paper: Color { MRHex(0xFFFFFF, surfHex.dark).color }

    // MARK: Schrift

    func font(_ type: MRType) -> Font {
        let source: MRFontSource
        switch type.family {
        case .head: source = headFont
        case .text: source = textFont
        case .number: source = numberFont
        }
        let weight = type.weight(light: lightWeight)
        let base: Font
        switch source {
        case .custom(let prefix, let weights):
            let name = "\(prefix)-\(Self.nearest(weight, in: weights).rawValue)"
            if Self.isInstalled(name) {
                base = Font.custom(name, size: type.size, relativeTo: type.textStyle)
            } else {
                // Schriftdatei fehlt: ruhig auf die Systemschrift ausweichen.
                base = Self.systemFont(type, weight: weight, design: .default, width: nil)
            }
        case .system(let design, let width):
            base = Self.systemFont(type, weight: weight, design: design, width: width)
        }
        return type.tabular ? base.monospacedDigit() : base
    }

    func tracking(_ type: MRType) -> CGFloat {
        type.trackingEm * type.size
    }

    private static func systemFont(_ type: MRType, weight: MRWeight, design: Font.Design, width: Font.Width?) -> Font {
        // Systemschrift wächst mit Dynamic Type wie die eingebetteten Schriften (`relativeTo`).
        let scaled = UIFontMetrics(forTextStyle: uiStyle(type.textStyle)).scaledValue(for: type.size)
        let font = Font.system(size: scaled, weight: weight.system, design: design)
        if let width { return font.width(width) }
        return font
    }

    private static var installed: [String: Bool] = [:]

    private static func isInstalled(_ name: String) -> Bool {
        if let known = installed[name] { return known }
        let found = UIFont(name: name, size: 12) != nil
        installed[name] = found
        return found
    }

    private static func uiStyle(_ style: Font.TextStyle) -> UIFont.TextStyle {
        switch style {
        case .largeTitle: return .largeTitle
        case .title: return .title1
        case .title2: return .title2
        case .title3: return .title3
        case .headline: return .headline
        case .subheadline: return .subheadline
        case .callout: return .callout
        case .footnote: return .footnote
        case .caption: return .caption1
        case .caption2: return .caption2
        default: return .body
        }
    }

    private static func nearest(_ wanted: MRWeight, in weights: [MRWeight]) -> MRWeight {
        guard !weights.isEmpty else { return wanted }
        return weights.min { abs($0.rank - wanted.rank) < abs($1.rank - wanted.rank) } ?? wanted
    }

    // MARK: Auswahl

    private static var cache: MRStyle?

    /// Gewählter Grundstil (wird beim Wechsel neu gebaut; die Ansichten bauen sich über `.id` neu auf).
    static var current: MRStyle {
        let stil = MRStil.current
        if let cache, cache.stil == stil { return cache }
        let made = make(stil)
        cache = made
        return made
    }

    // MARK: Die vier Grundstile

    static func make(_ stil: MRStil) -> MRStyle {
        switch stil {
        case .tagspur:
            // Eingebettet: Manrope (Zahlen, Titel) + DM Sans (Text), Dateien in Resources/Fonts.
            // Hell = Astras CSS-Variablen; dunkel abgeleitet (kühles Dunkelgrau, Violett heller).
            let manrope = MRFontSource.custom("Manrope", weights: [.light, .regular, .medium, .semibold])
            let dmsans = MRFontSource.custom("DMSans", weights: [.regular, .medium, .semibold])
            var style = MRStyle(
                stil: stil,
                bgHex: MRHex(0xFFFFFF, 0x15171E), surfHex: MRHex(0xF6F7FB, 0x1F222B), inkHex: MRHex(0x20232E, 0xECEEF4),
                subHex: MRHex(0x606678, 0xA4AABA), muteHex: MRHex(0x7B8194, 0x80869A), hairHex: MRHex(0xEDF0F5, 0x252934),
                lineHex: MRHex(0xDCE0E9, 0x343947), acHex: MRHex(0x6542CE, 0xA690F7), overHex: MRHex(0xAD3956, 0xEC7C96),
                acsoftHex: MRHex(0xF2EFFF, 0x2B2448), btnHex: MRHex(0x6542CE, 0x7B5CE6), onBtnHex: MRHex(0xFFFFFF, 0xFFFFFF),
                barHex: MRHex(0xA0AEC7, 0x4D5B78), okHex: MRHex(0x24734E, 0x55C08E),
                headFont: manrope, textFont: dmsans, numberFont: manrope,
                lightWeight: .light, radius: 18, radiusSmall: 12, shadow: false
            )
            style.tintHex = MRHex(0xF2EFFF, 0x2B2448)
            return style
        case .fruehlicht:
            // Eingebettet: Onest (Zahlen, Titel) + Figtree (Text), Dateien in Resources/Fonts.
            let onest = MRFontSource.custom("Onest", weights: [.light, .regular, .medium, .semibold])
            let figtree = MRFontSource.custom("Figtree", weights: [.regular, .medium, .semibold])
            return MRStyle(
                stil: stil,
                bgHex: MRHex(0xFFFFFF, 0x0E0F12), surfHex: MRHex(0xF4F5F7, 0x1A1C21), inkHex: MRHex(0x15171C, 0xF2F3F5),
                subHex: MRHex(0x5F6470, 0xA3A8B2), muteHex: MRHex(0x9A9FA9, 0x6C717B), hairHex: MRHex(0xE8EAEE, 0x26292F),
                lineHex: MRHex(0xD5D8DE, 0x343841), acHex: MRHex(0xFF5A3C, 0xFF6E52), overHex: MRHex(0xFF5A3C, 0xFF6E52),
                acsoftHex: MRHex(0xFFE7E1, 0x3A1E18), btnHex: MRHex(0x15171C, 0xF2F3F5), onBtnHex: MRHex(0xFFFFFF, 0x0E0F12),
                barHex: MRHex(0xCDD1D8, 0x3A3E47), okHex: MRHex(0x1F8A5B, 0x4CC08A),
                headFont: onest, textFont: figtree, numberFont: onest,
                lightWeight: .light, radius: 20, radiusSmall: 12, shadow: true
            )
        case .glashaus:
            // Red Hat Display/Text noch nicht eingebettet: Systemschrift bis zur Entscheidung.
            return MRStyle(
                stil: stil,
                bgHex: MRHex(0xF2F4F6, 0x0F1211), surfHex: MRHex(0xFFFFFF, 0x1A1F1C), inkHex: MRHex(0x121815, 0xEEF2EF),
                subHex: MRHex(0x5A635E, 0xA0A9A4), muteHex: MRHex(0x97A09B, 0x6B746F), hairHex: MRHex(0xE1E5E8, 0x262C29),
                lineHex: MRHex(0xCED4D8, 0x333A36), acHex: MRHex(0x1E9E52, 0x3CC273), overHex: MRHex(0xD9472B, 0xFF6E52),
                acsoftHex: MRHex(0xE2F3E8, 0x173322), btnHex: MRHex(0x1E9E52, 0x3CC273), onBtnHex: MRHex(0xFFFFFF, 0x0F1211),
                barHex: MRHex(0xC5CCC8, 0x3A423E), okHex: MRHex(0x1E9E52, 0x3CC273),
                headFont: .system(.default, nil), textFont: .system(.default, nil), numberFont: .system(.default, nil),
                lightWeight: .light, radius: 18, radiusSmall: 12, shadow: false
            )
        case .himbeere:
            // Bricolage Grotesque/Albert Sans noch nicht eingebettet: Systemschrift bis zur Entscheidung.
            return MRStyle(
                stil: stil,
                bgHex: MRHex(0xFFFFFF, 0x100F13), surfHex: MRHex(0xF5F5F8, 0x1C1B21), inkHex: MRHex(0x17151C, 0xF3F2F6),
                subHex: MRHex(0x615E69, 0xA9A6B1), muteHex: MRHex(0x9E9BA6, 0x706D78), hairHex: MRHex(0xEAE9EF, 0x28262E),
                lineHex: MRHex(0xD8D6DE, 0x36343D), acHex: MRHex(0xE2336B, 0xFF5C8F), overHex: MRHex(0xE2336B, 0xFF5C8F),
                acsoftHex: MRHex(0xFCE6EE, 0x3A1726), btnHex: MRHex(0xE2336B, 0xFF5C8F), onBtnHex: MRHex(0xFFFFFF, 0x100F13),
                barHex: MRHex(0xD3D1DA, 0x3C3A43), okHex: MRHex(0x2A8C5F, 0x4CC08A),
                headFont: .system(.default, nil), textFont: .system(.default, nil), numberFont: .system(.default, nil),
                lightWeight: .light, radius: 22, radiusSmall: 14, shadow: true
            )
        case .kobaltluft:
            // Geist/Instrument Sans noch nicht eingebettet: Systemschrift bis zur Entscheidung.
            return MRStyle(
                stil: stil,
                bgHex: MRHex(0xF7F8FA, 0x0B0E14), surfHex: MRHex(0xFFFFFF, 0x161A22), inkHex: MRHex(0x0E1422, 0xEEF1F6),
                subHex: MRHex(0x59606E, 0xA1A8B5), muteHex: MRHex(0x979DAA, 0x6A7180), hairHex: MRHex(0xE4E7EC, 0x232835),
                lineHex: MRHex(0xD0D5DD, 0x313746), acHex: MRHex(0x2F5BEA, 0x6E8DFF), overHex: MRHex(0xD9472B, 0xFF6E52),
                acsoftHex: MRHex(0xE6ECFD, 0x18234A), btnHex: MRHex(0x2F5BEA, 0x6E8DFF), onBtnHex: MRHex(0xFFFFFF, 0x0B0E14),
                barHex: MRHex(0xC9CED8, 0x363C4A), okHex: MRHex(0x1F8A5B, 0x4CC08A),
                headFont: .system(.default, nil), textFont: .system(.default, nil), numberFont: .system(.default, nil),
                lightWeight: .extralight, radius: 16, radiusSmall: 10, shadow: true
            )
        }
    }
}

/// Kurzname für die Bildschirme: `MR.ac`, `MR.font(.note)` …
var MR: MRStyle { MRStyle.current }

// MARK: - Bausteine aus den Stil-Werten

struct MRTextModifier: ViewModifier {
    let type: MRType

    func body(content: Content) -> some View {
        let style = MR
        return content
            .font(style.font(type))
            .tracking(style.tracking(type))
    }
}

/// Weicher Schatten (`--sh`): nur Hauptknopf und aktiver Teil des Umschalters, nur im hellen Modus.
struct MRShadow: ViewModifier {
    var active = true
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        let on = active && MR.shadow && scheme == .light
        let tone = Color(red: 17 / 255, green: 20 / 255, blue: 28 / 255)
        return content
            .shadow(color: on ? tone.opacity(0.04) : Color.clear, radius: on ? 1 : 0, x: 0, y: on ? 1 : 0)
            .shadow(color: on ? tone.opacity(0.06) : Color.clear, radius: on ? 10 : 0, x: 0, y: on ? 6 : 0)
    }
}

extension View {
    /// Schrift-Rangstufe aus dem Stil (Schrift, Laufweite).
    func mr(_ type: MRType) -> some View { modifier(MRTextModifier(type: type)) }

    /// Fläche des Bildschirms (Hintergrund bis unter die Leisten).
    func mrScreen() -> some View {
        background(MR.bg.ignoresSafeArea())
    }

    /// Weicher Schatten des Stils.
    func mrShadow(_ active: Bool = true) -> some View { modifier(MRShadow(active: active)) }

    /// Ruhige Fläche (`surf`) mit runden Ecken.
    func mrSurface(radius: CGFloat? = nil) -> some View {
        background(MR.surf, in: RoundedRectangle(cornerRadius: radius ?? MR.radius, style: .continuous))
    }

    /// Feiner Umriss (1 pt `line`) mit runden Ecken.
    func mrOutline(radius: CGFloat? = nil, color: Color? = nil, width: CGFloat = 1) -> some View {
        overlay {
            RoundedRectangle(cornerRadius: radius ?? MR.radius, style: .continuous)
                .strokeBorder(color ?? MR.line, lineWidth: width)
        }
    }
}

/// Trennlinie: 1 pt `hair` (oder gestrichelt).
struct MRRule: View {
    var dashed = false
    var color: Color?

    var body: some View {
        MRLineShape()
            .stroke(color ?? MR.hair, style: StrokeStyle(lineWidth: MR.hairline, dash: dashed ? [2, 3] : []))
            .frame(height: MR.hairline)
            .accessibilityHidden(true)
    }
}

struct MRLineShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return p
    }
}

/// Senkrechte 1-pt-Linie (Spalten „Fix kommt noch“).
struct MRVLine: View {
    var color: Color?

    var body: some View {
        Rectangle().fill(color ?? MR.hair).frame(width: MR.hairline)
            .accessibilityHidden(true)
    }
}

/// Abschnittsname über einem Wert („Monatsrest“), normal geschrieben.
struct MRField: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).mr(.field).foregroundStyle(MR.sub)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Knopf-Arten: Hauptknopf (Kapsel `btn`), Rahmen (Kapsel 1 pt `line`), rund (52 × 52 für ein Symbol).
enum MRButtonKind {
    case primary
    case frame
    case round
}

struct MRButtonStyle: ButtonStyle {
    var kind: MRButtonKind = .primary
    var compact = false

    func makeBody(configuration: Configuration) -> some View {
        let style = MR
        let height: CGFloat = compact ? 44 : 52
        let primary = kind == .primary
        let round = kind == .round
        let shape = RoundedRectangle(cornerRadius: style.buttonRadius(height: height), style: .continuous)
        return configuration.label
            .mr(.button)
            .lineLimit(1)
            .foregroundStyle(primary ? style.onBtn : style.ink)
            .padding(.horizontal, round ? 0 : 16)
            .frame(minWidth: round ? height : nil, maxWidth: round ? height : CGFloat.infinity, minHeight: height)
            .background(primary ? style.btn : style.bg, in: shape)
            .overlay {
                if !primary { shape.strokeBorder(style.line, lineWidth: 1) }
            }
            .mrShadow(primary)
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(shape)
    }
}

/// Kapsel-Wort (Filter, Vorschläge); gewählt = Fläche `selectedFill` (Tagspur hell-violett, sonst `ink`).
struct MRPill: View {
    let title: String
    var selected = false
    var glyph: MRGlyph?

    var body: some View {
        HStack(spacing: 4) {
            Text(title).mr(.pill).lineLimit(1)
            if let glyph { MRIcon(glyph: glyph, size: 12) }
        }
        .foregroundStyle(selected ? MR.selectedText : MR.ink)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .frame(minHeight: 34)
        .background(selected ? MR.selectedFill : Color.clear, in: Capsule(style: .continuous))
        .overlay(Capsule(style: .continuous).strokeBorder(selected ? MR.selectedFill : MR.line, lineWidth: 1))
        .contentShape(Capsule(style: .continuous))
    }
}

/// Pille „● 46,50 € pro Tag noch“ auf `surf`.
struct MRPerDayPill: View {
    let amount: String
    let label: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Circle().fill(MR.ac).frame(width: 6, height: 6)
                .alignmentGuide(.firstTextBaseline) { d in d[.bottom] + 3 }
            Text(amount).mr(.moneyStrong).foregroundStyle(MR.ink).lineLimit(1)
            Text(label).mr(.body).foregroundStyle(MR.ink).lineLimit(1).minimumScaleFactor(0.8)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(MR.surf, in: Capsule(style: .continuous))
    }
}

/// Punkt + Hinweis („● gut lesbar“, „● bitte prüfen“) statt Stempel.
struct MRCheckNote: View {
    let text: String
    var warn = false

    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(warn ? MR.over : MR.bar).frame(width: 6, height: 6)
            Text(text).mr(.note).foregroundStyle(MR.sub).lineLimit(1)
        }
        .fixedSize()
    }
}

/// Umschalter als Kapsel auf `surf`; aktiver Teil `bg` mit Schatten.
struct MRSegment<Value: Hashable>: View {
    let options: [(value: Value, title: String)]
    @Binding var selection: Value

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(options.enumerated()), id: \.offset) { _, option in
                segment(option.value, option.title)
            }
        }
        .padding(3)
        .background(MR.surf, in: Capsule(style: .continuous))
    }

    private func segment(_ value: Value, _ title: String) -> some View {
        let active = value == selection
        return Button {
            if !active { Haptics.tick() }
            selection = value
        } label: {
            Text(title)
                .mr(.pill)
                .lineLimit(1)
                .foregroundStyle(active ? MR.ink : MR.sub)
                .padding(.horizontal, 14)
                .frame(minHeight: 38)
                .background {
                    if active {
                        Capsule(style: .continuous).fill(MR.bg).mrShadow()
                    }
                }
                .contentShape(Capsule(style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(active ? [.isSelected] : [])
    }
}

/// Runder Symbol-Knopf (Kreis 38 pt, 1 pt `line`): Profil, Schließen, Zurück, ＋.
struct MRRoundIcon: View {
    let glyph: MRGlyph
    var size: CGFloat = 38

    var body: some View {
        MRIcon(glyph: glyph, size: 20)
            .foregroundStyle(MR.active)
            .frame(width: size, height: size)
            .overlay(Circle().strokeBorder(MR.line, lineWidth: 1))
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
    }
}

/// Bildschirm-Kopf: Titel links, rechts etwas.
struct MRHeader<Trailing: View>: View {
    let title: String
    var subtitle: String?
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).mr(.title).foregroundStyle(MR.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle).mr(.note).foregroundStyle(MR.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 8)
            trailing
        }
    }
}

extension MRHeader where Trailing == EmptyView {
    init(title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
        self.trailing = EmptyView()
    }
}

/// Schalter in iOS-Form (44 × 26): an = `ink`, aus = `hair`, Knopf weiß.
struct MRToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
            Haptics.tick()
        } label: {
            HStack(spacing: 10) {
                configuration.label
                Spacer(minLength: 8)
                ZStack(alignment: configuration.isOn ? .trailing : .leading) {
                    Capsule(style: .continuous).fill(configuration.isOn ? MR.active : MR.hair)
                    Circle().fill(Color.white)
                        .frame(width: 22, height: 22)
                        .shadow(color: Color.black.opacity(0.12), radius: 1.5, x: 0, y: 1)
                        .padding(2)
                }
                .frame(width: 44, height: 26)
                .animation(.easeOut(duration: 0.15), value: configuration.isOn)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
        }
    }
}

/// Farbe eines Topfs im Posten-Streifen (erster Topf `ink`, zweiter `over`, dann `bar`, dann `mute`).
func mrSeriesColor(_ index: Int) -> Color {
    switch index {
    case 0: return MR.ink
    case 1: return MR.over
    case 2: return MR.bar
    default: return MR.mute
    }
}

/// Text-Verweis in Akzentfarbe („Profil“, „Alle“, „＋ Neu“) mit 44 pt Tippfläche.
struct MRLink: View {
    let title: String
    var type: MRType = .body
    var color: Color?

    init(_ title: String, type: MRType = .body, color: Color? = nil) {
        self.title = title
        self.type = type
        self.color = color
    }

    var body: some View {
        Text(title)
            .mr(type)
            .foregroundStyle(color ?? MR.ac)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }
}

/// Abschnittskopf: Titel links (Manrope halbfett), rechts optional ein Wert oder Verweis.
struct MRSectionHead<Trailing: View>: View {
    let title: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(title).mr(.sectionHead).foregroundStyle(MR.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            trailing
        }
    }
}

extension MRSectionHead where Trailing == EmptyView {
    init(title: String) {
        self.title = title
        self.trailing = EmptyView()
    }
}

/// Die offene Tagesmarke: zwei feine Striche (links gerade, rechts mit Knick), Markenzeichen von Tagspur.
struct MRDayMark: Shape {
    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 17
        let sy = rect.height / 29
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + 2 * sx, y: rect.minY + 3 * sy))
        p.addLine(to: CGPoint(x: rect.minX + 2 * sx, y: rect.minY + 26 * sy))
        p.move(to: CGPoint(x: rect.minX + 9 * sx, y: rect.minY + 3 * sy))
        p.addLine(to: CGPoint(x: rect.minX + 9 * sx, y: rect.minY + 18 * sy))
        p.addLine(to: CGPoint(x: rect.minX + 15 * sx, y: rect.minY + 24 * sy))
        return p
    }
}
