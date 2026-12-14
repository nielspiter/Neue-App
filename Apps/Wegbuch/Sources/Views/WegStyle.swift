import SwiftUI
import UIKit
import PhotoCore

// Zentrale Stil-Werte von Wegbuch (Bauvorlage `entwuerfe/theme-platz1.md`).
// Alle Bildschirme nehmen Farben, Schriften, Radien und Linien NUR von hier. Ein Wechsel des Grundstils
// (die übrigen vier Stile aus `entwuerfe/entwuerfe.json → stile[].vars`) betrifft damit nur diese Datei.
// Gewählt wird der Stil über `WegStil.current` (Standard: Wegweiser; zum Ausprobieren `-wb.stil kassenbuch`).

/// Die fünf Grundstile der Entwurfsrunde 14.12.2026. Platz 1 = Wegweiser.
enum WegStil: String, CaseIterable, Identifiable, Sendable {
    case wegweiser
    case kassenbuch
    case fahrzeugschein
    case leitplanke
    case strassenatlas

    var id: String { rawValue }

    static let key = "wb.stil"

    static var current: WegStil {
        WegStil(rawValue: UserDefaults.standard.string(forKey: key) ?? "") ?? .wegweiser
    }
}

/// Farb-Paar hell/dunkel als Hex-Werte.
struct WegHex: Sendable {
    let light: UInt32
    let dark: UInt32

    init(_ light: UInt32, _ dark: UInt32) {
        self.light = light
        self.dark = dark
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

/// Schrift-Rangordnung (mindestens drei Stufen, Dynamic Type über `relativeTo`).
enum WegType: Sendable {
    /// Bildschirmtitel, Schild-Titel (30 pt, Titelschrift).
    case screenTitle
    /// Große Titel (Fahrten-Monat, Zweck beim Einordnen; 34 pt).
    case hero
    /// Große Zahl (km, Summen; 26 pt Titelschrift).
    case figure
    /// Kleine große Zahl (Fristzelle, Tachostand in der Kette; 18 pt Titelschrift).
    case cellFigure
    /// Zeilentitel (Ziel; 17 pt fett).
    case rowTitle
    /// Grundtext (15 pt).
    case body
    /// Grundtext betont (15 pt halbfett).
    case bodyStrong
    /// Nebentext (13 pt, nie kleiner).
    case note
    /// Nebentext betont (13 pt fett).
    case noteStrong
    /// Abschnitts-Etikett („ANGABEN FÜRS FINANZAMT“; 14 pt Titelschrift).
    case label
    /// Knopf-Beschriftung (18 pt Titelschrift).
    case button
    /// Reiter-Beschriftung der Menüleiste (12 pt Titelschrift).
    case tab

    /// Titelschrift (schmal, Versalien) oder Grundschrift.
    var isHead: Bool {
        switch self {
        case .screenTitle, .hero, .figure, .cellFigure, .label, .button, .tab: return true
        default: return false
        }
    }

    /// Versalien nur für Titel, Reiter und Knöpfe; Zahlen und Fließtext nie.
    var isCaps: Bool {
        switch self {
        case .screenTitle, .hero, .label, .button, .tab, .cellFigure: return true
        default: return false
        }
    }

    var size: CGFloat {
        switch self {
        case .screenTitle: return 30
        case .hero: return 34
        case .figure: return 26
        case .cellFigure: return 18
        case .rowTitle: return 17
        case .body, .bodyStrong: return 15
        case .note, .noteStrong: return 13
        case .label: return 14
        case .button: return 18
        case .tab: return 12
        }
    }

    var textStyle: Font.TextStyle {
        switch self {
        case .screenTitle: return .title
        case .hero: return .largeTitle
        case .figure: return .title2
        case .cellFigure, .rowTitle, .button: return .headline
        case .body, .bodyStrong: return .subheadline
        case .note, .noteStrong, .label: return .footnote
        case .tab: return .caption2
        }
    }

    var weight: Font.Weight {
        switch self {
        case .screenTitle, .hero, .figure, .cellFigure, .label, .button, .tab: return .heavy
        case .rowTitle, .noteStrong: return .bold
        case .bodyStrong: return .semibold
        case .body, .note: return .regular
        }
    }
}

/// Alle Werte eines Grundstils.
struct WegStyle: Sendable {
    let stil: WegStil

    // Farben (CSS-Variablen der Entwürfe)
    let bgHex: WegHex       // --bg
    let fgHex: WegHex       // --fg
    let muteHex: WegHex     // --mute
    let acHex: WegHex       // --ac   Schild / Hauptfarbe
    let onAcHex: WegHex     // --onac
    let frameHex: WegHex    // --frame Innenkante im Schild
    let ac2Hex: WegHex      // --ac2  nur Frist, Lücke, Zähler, offen
    let onAc2Hex: WegHex    // --onac2
    let cardHex: WegHex     // --card
    let lineHex: WegHex     // --line
    let pvHex: WegHex       // --pv   privat
    let awHex: WegHex       // --aw   Arbeitsweg (Schraffur)
    let dangerHex: WegHex   // Kette gebrochen, Löschen

    /// PostScript-Vorsilbe der Grundschrift (z. B. "SofiaSans"); `nil` = Systemschrift.
    let bodyFont: String?
    /// PostScript-Vorsilbe der Titelschrift; `nil` = Systemschrift in schmaler Breite.
    let headFont: String?
    /// Titel in Versalien.
    let caps: Bool
    /// Laufweite der Titelschrift in em.
    let trackingEm: CGFloat

    /// Ecken aller Flächen (`--radius`).
    let radius: CGFloat
    /// Rahmen und Hauptlinien (`--bw`).
    let border: CGFloat
    /// Zeilentrenner.
    let hairline: CGFloat = 1
    /// Strichstärke der eigenen Symbole.
    let glyphStroke: CGFloat = 2.2

    var bg: Color { bgHex.color }
    var fg: Color { fgHex.color }
    var mute: Color { muteHex.color }
    var ac: Color { acHex.color }
    var onAc: Color { onAcHex.color }
    var frame: Color { frameHex.color }
    var ac2: Color { ac2Hex.color }
    var onAc2: Color { onAc2Hex.color }
    var card: Color { cardHex.color }
    var line: Color { lineHex.color }
    var pv: Color { pvHex.color }
    var aw: Color { awHex.color }
    var danger: Color { dangerHex.color }

    /// Gewählter Grundstil (einmal beim Start gelesen).
    static let current = WegStyle.make(WegStil.current)

    // MARK: Schrift

    func font(_ type: WegType) -> Font {
        let family = type.isHead ? headFont : bodyFont
        if let family {
            return Font.custom("\(family)-\(Self.weightName(type.weight, head: type.isHead))", size: type.size, relativeTo: type.textStyle)
        }
        // Ohne eingebettete Schrift: Systemschrift, Titel schmal.
        let base = Font.system(type.textStyle, design: .default, weight: type.weight)
        return type.isHead ? base.width(.condensed) : base
    }

    func tracking(_ type: WegType) -> CGFloat { type.isHead ? trackingEm * type.size : 0 }

    func uppercased(_ type: WegType) -> Bool { caps && type.isCaps }

    /// Schnitte der eingebetteten Dateien (Resources/Fonts). Titelschrift gibt es nur fett und extrafett.
    private static func weightName(_ weight: Font.Weight, head: Bool) -> String {
        if head { return weight == .bold ? "Bold" : "ExtraBold" }
        switch weight {
        case .heavy, .black: return "ExtraBold"
        case .bold: return "Bold"
        case .semibold, .medium: return "SemiBold"
        default: return "Regular"
        }
    }

    // MARK: Die fünf Grundstile

    static func make(_ stil: WegStil) -> WegStyle {
        switch stil {
        case .wegweiser:
            return WegStyle(
                stil: stil,
                bgHex: WegHex(0xEEF1F4, 0x0B1420), fgHex: WegHex(0x0D1B2A, 0xE8EEF4), muteHex: WegHex(0x4C5B6B, 0x9AA9B8),
                acHex: WegHex(0x1450A0, 0x2A6BC4), onAcHex: WegHex(0xFFFFFF, 0xFFFFFF), frameHex: WegHex(0xFFFFFF, 0xFFFFFF),
                ac2Hex: WegHex(0xF6C200, 0xF6C200), onAc2Hex: WegHex(0x0D1B2A, 0x0D1B2A), cardHex: WegHex(0xFFFFFF, 0x132234),
                lineHex: WegHex(0x0D1B2A, 0xE8EEF4), pvHex: WegHex(0x8A97A6, 0x6E7C8C), awHex: WegHex(0x0D1B2A, 0xE8EEF4),
                dangerHex: WegHex(0xB3261E, 0xFF8A80),
                bodyFont: "SofiaSans", headFont: "SofiaSansExtraCondensed", caps: true, trackingEm: 0.02,
                radius: 5, border: 2
            )
        case .kassenbuch:
            return WegStyle(
                stil: stil,
                bgHex: WegHex(0xF5F7F8, 0x10131A), fgHex: WegHex(0x141B2D, 0xE6E9EF), muteHex: WegHex(0x596173, 0x9AA1B0),
                acHex: WegHex(0xB5121B, 0xE0464D), onAcHex: WegHex(0xFFFFFF, 0xFFFFFF), frameHex: WegHex(0xFFFFFF, 0xFFFFFF),
                ac2Hex: WegHex(0x141B2D, 0xE6E9EF), onAc2Hex: WegHex(0xFFFFFF, 0x141B2D), cardHex: WegHex(0xFFFFFF, 0x1A1F2B),
                lineHex: WegHex(0x141B2D, 0xE6E9EF), pvHex: WegHex(0x9AA0AB, 0x6B7280), awHex: WegHex(0x141B2D, 0xE6E9EF),
                dangerHex: WegHex(0xB5121B, 0xFF8A80),
                bodyFont: nil, headFont: nil, caps: false, trackingEm: 0,
                radius: 0, border: 1
            )
        case .fahrzeugschein:
            return WegStyle(
                stil: stil,
                bgHex: WegHex(0xE5EEE8, 0x111814), fgHex: WegHex(0x1E2622, 0xE3ECE6), muteHex: WegHex(0x4F5B55, 0x9AA8A0),
                acHex: WegHex(0x1E2622, 0xE3ECE6), onAcHex: WegHex(0xFFFFFF, 0x1E2622), frameHex: WegHex(0xE5EEE8, 0x111814),
                ac2Hex: WegHex(0xB4432F, 0xD9644E), onAc2Hex: WegHex(0xFFFFFF, 0xFFFFFF), cardHex: WegHex(0xF4F8F5, 0x1A231E),
                lineHex: WegHex(0x1E2622, 0xE3ECE6), pvHex: WegHex(0xA3B0A9, 0x6F7C75), awHex: WegHex(0x1E2622, 0xE3ECE6),
                dangerHex: WegHex(0xB4432F, 0xFF8A80),
                bodyFont: nil, headFont: nil, caps: false, trackingEm: -0.01,
                radius: 1, border: 1
            )
        case .leitplanke:
            return WegStyle(
                stil: stil,
                bgHex: WegHex(0xD9DEE2, 0x14181C), fgHex: WegHex(0x1C2126, 0xE4E8EC), muteHex: WegHex(0x4B535B, 0x9AA3AB),
                acHex: WegHex(0xF28C00, 0xF29A1F), onAcHex: WegHex(0x1C2126, 0x1C2126), frameHex: WegHex(0x1C2126, 0x1C2126),
                ac2Hex: WegHex(0x1C2126, 0xE4E8EC), onAc2Hex: WegHex(0xFFFFFF, 0x1C2126), cardHex: WegHex(0xEEF1F3, 0x1E2328),
                lineHex: WegHex(0x1C2126, 0xE4E8EC), pvHex: WegHex(0x9AA3AB, 0x6B747C), awHex: WegHex(0x1C2126, 0xE4E8EC),
                dangerHex: WegHex(0xB3261E, 0xFF8A80),
                bodyFont: nil, headFont: nil, caps: true, trackingEm: 0.03,
                radius: 0, border: 2
            )
        case .strassenatlas:
            return WegStyle(
                stil: stil,
                bgHex: WegHex(0xFFFFFF, 0x121212), fgHex: WegHex(0x1B1B1B, 0xEDEDED), muteHex: WegHex(0x5C5C5C, 0xA3A3A3),
                acHex: WegHex(0xFFC72C, 0xFFC72C), onAcHex: WegHex(0x1B1B1B, 0x1B1B1B), frameHex: WegHex(0x2B2B2B, 0x2B2B2B),
                ac2Hex: WegHex(0xC8102E, 0xE5484D), onAc2Hex: WegHex(0xFFFFFF, 0xFFFFFF), cardHex: WegHex(0xF3F4F5, 0x1E1E1E),
                lineHex: WegHex(0x2B2B2B, 0xDADADA), pvHex: WegHex(0x9B9B9B, 0x6E6E6E), awHex: WegHex(0x2B2B2B, 0xDADADA),
                dangerHex: WegHex(0xC8102E, 0xFF8A80),
                bodyFont: nil, headFont: nil, caps: true, trackingEm: 0.03,
                radius: 3, border: 1.5
            )
        }
    }
}

/// Kurzname für die Bildschirme: `W.ac`, `W.font(.note)` …
let W = WegStyle.current

// MARK: - Bausteine aus den Stil-Werten

struct WegTextModifier: ViewModifier {
    let type: WegType

    func body(content: Content) -> some View {
        content
            .font(W.font(type))
            .textCase(W.uppercased(type) ? .uppercase : nil)
            .tracking(W.tracking(type))
    }
}

extension View {
    /// Schrift-Rangstufe aus dem Stil (Schrift, Versalien, Laufweite).
    func weg(_ type: WegType) -> some View { modifier(WegTextModifier(type: type)) }

    /// Fläche des Bildschirms (Hintergrund bis unter die Leisten).
    func wegScreen() -> some View {
        background(W.bg.ignoresSafeArea())
    }

    /// Rahmenfeld: Zeilenfläche mit 2-pt-Rahmen, ohne Schatten.
    func wegFrame(fill: Color? = nil, dashed: Bool = false, color: Color? = nil) -> some View {
        let shape = RoundedRectangle(cornerRadius: W.radius, style: .continuous)
        return background(fill ?? W.card, in: shape)
            .overlay {
                shape.strokeBorder(color ?? W.line, style: StrokeStyle(lineWidth: W.border, dash: dashed ? [6, 4] : []))
            }
    }
}

/// Trennlinie (1 pt Zeilentrenner oder 2 pt Hauptlinie), optional gestrichelt.
struct WegRule: View {
    var thick = false
    var dashed = false
    var color: Color?

    var body: some View {
        let width = thick ? W.border : W.hairline
        WegLineShape()
            .stroke(color ?? W.line, style: StrokeStyle(lineWidth: width, dash: dashed ? [4, 3] : []))
            .frame(height: width)
            .accessibilityHidden(true)
    }
}

struct WegLineShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return p
    }
}

/// Schraffur 135° (nur für „Arbeitsweg“): 2 pt Strich, 3 pt Lücke.
struct WegHatch: Shape {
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

/// Zweck-Fläche, nie nur über Farbe: dienstlich voll, privat hell mit Rand, Arbeitsweg Schraffur, offen gelb.
struct PurposeFill: View {
    let purpose: Purpose?

    var body: some View {
        switch purpose {
        case .some(.business):
            Rectangle().fill(W.ac)
        case .some(.privat):
            Rectangle().fill(W.pv).overlay(Rectangle().strokeBorder(W.line, lineWidth: W.hairline))
        case .some(.commute):
            Rectangle().fill(W.card)
                .overlay(WegHatch().stroke(W.aw, lineWidth: 1.5).clipped())
                .overlay(Rectangle().strokeBorder(W.line, lineWidth: W.hairline))
        case .none:
            Rectangle().fill(W.ac2)
        }
    }
}

/// Kleine Zweck-Marke mit Wort (z. B. in der Fristliste).
struct PurposeMark: View {
    let purpose: Purpose?
    @ScaledMetric(relativeTo: .footnote) private var side: CGFloat = 11

    var body: some View {
        HStack(spacing: 5) {
            PurposeFill(purpose: purpose).frame(width: side, height: side)
            Text(purpose.map { T($0.titleKey) } ?? T("report.open")).weg(.noteStrong).foregroundStyle(W.fg)
        }
    }
}

/// Schild: Fläche in der Hauptfarbe, 3 pt Innenabstand, darin 2 pt Rahmen (wie eine Ausfahrt-Tafel).
struct WegSign<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .foregroundStyle(W.onAc)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay {
                RoundedRectangle(cornerRadius: max(W.radius - 2, 0), style: .continuous)
                    .strokeBorder(W.frame, lineWidth: W.border)
            }
            .padding(3)
            .background(W.ac, in: RoundedRectangle(cornerRadius: W.radius, style: .continuous))
    }
}

/// Kilometer-Rolle: jede Ziffer im eigenen Kästchen, letzte Stelle gelb.
struct KmRoll: View {
    let value: Double?
    var compact = false
    @ScaledMetric(relativeTo: .headline) private var cell: CGFloat = 20

    var body: some View {
        let digits = value.map { String(Int($0.rounded())) } ?? "–––––"
        let chars = Array(digits)
        let size = compact ? cell * 0.8 : cell
        HStack(spacing: 2) {
            ForEach(Array(chars.enumerated()), id: \.offset) { index, ch in
                let last = index == chars.count - 1
                Text(String(ch))
                    .font(W.font(compact ? .cellFigure : .figure).monospacedDigit())
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .foregroundStyle(last ? W.onAc2 : W.bg)
                    .frame(width: size, height: size * 1.35)
                    .background(last ? W.ac2 : W.fg)
            }
        }
        .padding(2)
        .overlay(Rectangle().strokeBorder(W.fg, lineWidth: W.border))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(value.map { T("a11y.km", $0.odo) } ?? T("a11y.noOdo"))
    }
}

/// Knopf-Arten aus dem Stil: Schild (Hauptfarbe), schwarzer Block, Rahmen.
enum WegButtonKind {
    case sign
    case block
    case frame
}

struct WegButtonStyle: ButtonStyle {
    var kind: WegButtonKind = .block
    var compact = false

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: W.radius, style: .continuous)
        let fill: Color = {
            switch kind {
            case .sign: return W.ac
            case .block: return W.fg
            case .frame: return W.card
            }
        }()
        let text: Color = {
            switch kind {
            case .sign: return W.onAc
            case .block: return W.bg
            case .frame: return W.fg
            }
        }()
        return configuration.label
            .foregroundStyle(text)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: compact ? 44 : 54)
            .background(fill, in: shape)
            .overlay {
                if kind == .sign {
                    RoundedRectangle(cornerRadius: max(W.radius - 2, 0), style: .continuous)
                        .strokeBorder(W.frame, lineWidth: W.border)
                        .padding(3)
                } else if kind == .frame {
                    shape.strokeBorder(W.line, lineWidth: W.border)
                }
            }
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(shape)
    }
}

/// Eckiger Schalter mit „an/aus“ (Prüfer-Hinweis: eckige Schalter sonst unklar).
struct WegToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
            Haptics.tick()
        } label: {
            HStack(spacing: 10) {
                configuration.label
                Spacer(minLength: 8)
                Text(configuration.isOn ? T("toggle.on") : T("toggle.off")).weg(.noteStrong).foregroundStyle(W.mute)
                ZStack(alignment: configuration.isOn ? .trailing : .leading) {
                    Rectangle().fill(configuration.isOn ? W.ac : W.card)
                    Rectangle().fill(configuration.isOn ? W.fg : W.pv).frame(width: 16, height: 16).padding(4)
                }
                .frame(width: 46, height: 26)
                .overlay(Rectangle().strokeBorder(W.line, lineWidth: W.border))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
        }
    }
}

/// Bildschirm-Kopf: Titel links (Titelschrift), optional etwas rechts.
struct WegHeader<Trailing: View>: View {
    let title: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(title).weg(.screenTitle).foregroundStyle(W.fg)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            trailing
        }
    }
}

extension WegHeader where Trailing == EmptyView {
    init(title: String) {
        self.title = title
        self.trailing = EmptyView()
    }
}
