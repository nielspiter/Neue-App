import SwiftUI
import UIKit
import PhotoCore

// Zentrale Stil-Werte von Monatsrest (Bauvorlage `entwuerfe/theme-platz1.md`).
// Alle Bildschirme nehmen Farben, Schriften, Radien und Linien NUR von hier (`MR.ac`, `.mr(.body)` …).
// Die fünf Grundstile der Entwurfsrunde (`entwuerfe/entwuerfe.json → stile[].vars`) sind Fälle von `MRStil`;
// Standard ist Platz 1 „Überweisungsträger“. Gewählt wird im Profil (oder zum Ausprobieren `-mr.stil thermobon`).

/// Die fünf Grundstile. Platz 1 = Überweisungsträger.
enum MRStil: String, CaseIterable, Identifiable, Sendable {
    case ueberweisung
    case thermobon
    case einmachglas
    case endlospapier
    case wechselgeld

    var id: String { rawValue }

    static let key = "mr.stil"

    static var current: MRStil {
        MRStil(rawValue: UserDefaults.standard.string(forKey: key) ?? "") ?? .ueberweisung
    }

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
    /// Eingebettet, z. B. "Geologica" → "Geologica-ExtraBold". `weights` = vorhandene Schnitte.
    case custom(String, weights: [MRWeight])
    /// Systemschrift mit Gestaltung und Breite.
    case system(Font.Design, Font.Width?)
}

/// Schnitte der eingebetteten Schriften (Namen = Teil des PostScript-Namens).
enum MRWeight: String, Sendable, CaseIterable {
    case regular = "Regular"
    case medium = "Medium"
    case semibold = "SemiBold"
    case bold = "Bold"
    case extrabold = "ExtraBold"

    var rank: Int {
        switch self {
        case .regular: return 400
        case .medium: return 500
        case .semibold: return 600
        case .bold: return 700
        case .extrabold: return 800
        }
    }

    var system: Font.Weight {
        switch self {
        case .regular: return .regular
        case .medium: return .medium
        case .semibold: return .semibold
        case .bold: return .bold
        case .extrabold: return .heavy
        }
    }
}

/// Schrift-Rangordnung (mindestens drei Stufen; Dynamic Type über `relativeTo`).
enum MRType: Sendable {
    /// Monatsrest groß (70 pt).
    case big
    /// Tageszahl in Buchungen, Kalenderzahl (28 pt).
    case dayFigure
    /// „Danach pro Tag“ (26 pt).
    case figure
    /// Bildschirmtitel (26 pt).
    case title
    /// Abschnittstitel (15 pt).
    case section
    /// Grundtext.
    case body
    case bodyStrong
    case bodyBold
    /// Nebentext.
    case note
    case noteStrong
    /// Feldname über einem Wert („MONATSREST“).
    case field
    /// Beträge in Zeilen (gleich breite Ziffern).
    case money
    case moneySmall
    case moneyLarge
    /// Ziffern-Kästchen (Monat 26 pt, Tippen 34 pt).
    case digit
    case digitLarge
    /// Menüleiste.
    case tab
    /// Knopf.
    case button
    /// Stempel („KNAPP“, „BITTE PRÜFEN“).
    case stamp

    enum Family { case head, text, number }

    var family: Family {
        switch self {
        case .big, .dayFigure, .figure, .title, .section: return .head
        case .money, .moneySmall, .moneyLarge, .digit, .digitLarge: return .number
        default: return .text
        }
    }

    var size: CGFloat {
        switch self {
        case .big: return 70
        case .dayFigure: return 28
        case .figure: return 26
        case .title: return 26
        case .section: return 15
        case .body, .bodyStrong, .bodyBold: return 15
        case .note, .noteStrong: return 13
        case .field: return 11
        case .money: return 15
        case .moneySmall: return 13
        case .moneyLarge: return 20
        case .digit: return 26
        case .digitLarge: return 34
        case .tab: return 11
        case .button: return 17
        case .stamp: return 11
        }
    }

    var textStyle: Font.TextStyle {
        switch self {
        case .big: return .largeTitle
        case .dayFigure, .figure, .title, .digitLarge: return .title
        case .digit, .moneyLarge: return .title2
        case .section, .button: return .headline
        case .body, .bodyStrong, .bodyBold, .money: return .subheadline
        case .note, .noteStrong, .moneySmall: return .footnote
        case .field, .stamp, .tab: return .caption2
        }
    }

    var weight: MRWeight {
        switch self {
        case .big, .dayFigure, .figure, .title, .section: return .extrabold
        case .body, .note: return .regular
        case .bodyStrong, .noteStrong, .field, .tab: return .semibold
        case .bodyBold, .button, .stamp, .moneyLarge: return .bold
        case .money, .digit, .digitLarge: return .semibold
        case .moneySmall: return .medium
        }
    }

    var isCapsField: Bool {
        switch self {
        case .field, .stamp: return true
        default: return false
        }
    }
}

/// Alle Werte eines Grundstils.
struct MRStyle {
    let stil: MRStil

    // Farben (CSS-Variablen der Entwürfe)
    let bgHex: MRHex      // --bg   Papier, Bildschirmgrund, Menüleiste
    let cardHex: MRHex    // --card Bon-Papier, Feldfläche
    let inkHex: MRHex     // --ink  Text, Zahlen, „über Plan“
    let subHex: MRHex     // --sub  Nebentext, Feldnamen
    let lineHex: MRHex    // --line Formularlinien, Kästchen-Rahmen
    let hairHex: MRHex    // --hair feine Trennlinien, leere Kästchen
    let acHex: MRHex      // --ac   Hauptknopf, „im Plan“, Topf-Füllung
    let onAcHex: MRHex    // --onac
    let ac2Hex: MRHex     // --ac2  zweite Topf-Farbe
    let warnHex: MRHex    // --warn Stempel
    let okHex: MRHex      // --ok
    let tintHex: MRHex    // --tint Hinweis-Kästen, gewählte Zeile

    let headFont: MRFontSource
    let textFont: MRFontSource
    let numberFont: MRFontSource
    /// Titel in Großbuchstaben (`--tt`).
    let caps: Bool
    /// Laufweite der Titel in em (`--ls`).
    let trackingEm: CGFloat
    /// Ecken (`--radius`).
    let radius: CGFloat
    /// Rahmen (`--rule`).
    let border: CGFloat
    /// Trennlinien.
    let hairline: CGFloat = 1
    /// Strichart der Trennlinien (`--sep`).
    let dash: [CGFloat]
    /// Strichstärke der eigenen Symbole.
    let glyphStroke: CGFloat = 1.8

    var bg: Color { bgHex.color }
    var card: Color { cardHex.color }
    var ink: Color { inkHex.color }
    var sub: Color { subHex.color }
    var line: Color { lineHex.color }
    var hair: Color { hairHex.color }
    var ac: Color { acHex.color }
    var onAc: Color { onAcHex.color }
    var ac2: Color { ac2Hex.color }
    var warn: Color { warnHex.color }
    var ok: Color { okHex.color }
    var tint: Color { tintHex.color }

    /// Schrift auf `warn` (Stempel): Papierfarbe.
    var onWarn: Color { bg }

    // MARK: Schrift

    func font(_ type: MRType) -> Font {
        let source: MRFontSource
        switch type.family {
        case .head: source = headFont
        case .text: source = textFont
        case .number: source = numberFont
        }
        switch source {
        case .custom(let prefix, let weights):
            let w = Self.nearest(type.weight, in: weights)
            return Font.custom("\(prefix)-\(w.rawValue)", size: type.size, relativeTo: type.textStyle)
        case .system(let design, let width):
            // Systemschrift wächst mit Dynamic Type wie die eingebetteten Schriften (`relativeTo`).
            let scaled = UIFontMetrics(forTextStyle: Self.uiStyle(type.textStyle)).scaledValue(for: type.size)
            let base = Font.system(size: scaled, weight: type.weight.system, design: design)
            if let width { return base.width(width) }
            return base
        }
    }

    func tracking(_ type: MRType) -> CGFloat {
        if type.isCapsField { return 0.1 * type.size }
        return type.family == .head ? trackingEm * type.size : 0
    }

    func uppercased(_ type: MRType) -> Bool {
        if type.isCapsField { return true }
        return caps && (type == .title || type == .section)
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

    // MARK: Die fünf Grundstile

    static func make(_ stil: MRStil) -> MRStyle {
        let geologica = MRFontSource.custom("Geologica", weights: [.regular, .semibold, .bold, .extrabold])
        let redditSans = MRFontSource.custom("RedditSans", weights: [.regular, .semibold, .bold])
        let redditMono = MRFontSource.custom("RedditMono", weights: [.medium, .semibold, .bold])
        switch stil {
        case .ueberweisung:
            return MRStyle(
                stil: stil,
                bgHex: MRHex(0xFFFFFF, 0x141211), cardHex: MRHex(0xFFF3EC, 0x261A14), inkHex: MRHex(0x161514, 0xF4EFEA),
                subHex: MRHex(0x6A625D, 0xB3A79F), lineHex: MRHex(0xE0521F, 0xF0703F), hairHex: MRHex(0xF3C2AC, 0x5A3426),
                acHex: MRHex(0xE0521F, 0xE0521F), onAcHex: MRHex(0xFFFFFF), ac2Hex: MRHex(0x161514, 0xF4EFEA),
                warnHex: MRHex(0x161514, 0xF4EFEA), okHex: MRHex(0x1F7A4D, 0x4CC38A), tintHex: MRHex(0xFFF3EC, 0x261A14),
                headFont: geologica, textFont: redditSans, numberFont: redditMono,
                caps: false, trackingEm: -0.01, radius: 0, border: 1.5, dash: []
            )
        case .thermobon:
            return MRStyle(
                stil: stil,
                bgHex: MRHex(0xD9DCE1, 0x121316), cardHex: MRHex(0xFFFFFF, 0x1E2024), inkHex: MRHex(0x1C1C1E, 0xEDEDF0),
                subHex: MRHex(0x66666C, 0xA4A4AA), lineHex: MRHex(0x1C1C1E, 0xEDEDF0), hairHex: MRHex(0xB9BDC4, 0x3A3D44),
                acHex: MRHex(0x3B30D9, 0x6F66FF), onAcHex: MRHex(0xFFFFFF), ac2Hex: MRHex(0x1C1C1E, 0xEDEDF0),
                warnHex: MRHex(0xD21F3C, 0xFF6B7F), okHex: MRHex(0x2A7D4F, 0x5BC489), tintHex: MRHex(0xEEF0F3, 0x24262B),
                headFont: .system(.monospaced, nil), textFont: .system(.monospaced, nil), numberFont: .system(.monospaced, nil),
                caps: true, trackingEm: 0.02, radius: 0, border: 1, dash: [4, 3]
            )
        case .einmachglas:
            return MRStyle(
                stil: stil,
                bgHex: MRHex(0xEDEBF2, 0x17121A), cardHex: MRHex(0xFFFFFF, 0x241C28), inkHex: MRHex(0x2A1630, 0xF1E9F4),
                subHex: MRHex(0x76657B, 0xB5A5BA), lineHex: MRHex(0x2A1630, 0xF1E9F4), hairHex: MRHex(0xD3C9D9, 0x463A4B),
                acHex: MRHex(0x8E1F5C, 0xD0559A), onAcHex: MRHex(0xFFFFFF), ac2Hex: MRHex(0xF2A33A, 0xF2A33A),
                warnHex: MRHex(0xD2432A, 0xFF7A5E), okHex: MRHex(0x4F7A2B, 0x8CC160), tintHex: MRHex(0xF6E3EC, 0x2E1F2A),
                headFont: .system(.serif, nil), textFont: .system(.rounded, nil), numberFont: .system(.rounded, nil),
                caps: false, trackingEm: 0, radius: 18, border: 2, dash: []
            )
        case .endlospapier:
            return MRStyle(
                stil: stil,
                bgHex: MRHex(0xFFFFFF, 0x101612), cardHex: MRHex(0xE4F1E6, 0x1A2A1F), inkHex: MRHex(0x17241C, 0xE6F0E9),
                subHex: MRHex(0x55665B, 0x9DB0A3), lineHex: MRHex(0x17241C, 0xE6F0E9), hairHex: MRHex(0xBCD8C3, 0x2F4436),
                acHex: MRHex(0x157347, 0x2FA36B), onAcHex: MRHex(0xFFFFFF), ac2Hex: MRHex(0x17241C, 0xE6F0E9),
                warnHex: MRHex(0xC0392B, 0xFF7A6B), okHex: MRHex(0x157347, 0x2FA36B), tintHex: MRHex(0xE4F1E6, 0x1A2A1F),
                headFont: .system(.default, .condensed), textFont: .system(.default, .condensed), numberFont: .system(.monospaced, nil),
                caps: true, trackingEm: 0.04, radius: 0, border: 1, dash: [1, 3]
            )
        case .wechselgeld:
            return MRStyle(
                stil: stil,
                bgHex: MRHex(0x15171B), cardHex: MRHex(0x20232A), inkHex: MRHex(0xF2EFE6),
                subHex: MRHex(0xA4A39B), lineHex: MRHex(0xF2EFE6), hairHex: MRHex(0x3A3E47),
                acHex: MRHex(0xE8B84A), onAcHex: MRHex(0x15171B), ac2Hex: MRHex(0xC9774A),
                warnHex: MRHex(0xFF6B5B), okHex: MRHex(0x8FD19E), tintHex: MRHex(0x2A2820),
                headFont: .system(.default, .compressed), textFont: .system(.default, nil), numberFont: .system(.default, .compressed),
                caps: true, trackingEm: 0.03, radius: 14, border: 1.5, dash: []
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
            .textCase(style.uppercased(type) ? .uppercase : nil)
            .tracking(style.tracking(type))
    }
}

extension View {
    /// Schrift-Rangstufe aus dem Stil (Schrift, Großbuchstaben, Laufweite).
    func mr(_ type: MRType) -> some View { modifier(MRTextModifier(type: type)) }

    /// Fläche des Bildschirms (Hintergrund bis unter die Leisten).
    func mrScreen() -> some View {
        background(MR.bg.ignoresSafeArea())
    }

    /// Rahmenfeld ohne Schatten (Formularkasten).
    func mrFrame(fill: Color? = nil, color: Color? = nil, width: CGFloat? = nil) -> some View {
        let shape = RoundedRectangle(cornerRadius: MR.radius, style: .continuous)
        return background(fill ?? Color.clear, in: shape)
            .overlay { shape.strokeBorder(color ?? MR.line, lineWidth: width ?? MR.border) }
    }
}

/// Trennlinie: fein (`hair`, 1 pt) oder Formularlinie (`line`, 1,5 pt).
struct MRRule: View {
    var strong = false
    var dashed = false
    var color: Color?

    var body: some View {
        let style = MR
        let width = strong ? style.border : style.hairline
        MRLineShape()
            .stroke(color ?? (strong ? style.line : style.hair),
                    style: StrokeStyle(lineWidth: width, dash: dashed ? [4, 3] : (strong ? [] : style.dash)))
            .frame(height: width)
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

/// Senkrechte Linie (Spalten „Fix kommt noch“).
struct MRVLine: View {
    var color: Color?
    var width: CGFloat?

    var body: some View {
        Rectangle().fill(color ?? MR.line).frame(width: width ?? MR.border)
            .accessibilityHidden(true)
    }
}

/// Schraffur 45° (Zukunft im Tagesstreifen).
struct MRHatch: Shape {
    var spacing: CGFloat = 5

    func path(in rect: CGRect) -> Path {
        var p = Path()
        var x = rect.minX - rect.height
        while x < rect.maxX + rect.height {
            p.move(to: CGPoint(x: x, y: rect.maxY))
            p.addLine(to: CGPoint(x: x + rect.height, y: rect.minY))
            x += spacing
        }
        return p
    }
}

/// Feldname in Großbuchstaben über einem Wert.
struct MRField: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).mr(.field).foregroundStyle(MR.sub)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Stempel: Großbuchstaben auf `warn`.
struct MRStamp: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .mr(.stamp)
            .foregroundStyle(MR.onWarn)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(MR.warn)
            .fixedSize()
    }
}

/// Kleine gerahmte Marke („BON“).
struct MRTag: View {
    let text: String
    var framed = true

    var body: some View {
        Text(text)
            .mr(.stamp)
            .foregroundStyle(framed ? MR.ink : MR.sub)
            .padding(.horizontal, framed ? 4 : 0)
            .padding(.vertical, framed ? 1 : 0)
            .overlay {
                if framed { Rectangle().strokeBorder(MR.line, lineWidth: 1) }
            }
            .fixedSize()
    }
}

/// Ziffern-Kästchen: jede Ziffer in einem gerahmten Kasten, Komma und Punkt frei dazwischen.
/// `slots` füllt links mit leeren (blassen) Kästchen auf.
struct DigitBoxes: View {
    let text: String
    var large = false
    var slots = 0
    @ScaledMetric(relativeTo: .title) private var unit: CGFloat = 1

    var body: some View {
        let style = MR
        let chars = Array(text)
        let digitCount = chars.filter(\.isNumber).count
        let empty = max(0, slots - digitCount)
        let w: CGFloat = (large ? 40 : 30) * min(unit, 1.6)
        let h: CGFloat = (large ? 54 : 42) * min(unit, 1.6)
        HStack(spacing: 4) {
            ForEach(0..<empty, id: \.self) { _ in
                Rectangle().strokeBorder(style.hair, lineWidth: style.border)
                    .frame(width: w, height: h)
            }
            ForEach(Array(chars.enumerated()), id: \.offset) { _, ch in
                if ch.isNumber || ch == "-" || ch == "−" {
                    Text(String(ch))
                        .mr(large ? .digitLarge : .digit)
                        .foregroundStyle(style.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .frame(width: w, height: h)
                        .overlay(RoundedRectangle(cornerRadius: min(style.radius, 6)).strokeBorder(style.line, lineWidth: style.border))
                } else {
                    Text(String(ch))
                        .mr(large ? .digitLarge : .digit)
                        .foregroundStyle(style.ink)
                        .frame(height: h, alignment: .bottom)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }
}

/// Knopf-Arten: Hauptknopf (`ac`), Rahmen.
enum MRButtonKind {
    case primary
    case frame
}

struct MRButtonStyle: ButtonStyle {
    var kind: MRButtonKind = .primary
    var compact = false

    func makeBody(configuration: Configuration) -> some View {
        let style = MR
        let shape = RoundedRectangle(cornerRadius: style.radius, style: .continuous)
        return configuration.label
            .mr(.button)
            .foregroundStyle(kind == .primary ? style.onAc : style.ink)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: compact ? 44 : 54)
            .background(kind == .primary ? style.ac : style.bg, in: shape)
            .overlay {
                if kind == .frame { shape.strokeBorder(style.line, lineWidth: style.border) }
            }
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(shape)
    }
}

/// Gerahmtes Wort (Vorschläge, kleine Knöpfe).
struct MRChip: View {
    let title: String
    var filled = false

    var body: some View {
        Text(title)
            .mr(.bodyStrong)
            .lineLimit(1)
            .foregroundStyle(filled ? MR.onAc : MR.ink)
            .padding(.horizontal, 10)
            .frame(minHeight: 40)
            .background(filled ? MR.ac : Color.clear)
            .mrFrame()
    }
}

/// Bildschirm-Kopf: Titel links, rechts etwas.
struct MRHeader<Trailing: View>: View {
    let title: String
    var subtitle: String?
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).mr(.title).foregroundStyle(MR.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle).mr(.note).foregroundStyle(MR.sub)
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

/// Eckiger Schalter mit „an/aus“.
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
                    Rectangle().fill(configuration.isOn ? MR.ac : MR.bg)
                    Rectangle().fill(configuration.isOn ? MR.onAc : MR.ink).frame(width: 16, height: 16).padding(4)
                }
                .frame(width: 46, height: 26)
                .overlay(Rectangle().strokeBorder(MR.line, lineWidth: MR.border))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
        }
    }
}

/// Farbe eines Topfs im Bon-Streifen (erste Kategorie `ac`, zweite `ac2`, dann blass).
func mrSeriesColor(_ index: Int) -> Color {
    switch index {
    case 0: return MR.ac
    case 1: return MR.ac2
    case 2: return MR.hair
    default: return MR.sub
    }
}
