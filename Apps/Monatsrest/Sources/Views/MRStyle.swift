import SwiftUI
import UIKit
import PhotoCore

// Zentrale Stil-Werte von Quedo („Tagspur“: Weiß, Irisviolett, Manrope für Zahlen und Titel, DM Sans für Text).
// Alle Bildschirme nehmen Farben, Schriften, Radien und Linien NUR von hier (`MR.ac`, `.mr(.body)` …).

/// Aussehen: wie das iPhone, immer hell, immer dunkel.
enum MRAppearance {
    static let key = "mr.appearance"
    static let choices = [0, 1, 2]

    static func title(_ value: Int) -> String {
        switch value {
        case 1: return T("look.light")
        case 2: return T("look.dark")
        default: return T("lang.system")
        }
    }

    static func scheme(_ value: Int) -> ColorScheme? {
        switch value {
        case 1: return .light
        case 2: return .dark
        default: return nil
        }
    }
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
    /// Satz der Begrüßung (38 pt, leicht).
    case headline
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
    /// Tage unter der Rampe (12 pt).
    case axis
    case axisStrong
    /// Beträge in Zeilen (gleich breite Ziffern).
    case money
    case moneySmall
    /// Werte im Bon-Ergebnis (17 pt).
    case value
    /// „pro Tag noch“ (17 pt, mittel).
    case moneyStrong
    /// „Danach pro Tag noch“ (22 pt).
    case moneyLarge
    /// Rest eines Topfs (20 pt).
    case potAmount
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
        case .big, .hero, .figure, .sentence, .sentenceStrong, .unit, .unitLarge, .title, .headline, .titleSmall, .dayHead, .sectionHead: return .head
        case .money, .moneySmall, .value, .moneyStrong, .moneyLarge, .digit, .perDay, .potAmount: return .number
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
        case .title: return 30
        case .headline: return 38
        case .titleSmall: return 17
        case .dayHead: return 15
        case .section, .field: return 13
        case .body, .bodyStrong, .bodyBold: return 15
        case .bodyLarge: return 16
        case .pill: return 14
        case .note, .noteStrong: return 13
        case .caption, .captionStrong: return 11
        case .axis, .axisStrong: return 12
        case .money: return 15
        case .moneySmall: return 13
        case .value, .moneyStrong: return 17
        case .moneyLarge: return 22
        case .perDay: return 25
        case .potAmount: return 20
        case .sectionHead: return 18
        case .digit: return 26
        case .tab: return 11
        case .button: return 16
        }
    }

    var textStyle: Font.TextStyle {
        switch self {
        case .big, .hero, .headline: return .largeTitle
        case .figure, .sentence, .sentenceStrong, .unit, .unitLarge, .title: return .title
        case .digit, .moneyLarge, .perDay: return .title2
        case .sectionHead, .potAmount: return .title3
        case .titleSmall, .button, .value, .moneyStrong, .bodyLarge: return .headline
        case .dayHead, .body, .bodyStrong, .bodyBold, .money, .pill: return .subheadline
        case .section, .field, .note, .noteStrong, .moneySmall: return .footnote
        case .caption, .captionStrong, .axis, .axisStrong, .tab: return .caption2
        }
    }

    /// Schnitt; `light` ist der leichte Schnitt des Stils (Frühlicht 300, Kobaltluft 200).
    func weight(light: MRWeight) -> MRWeight {
        switch self {
        case .big, .hero, .figure, .sentence, .unit, .unitLarge, .headline: return light
        case .titleSmall, .dayHead, .section, .sectionHead, .field, .bodyStrong, .pill, .tab, .button, .moneyStrong, .sentenceStrong: return .medium
        case .bodyBold, .noteStrong, .captionStrong, .axisStrong, .perDay: return .semibold
        case .title, .body, .bodyLarge, .note, .caption, .axis, .money, .moneySmall, .value, .moneyLarge, .digit, .potAmount: return .regular
        }
    }

    /// Laufweite in em.
    var trackingEm: CGFloat {
        switch self {
        case .big, .hero, .figure, .unit, .unitLarge: return -0.045
        case .sentence, .sentenceStrong, .title, .headline, .titleSmall, .sectionHead: return -0.02
        case .money, .moneySmall, .value, .moneyStrong, .moneyLarge, .perDay, .potAmount: return -0.01
        default: return 0
        }
    }

    /// Gleich breite Ziffern.
    var tabular: Bool {
        switch self {
        // Große einzelne Zahlen stehen nicht untereinander: natürliche Breiten, sonst rückt eine führende 1 vom Rand ab.
        case .money, .moneySmall, .value, .moneyStrong, .moneyLarge, .digit, .potAmount: return true
        default: return false
        }
    }
}

/// Alle Werte des Stils.
struct MRStyle {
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
    /// Sanfte Akzentfläche: Rampe, gewählte Kategorie, Hinweisleiste.
    let tintHex: MRHex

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
    var tint: Color { tintHex.color }

    /// Farbe aktiver Elemente (Menüleiste, gewählter Wert).
    var active: Color { ac }
    /// Gewählte Pille: Fläche und Schrift.
    var selectedFill: Color { tint }
    var selectedText: Color { ac }
    /// Hinweisleiste „… gebucht · Rückgängig“.
    var toastFill: Color { tint }
    var toastText: Color { ink }
    var toastAction: Color { ac }
    /// Spur eines Balkens.
    var trackHex: MRHex { MRHex(0xEEF0F5, 0x2A2E39) }
    /// Bisheriger Verlauf neben dem neuen (Kurve beim Tippen).
    var was: Color { MRHex(0xB9ACE8, 0x6A59A6).color }
    var track: Color { trackHex.color }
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

    /// Eingebettet: Manrope (Zahlen, Titel) und DM Sans (Text), Dateien in Resources/Fonts.
    static let current = MRStyle(
        bgHex: MRHex(0xFFFFFF, 0x15171E), surfHex: MRHex(0xF6F7FB, 0x1F222B), inkHex: MRHex(0x20232E, 0xECEEF4),
        subHex: MRHex(0x606678, 0xA4AABA), muteHex: MRHex(0x6B7184, 0x8E94A7), hairHex: MRHex(0xEDF0F5, 0x252934),
        lineHex: MRHex(0xDCE0E9, 0x343947), acHex: MRHex(0x6542CE, 0xA690F7), overHex: MRHex(0xC2405A, 0xEC7C96),
        acsoftHex: MRHex(0xF2EFFF, 0x2B2448), btnHex: MRHex(0x6542CE, 0x7B5CE6), onBtnHex: MRHex(0xFFFFFF, 0xFFFFFF),
        barHex: MRHex(0xC9CDD6, 0x4D5365), okHex: MRHex(0x24734E, 0x55C08E), tintHex: MRHex(0xF2EFFF, 0x2B2448),
        headFont: .custom("Manrope", weights: [.light, .regular, .medium, .semibold]),
        textFont: .custom("DMSans", weights: [.regular, .medium, .semibold]),
        numberFont: .custom("Manrope", weights: [.light, .regular, .medium, .semibold]),
        lightWeight: .light, radius: 18, radiusSmall: 12, shadow: false
    )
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

/// Abschnittsname über einem Wert („Monatsrest“), normal geschrieben.
struct MRField: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).mr(.field).foregroundStyle(MR.sub)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Seitentitel. Wächst mit der Schrift bis 44 pt und wird nur so klein, dass das längste Wort in eine Zeile passt:
/// „Kontoauszug“ bricht nie mitten im Wort.
struct MRTitle: View {
    let text: String
    @ScaledMetric(relativeTo: .title) private var wanted: CGFloat = 30

    init(_ text: String) { self.text = text }

    var body: some View {
        let size = Self.size(text, wanted: wanted, width: UIScreen.main.bounds.width - 48)
        Text(text)
            .font(Font.custom(Self.fontName, fixedSize: size))
            .tracking(size * -0.02)
            .foregroundStyle(MR.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    static let fontName = "Manrope-Regular"

    /// Größte Schrift bis 44 pt, bei der jedes Wort in `width` passt.
    static func size(_ text: String, wanted: CGFloat, width: CGFloat) -> CGFloat {
        let size = min(wanted, 44)
        let font = UIFont(name: fontName, size: size) ?? UIFont.systemFont(ofSize: size)
        let widest = text.split(whereSeparator: \.isWhitespace)
            .map { (String($0) as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        return widest > width ? (size * width / widest).rounded(.down) : size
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
        let height: CGFloat = compact ? 44 : 54
        let primary = kind == .primary
        let round = kind == .round
        let shape = RoundedRectangle(cornerRadius: height / 2, style: .continuous)
        return configuration.label
            .mr(.button)
            .multilineTextAlignment(.center)
            .padding(.vertical, 6)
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
                .frame(minHeight: 44)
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

/// Schalter in iOS-Form (44 × 26): an = `active`, aus = `bar`, Knopf weiß.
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
                    Capsule(style: .continuous).fill(configuration.isOn ? MR.active : MR.bar)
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

/// Hinweistext in einem leeren Feld, gut lesbar statt blassgrau.
func MRPrompt(_ text: String) -> Text { Text(verbatim: text).foregroundStyle(MR.mute) }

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

/// Zeile aus Name und Wert: nebeneinander, bei sehr großer Schrift untereinander.
struct MRRow<Leading: View, Value: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var minHeight: CGFloat = 60
    var padding: CGFloat = 10
    @ViewBuilder var leading: Leading
    @ViewBuilder var value: Value

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 4) {
                    leading
                    value
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(alignment: .center, spacing: 12) {
                    leading
                    Spacer(minLength: 8)
                    value
                }
            }
        }
        .padding(.vertical, padding)
        .frame(minHeight: minHeight)
        .contentShape(Rectangle())
    }
}

/// Betrag zum Tippen: Zifferntastatur, Währung daneben. Bei großer Schrift links, sonst rechtsbündig.
struct MRAmountField: View {
    let label: String
    @Binding var text: String
    let currency: String
    var type: MRType = .moneyLarge
    /// Tastatur gleich öffnen.
    var opensKeyboard = false
    @FocusState private var focused: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let large = typeSize.isAccessibilitySize
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            TextField(label, text: $text, prompt: MRPrompt("0"))
                .keyboardType(.decimalPad)
                .multilineTextAlignment(large ? .leading : .trailing)
                .font(MR.font(type))
                .foregroundStyle(MR.ink)
                .focused($focused)
                .frame(minWidth: 90, maxWidth: large ? CGFloat.infinity : 170)
                .accessibilityLabel(label)
            Text(MRCurrency.symbol(currency)).mr(.body).foregroundStyle(MR.sub).accessibilityHidden(true)
        }
        .frame(minHeight: 44)
        .onAppear { if opensKeyboard { focused = true } }
    }
}

/// Blatt zum Eingeben: „Abbrechen“ und „Sichern“ oben, großer Titel, Felder als Zeilen auf Weiß.
struct MRForm<Content: View>: View {
    let title: String
    let canSave: Bool
    let onCancel: () -> Void
    let onSave: () -> Void
    @ViewBuilder var content: Content

    var body: some View {
        // Der Rahmen ist nur für „Fertig“ über der Zifferntastatur da; seine Leiste bleibt unsichtbar.
        NavigationStack {
            page.toolbar(.hidden, for: .navigationBar)
        }
        .tint(MR.ac)
    }

    private var page: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: onCancel) { MRLink(T("common.cancel"), color: MR.sub) }
                    .buttonStyle(.plain)
                Spacer(minLength: 8)
                Button(action: onSave) { MRLink(T("common.save"), type: .bodyStrong, color: canSave ? MR.ac : MR.mute) }
                    .buttonStyle(.plain)
                    .disabled(!canSave)
                    .accessibilityIdentifier("save")
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.horizontal, 24)
            .padding(.top, 14)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    MRTitle(title)
                        .padding(.top, 14)
                        .padding(.bottom, 18)
                    content
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .mrScreen()
        // Die Zifferntastatur hat keine eigene Taste zum Schließen.
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(T("common.done")) { MRKeyboard.dismiss() }
            }
        }
    }
}

enum MRKeyboard {
    @MainActor
    static func dismiss() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
