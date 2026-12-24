import SwiftUI
import UIKit

/// Das ganze Aussehen von NotaVolta an einer Stelle: Farben, Schriften, Abstände. Alle Ansichten lesen nur hier (`Stil`).
/// Weißer Grund, Readex Pro mit großen leichten Ziffern, ein klares Blau für „jetzt dran“. Zeichen der App ist die
/// Tempo-Leiter aus Notenlinien mit dem hüpfenden Notenkopf (`LadderStaff`).
struct NotenpultStyle {
    /// Hintergrund aller Seiten.
    let paper = Color.np(0xFFFFFF, 0x0D1117)
    /// Leicht abgesetzte Fläche (Knöpfe zweiter Ordnung, Eingabefelder).
    let paperShade = Color.np(0xF2F5F9, 0x1A2029)
    let ink = Color.np(0x1F2A3A, 0xF1F3F6)
    /// Nebentext (mindestens 4,5:1 auf `paper`).
    let muted = Color.np(0x5B6675, 0xA0ABB9)
    /// Offene Notenlinien.
    let staff = Color.np(0xD5DCE6, 0x3A4452)
    let hairline = Color.np(0xE6EBF1, 0x262E39)
    let accent = Color.np(0x2563EB, 0x7BA3FF)
    let accentFill = Color.np(0x2563EB, 0x3B74F0)
    let onAccent = Color.np(0xFFFFFF, 0xFFFFFF)
    /// Zarte Fläche in der Akzentfarbe.
    let tint = Color.np(0xEAF1FF, 0x1A2744)

    let corner: CGFloat = 18
    let hairlineWidth: CGFloat = 1
    let margin: CGFloat = 24
    let gap: CGFloat = 32
    let buttonHeight: CGFloat = 56

    let titleWeight = Font.Weight.medium
    let titleDesign = Font.Design.default

    /// Schnitte der eingebetteten Schrift (Resources/Fonts, UIAppFonts).
    static func face(_ weight: Font.Weight) -> String {
        switch weight {
        case .ultraLight, .thin, .light: return "ReadexPro-Light"
        case .medium: return "ReadexPro-Medium"
        case .semibold, .bold, .heavy, .black: return "ReadexPro-SemiBold"
        default: return "ReadexPro-Regular"
        }
    }

    func title(_ style: Font.TextStyle = .largeTitle) -> Font {
        Font.custom(Self.face(titleWeight), size: Self.baseSize(style), relativeTo: style)
    }

    func text(_ style: Font.TextStyle = .body, weight: Font.Weight = .regular) -> Font {
        Font.custom(Self.face(weight), size: Self.baseSize(style), relativeTo: style)
    }

    func figure(_ style: Font.TextStyle = .largeTitle, weight: Font.Weight = .light) -> Font {
        Font.custom(Self.face(weight), size: Self.baseSize(style), relativeTo: style).monospacedDigit()
    }

    /// Sehr große Ziffer, z. B. das heutige Tempo.
    func figure(size: CGFloat) -> Font {
        Font.custom(Self.face(.light), size: size, relativeTo: .largeTitle).monospacedDigit()
    }

    /// Sehr große Ziffer, die bei Bedienungshilfen-Größen nicht weiter wächst: Die Knöpfe darunter brauchen den Platz.
    func figure(fixed size: CGFloat) -> Font {
        Font.custom(Self.face(.light), fixedSize: size).monospacedDigit()
    }

    /// Grundgrößen der Apple-Textstile (Standard-Schriftgröße), wachsen über `relativeTo` mit.
    static func baseSize(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: return 34
        case .title: return 28
        case .title2: return 22
        case .title3: return 20
        case .headline, .body: return 17
        case .callout: return 16
        case .subheadline: return 15
        case .footnote: return 13
        case .caption: return 12
        case .caption2: return 11
        @unknown default: return 17
        }
    }
}

/// Kurzer Zugriff für alle Ansichten.
let Stil = NotenpultStyle()

/// Aussehen: wie das iPhone, immer hell, immer dunkel.
enum Aussehen {
    static let key = "app.appearance"

    static func title(_ value: Int) -> String {
        switch value {
        case 1: return T("look.light")
        case 2: return T("look.dark")
        default: return T("language.system")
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

extension Color {
    /// Farbe mit Fassung für den dunklen Modus.
    static func np(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }
}

// MARK: - Knöpfe

/// Großer Knopf: Pille ohne Schatten und Verlauf.
struct PultButtonStyle: ButtonStyle {
    enum Kind { case primary, secondary }
    var kind: Kind = .primary
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var typeSize

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Stil.text(.body, weight: .medium))
            .multilineTextAlignment(.center)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize ? 60 : Stil.buttonHeight)
            .padding(.horizontal, 14)
            .foregroundStyle(kind == .primary ? Stil.onAccent : Stil.ink)
            .background(kind == .primary ? Stil.accentFill : Stil.paperShade, in: RoundedRectangle(cornerRadius: Stil.buttonHeight / 2, style: .continuous))
            .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.4)
            .contentShape(Rectangle())
    }
}

extension ButtonStyle where Self == PultButtonStyle {
    static var pult: PultButtonStyle { PultButtonStyle(kind: .primary) }
    static var pultSecondary: PultButtonStyle { PultButtonStyle(kind: .secondary) }
}

/// Textknopf in Akzentfarbe.
struct PultLinkStyle: ButtonStyle {
    var color: Color = Stil.accent
    var small = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Stil.text(small ? .footnote : .body))
            .foregroundStyle(color)
            .multilineTextAlignment(.leading)
            .opacity(configuration.isPressed ? 0.6 : 1)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }
}

extension ButtonStyle where Self == PultLinkStyle {
    static var pultLink: PultLinkStyle { PultLinkStyle() }
}

// MARK: - Kleine Bausteine

struct Hairline: View {
    var body: some View {
        Rectangle().fill(Stil.hairline).frame(height: Stil.hairlineWidth)
            .accessibilityHidden(true)
    }
}

/// Kleine Überschrift über einem Abschnitt.
struct PultLabel: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Stil.text(.subheadline))
            .foregroundStyle(Stil.muted)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Seitentitel.
struct PultTitle: View {
    let text: String
    var style: Font.TextStyle = .title
    init(_ text: String, style: Font.TextStyle = .title) {
        self.text = text
        self.style = style
    }

    var body: some View {
        Text(text)
            .font(Stil.title(style))
            .foregroundStyle(Stil.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Name links, Wert rechts; bei sehr großer Schrift untereinander.
struct PultRow<Leading: View, Value: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var minHeight: CGFloat = 58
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

/// Zeile mit Text und Wert zum Antippen.
struct ChoiceRow: View {
    let title: String
    let value: String
    var color: Color = Stil.accent

    var body: some View {
        PultRow {
            Text(title).font(Stil.text(.body)).foregroundStyle(Stil.ink).multilineTextAlignment(.leading)
        } value: {
            HStack(spacing: 6) {
                Text(value).font(Stil.text(.body)).multilineTextAlignment(.leading)
                Image(systemName: "chevron.down").font(.system(size: 11, weight: .semibold)).accessibilityHidden(true)
            }
            .foregroundStyle(color)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

/// Zahl mit Minus und Plus, je 44 Punkte groß.
struct StepRow: View {
    let title: String
    let value: String
    let onStep: (Int) -> Void

    var body: some View {
        PultRow {
            Text(title).font(Stil.text(.body)).foregroundStyle(Stil.ink)
        } value: {
            HStack(spacing: 10) {
                RoundButton(symbol: "minus", label: T("a11y.less")) { onStep(-1) }
                Text(value).font(Stil.figure(.title3, weight: .regular)).foregroundStyle(Stil.ink)
                    .frame(minWidth: 52)
                RoundButton(symbol: "plus", label: T("a11y.more")) { onStep(1) }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(value)
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: onStep(1)
            case .decrement: onStep(-1)
            @unknown default: break
            }
        }
    }
}

/// Runder Symbolknopf auf zarter Fläche.
struct RoundButton: View {
    let symbol: String
    let label: String
    var size: CGFloat = 44
    var isOn = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: size * 0.38, weight: .medium))
                .foregroundStyle(isOn ? Stil.onAccent : Stil.ink)
                .frame(width: size, height: size)
                .background(isOn ? Stil.accentFill : Stil.paperShade, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Auswahl als umbrechende Wörter; das gewählte ist gefüllt.
struct WordChoice<Value: Hashable>: View {
    let options: [(value: Value, title: String)]
    @Binding var selection: Value

    var body: some View {
        ChipFlow(spacing: 8) {
            ForEach(Array(options.enumerated()), id: \.offset) { _, option in
                let on = option.value == selection
                Button { selection = option.value } label: {
                    Text(option.title)
                        .font(Stil.text(.callout))
                        .foregroundStyle(on ? Stil.onAccent : Stil.ink)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .frame(minHeight: 44)
                        .background(on ? Stil.accentFill : Stil.paperShade, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }
}

/// Umbrechende Zeile.
struct ChipFlow: Layout {
    // Der halbe Punkt Spielraum fängt Rundung ab: Sonst bricht eine gemessene Zeile beim Setzen doch um.
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, row: CGFloat = 0, widest: CGFloat = 0
        for view in subviews {
            let size = Self.size(view, width)
            if x > 0 && x + size.width > width + 0.5 { y += row + spacing; x = 0; row = 0 }
            x += size.width + spacing
            row = max(row, size.height)
            widest = max(widest, x - spacing)
        }
        return CGSize(width: min(widest, width), height: y + row)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, row: CGFloat = 0
        for view in subviews {
            let size = Self.size(view, bounds.width)
            if x > bounds.minX && x + size.width > bounds.maxX + 0.5 { y += row + spacing; x = bounds.minX; row = 0 }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            row = max(row, size.height)
        }
    }

    /// Passt ein Wort nicht in die Zeile, darf es umbrechen, statt hinauszuragen.
    private static func size(_ view: LayoutSubview, _ width: CGFloat) -> CGSize {
        let ideal = view.sizeThatFits(.unspecified)
        return ideal.width <= width ? ideal : view.sizeThatFits(ProposedViewSize(width: width, height: nil))
    }
}

/// Kopf eines Vollbilds oder Blatts: links Schließen, rechts eine Handlung.
struct SheetHead: View {
    var action: String?
    var enabled = true
    let onClose: () -> Void
    var onAction: () -> Void = {}

    var body: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark").font(.system(size: 19, weight: .regular)).foregroundStyle(Stil.ink)
                    .frame(width: 44, height: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.close"))
            .accessibilityIdentifier("close")
            Spacer(minLength: 8)
            if let action {
                Button(action: onAction) {
                    Text(action).font(Stil.text(.body, weight: .medium)).foregroundStyle(enabled ? Stil.accent : Stil.muted)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!enabled)
                .accessibilityIdentifier("headAction")
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .pultMargins()
        .padding(.top, 8)
    }
}

enum Keyboard {
    @MainActor
    static func dismiss() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

/// Textfeld auf zarter Fläche.
struct PultField: View {
    let title: String
    @Binding var text: String
    var lines: ClosedRange<Int> = 1...1
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Bei sehr großer Schrift bricht auch ein kurzes Feld um, statt den Text abzuschneiden.
        let range = typeSize.isAccessibilitySize ? lines.lowerBound...max(lines.upperBound, 3) : lines
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(Stil.text(.footnote)).foregroundStyle(Stil.muted).accessibilityHidden(true)
            TextField(title, text: $text, prompt: Text(verbatim: ""), axis: range.upperBound > 1 ? .vertical : .horizontal)
                .lineLimit(range)
                .font(Stil.text(.body))
                .foregroundStyle(Stil.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .frame(minHeight: 48)
                .background(Stil.paperShade, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }
}

/// Datum oder Uhrzeit: Name links, Wähler rechts; bei sehr großer Schrift untereinander.
struct DateRow<Picker: View>: View {
    let title: String
    @ViewBuilder var picker: Picker

    var body: some View {
        PultRow {
            Text(title).font(Stil.text(.body)).foregroundStyle(Stil.ink).accessibilityHidden(true)
        } value: {
            picker.labelsHidden().tint(Stil.accentFill)
        }
    }
}

/// Schalter: Titel, Erklärung, rechts der Schalter des iPhones in Akzentfarbe.
struct SwitchRow: View {
    let title: String
    var detail: String?
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Stil.text(.body)).foregroundStyle(Stil.ink)
                if let detail { Text(detail).font(Stil.text(.footnote)).foregroundStyle(Stil.muted) }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .tint(Stil.accentFill)
        .padding(.vertical, 10)
        .frame(minHeight: 58)
    }
}

extension View {
    /// Knopfbeschriftung bei sehr großer Schrift: höchstens rund 28 Punkte und eine Zeile, damit kein Wort bricht.
    func pultLargeLabel() -> some View { lineLimit(1).dynamicTypeSize(...DynamicTypeSize.accessibility1) }

    func pultBackground() -> some View { background(Stil.paper.ignoresSafeArea()) }

    /// Fester Fuß mit Knopf: eine feine Linie trennt ihn vom Inhalt, der darunter wegrollt.
    func pultFooter() -> some View {
        background(Stil.paper.ignoresSafeArea(edges: .bottom)).overlay(alignment: .top) { Hairline() }
    }

    /// Rand links und rechts.
    func pultMargins() -> some View { padding(.horizontal, Stil.margin) }
}
