import SwiftUI
import UIKit

/// Das ganze Aussehen von NotaVolta an einer Stelle: Farben, Schriften, Abstände. Alle Ansichten lesen nur hier (`Stil`).
/// Weißer Grund, Readex Pro mit großen leichten Ziffern, ein klares Blau für „jetzt dran“. Zeichen der App ist die
/// Tempotreppe aus Notenlinien mit der Note darauf (`LadderStaff`). Eine Treppe heißt überall nur: Das Tempo steigt.
struct NotenpultStyle {
    /// Hintergrund aller Seiten.
    let paper = Color.np(0xFFFFFF, 0x0D1117)
    /// Leicht abgesetzte Fläche (Knöpfe zweiter Ordnung, Eingabefelder).
    let paperShade = Color.np(0xF2F5F9, 0x1A2029)
    /// Grund von Blättern über einer Seite.
    let sheet = Color.np(0xFFFFFF, 0x141A22)
    let ink = Color.np(0x1F2A3A, 0xF1F3F6)
    /// Nebentext (mindestens 4,5:1 auf `paper`).
    let muted = Color.np(0x5B6675, 0xA0ABB9)
    /// Offene Notenlinien.
    let staff = Color.np(0xD5DCE6, 0x3A4452)
    let hairline = Color.np(0xE6EBF1, 0x262E39)
    let accent = Color.np(0x2563EB, 0x7BA3FF)
    let accentFill = Color.np(0x2563EB, 0x3B74F0)
    let onAccent = Color.np(0xFFFFFF, 0xFFFFFF)
    /// Nur für „Alles löschen“: Das lässt sich nicht zurückholen.
    let danger = Color.np(0xC81E1E, 0xDC2626)
    /// Zarte Fläche in der Akzentfarbe.
    let tint = Color.np(0xEAF1FF, 0x1A2744)
    /// Säulen auf dem Pult: die blasse Bahn bis zum Ziel, darin das erreichte Tempo; „alles sauber“, und die Striche der Stufen, die noch fehlen.
    let column = Color.np(0xE9EDF3, 0x232B37)
    let columnFill = Color.np(0x9DAEC6, 0x56657B)
    /// Ein geschaffter Abschnitt zwischen den anderen: klar gefüllt, mit weißer Zahl, aber schwächer als das Blau dessen, was dran ist.
    let columnReached = Color.np(0x5E80BC, 0x466AAE)
    let columnDone = Color.np(0xDCE7FD, 0x1D2E55)
    let columnStep = Color.np(0xC9D9FB, 0x2C4275)

    let corner: CGFloat = 18
    let hairlineWidth: CGFloat = 1
    let margin: CGFloat = 24
    /// Kleines iPhone (SE): dieselben Seiten, etwas enger.
    @MainActor var isSmall: Bool { max(UIScreen.main.bounds.width, UIScreen.main.bounds.height) < 700 }
    @MainActor var buttonHeight: CGFloat { isSmall ? 52 : 56 }
    /// Zwischen Kopfzeile und Titel.
    @MainActor var underHead: CGFloat { isSmall ? 0 : 4 }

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

    func text(_ style: Font.TextStyle = .body, weight: Font.Weight = .regular) -> Font {
        Font.custom(Self.face(weight), size: Self.baseSize(style), relativeTo: style)
    }

    /// Große Ziffer in Bildgröße. Sie wächst nicht mit der Schrift: Sie ist schon das Größte auf der Seite.
    func figure(_ size: CGFloat) -> Font { Font.custom(Self.face(.light), fixedSize: size) }

    /// Zeilenhöhe je Größe: 28/34, 22/28, 20/26, 17/22, 15/20, 13/18. Die Schrift bringt 1,25 mit, der Rest kommt dazu.
    static func leading(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .title: return -1
        case .title2: return 0.5
        case .title3: return 1
        case .headline, .body: return 0.75
        case .subheadline: return 1.25
        case .footnote: return 1.75
        default: return 0
        }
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

extension Text {
    /// Text in Größe, Zeilenhöhe und Farbe der App; bricht um, statt gekürzt zu werden.
    @MainActor func stil(_ style: Font.TextStyle = .body, _ weight: Font.Weight = .regular, _ color: Color = Stil.ink) -> some View {
        let extra = NotenpultStyle.leading(style)
        return font(Stil.text(style, weight: weight))
            .tracking(style == .title ? -0.28 : 0)
            .foregroundStyle(color)
            .lineSpacing(max(0, extra))
            .padding(.vertical, extra / 2)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Zählt vorher, wie viele Zeilen ein Text braucht. So steht der Aufbau fest, bevor etwas gezeichnet ist.
enum TextFit {
    static func width(_ text: String, _ size: CGFloat, weight: Font.Weight = .medium) -> CGFloat {
        guard let font = UIFont(name: NotenpultStyle.face(weight), size: size) else { return 0 }
        return ceil((text as NSString).size(withAttributes: [.font: font]).width)
    }

    static func lines(_ text: String, _ size: CGFloat, weight: Font.Weight = .medium, width: CGFloat) -> Int {
        guard let font = UIFont(name: NotenpultStyle.face(weight), size: size), width > 0 else { return 1 }
        let box = (text as NSString).boundingRect(with: CGSize(width: width, height: .greatestFiniteMagnitude),
                                                  options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: [.font: font], context: nil)
        return max(1, Int((box.height / font.lineHeight).rounded()))
    }

    /// Passt der Text nicht in eine Zeile, genügt sein erster Satz.
    static func oneLine(_ text: String, _ size: CGFloat, width: CGFloat) -> String {
        guard self.width(text, size) > width, let end = text.range(of: ". ") else { return text }
        return String(text[..<end.lowerBound]) + "."
    }
}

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
    enum Kind { case primary, secondary, recording, danger }
    var kind: Kind = .primary
    /// Zwei Zeilen: Wort und was danach gilt.
    var isTall = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var typeSize

    private var height: CGFloat {
        if typeSize.isAccessibilitySize { return isTall ? 76 : 60 }
        return Stil.buttonHeight + (isTall ? 4 : 0)
    }

    private var ink: Color {
        switch kind {
        case .primary, .danger: return Stil.onAccent
        case .secondary: return Stil.ink
        case .recording: return Stil.accent
        }
    }

    private var ground: Color {
        switch kind {
        case .primary: return Stil.accentFill
        case .danger: return Stil.danger
        case .secondary, .recording: return Stil.paperShade
        }
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Stil.text(.body, weight: .medium))
            .multilineTextAlignment(.center)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, minHeight: height)
            .padding(.horizontal, 6)
            .foregroundStyle(ink)
            .background(ground, in: RoundedRectangle(cornerRadius: height / 2, style: .continuous))
            .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.4)
            .contentShape(Rectangle())
    }
}

/// Zeichen und Wort auf einem Knopf.
struct IconText: View {
    let title: String
    let symbol: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: symbol).font(.system(size: symbol == "stop.fill" ? 12 : 14, weight: .medium)).frame(width: 18, height: 18).accessibilityHidden(true)
            Text(title).lineLimit(1)
        }
    }
}

/// Zwei oder drei Knöpfe nebeneinander, mit fester Breite je Knopf (`widths`) oder alle gleich breit.
struct ButtonRow: Layout {
    var spacing: CGFloat = 12
    var widths: [CGFloat] = []

    private func width(_ index: Int, _ count: Int, _ total: CGFloat) -> CGFloat {
        widths.indices.contains(index) ? widths[index] : max(0, (total - spacing * CGFloat(count - 1)) / CGFloat(max(count, 1)))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let fixed = widths.reduce(0, +) + spacing * CGFloat(max(0, subviews.count - 1))
        let total = widths.isEmpty ? (proposal.width ?? 320) : fixed
        let height = subviews.indices.map { subviews[$0].sizeThatFits(ProposedViewSize(width: width($0, subviews.count, total), height: nil)).height }.max() ?? 0
        return CGSize(width: total, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        for index in subviews.indices {
            let size = width(index, subviews.count, bounds.width)
            subviews[index].place(at: CGPoint(x: x, y: bounds.minY), proposal: ProposedViewSize(width: size, height: bounds.height))
            x += size + spacing
        }
    }
}

extension ButtonStyle where Self == PultButtonStyle {
    static var pult: PultButtonStyle { PultButtonStyle(kind: .primary) }
    static var pultSecondary: PultButtonStyle { PultButtonStyle(kind: .secondary) }
}

/// Textknopf in Akzentfarbe.
struct PultLinkStyle: ButtonStyle {
    var color: Color = Stil.accent
    var style: Font.TextStyle = .body
    var weight: Font.Weight = .regular

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Stil.text(style, weight: weight))
            .foregroundStyle(color)
            .multilineTextAlignment(.leading)
            .opacity(configuration.isPressed ? 0.6 : 1)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }
}

/// Kleiner Knopf auf zarter blauer Fläche, 44 hoch: ein Schritt, der weiterhilft, aber nicht der Hauptweg ist.
struct PultPillStyle: ButtonStyle {
    static let inset: CGFloat = 16

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Stil.text(.subheadline, weight: .medium))
            .foregroundStyle(Stil.accent)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, Self.inset)
            .frame(minHeight: 44)
            .background(Stil.tint, in: Capsule())
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(Capsule())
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

/// Seitentitel 28, Zwischentitel 22.
struct PultTitle: View {
    let text: String
    var style: Font.TextStyle = .title
    init(_ text: String, style: Font.TextStyle = .title) {
        self.text = text
        self.style = style
    }

    var body: some View {
        Text(text).stil(style, .medium)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Titel eines Blatts oder Bereichs mit leiser Zeile darunter.
struct TitleBlock: View {
    let title: String
    let sub: String
    var style: Font.TextStyle = .title
    /// 15 = kurze Angabe, 17 = Erklärsatz.
    var subStyle: Font.TextStyle = .subheadline

    var body: some View {
        VStack(alignment: .leading, spacing: subStyle == .body ? 4 : 2) {
            PultTitle(title, style: style)
            Text(sub).stil(subStyle, .regular, Stil.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// „Läufe · Takte 9–16“: Passt es nicht in eine Zeile, beginnen die Takte eine neue, und der Punkt entfällt.
struct SectionName: View {
    let text: String
    var style: Font.TextStyle = .body
    var weight: Font.Weight = .regular
    var color: Color = Stil.ink
    init(_ text: String, style: Font.TextStyle = .body, weight: Font.Weight = .regular, color: Color = Stil.ink) {
        self.text = text
        self.style = style
        self.weight = weight
        self.color = color
    }

    /// Name und Takte getrennt; `nil`, wenn nur eines da ist.
    static func parts(_ text: String) -> (name: String, bars: String)? {
        guard let cut = text.range(of: " · ", options: .backwards) else { return nil }
        return (String(text[..<cut.lowerBound]), String(text[cut.upperBound...]))
    }

    var body: some View {
        if let parts = Self.parts(text) {
            ViewThatFits(in: .horizontal) {
                Text(text).stil(style, weight, color).lineLimit(1)
                VStack(alignment: .leading, spacing: 0) {
                    Text(parts.name).stil(style, weight, color)
                    Text(parts.bars).stil(style, weight, color)
                }
            }
            .multilineTextAlignment(.leading)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(text)
        } else {
            Text(text).stil(style, weight, color).multilineTextAlignment(.leading)
        }
    }
}

/// Name links, Wert rechts; bei sehr großer Schrift untereinander. Eine Zeile hoch 52, mit Nebenzeile 74.
struct PultRow<Leading: View, Value: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var padding: CGFloat = 15
    /// Mindesthöhe.
    var least: CGFloat = 52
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
                .padding(.vertical, 14)
            } else {
                HStack(alignment: .center, spacing: 8) {
                    leading
                    Spacer(minLength: 8)
                    value
                }
                .padding(.vertical, padding)
            }
        }
        .frame(minHeight: least)
        .contentShape(Rectangle())
    }
}

/// Kleine Zeichen neben Text: Pfeil zur nächsten Seite, Menü, Auswahl.
struct Pfeil: View {
    enum Art { case next, menu, choice }
    let art: Art
    var color: Color = Stil.muted
    /// Wächst mit der Schrift, höchstens auf das Anderthalbfache.
    @ScaledMetric(relativeTo: .body) private var one: CGFloat = 1
    private var scale: CGFloat { min(max(one, 1), 1.5) }

    var body: some View {
        Image(systemName: art == .next ? "chevron.right" : art == .menu ? "chevron.down" : "chevron.up.chevron.down")
            .font(.system(size: (art == .menu ? 13 : 11) * scale, weight: .medium))
            .foregroundStyle(color)
            .frame(width: (art == .next ? 14 : 16) * scale)
            .accessibilityHidden(true)
    }
}

/// Zeile mit Text und Wert zum Antippen.
struct ChoiceRow: View {
    let title: String
    let value: String

    var body: some View {
        PultRow {
            Text(title).stil().multilineTextAlignment(.leading)
        } value: {
            HStack(spacing: 4) {
                Text(value).stil(.body, .regular, Stil.accent).multilineTextAlignment(.trailing)
                Pfeil(art: .choice, color: Stil.accent)
            }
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
        PultRow(padding: 4) {
            Text(title).stil()
        } value: {
            HStack(spacing: 0) {
                RoundButton(symbol: "minus", label: T("a11y.less")) { onStep(-1) }
                Text(value).stil(.title3).lineLimit(1).frame(minWidth: 52)
                    .dynamicTypeSize(...DynamicTypeSize.xLarge)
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
    var symbolSize: CGFloat?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: symbolSize ?? size * 0.34, weight: .regular))
                .foregroundStyle(Stil.ink)
                .frame(width: size, height: size)
                .background(Stil.paperShade, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Ein Wahlknopf: gewählt zart mit blauem Rand, sonst Fläche.
struct ChoicePill: View {
    let title: String
    let isOn: Bool
    var height: CGFloat = 44
    var style: Font.TextStyle = .body
    var fills = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Stil.text(style, weight: isOn ? .medium : .regular))
                .foregroundStyle(isOn ? Stil.accent : Stil.ink)
                .lineLimit(1)
                .padding(.horizontal, fills ? 0 : 16)
                .frame(maxWidth: fills ? .infinity : nil, minHeight: height)
                .background(isOn ? Stil.tint : Stil.paperShade, in: Capsule())
                .overlay { if isOn { Capsule().strokeBorder(Stil.accent, lineWidth: 1.5) } }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// Auswahl als umbrechende Wörter.
struct WordChoice<Value: Hashable>: View {
    let options: [(value: Value, title: String)]
    @Binding var selection: Value

    var body: some View {
        ChipFlow(spacing: 8) {
            ForEach(Array(options.enumerated()), id: \.offset) { _, option in
                ChoicePill(title: option.title, isOn: option.value == selection) { selection = option.value }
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

/// Kopf eines Vollbilds oder Blatts: links Schließen oder Zurück, rechts eine Handlung.
struct SheetHead: View {
    var symbol = "xmark"
    var action: String?
    var enabled = true
    let onClose: () -> Void
    var onAction: () -> Void = {}

    var body: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: symbol).font(.system(size: 16, weight: .medium)).foregroundStyle(Stil.ink)
                    .frame(width: 44, height: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T(symbol == "xmark" ? "common.close" : "common.back"))
            .accessibilityIdentifier("close")
            Spacer(minLength: 8)
            if let action {
                Button(action: onAction) {
                    Text(action).font(Stil.text(.body, weight: .medium)).foregroundStyle(enabled ? Stil.accent : Stil.muted)
                        .lineLimit(1)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!enabled)
                .accessibilityIdentifier("headAction")
            }
        }
        .frame(height: 44)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .pultMargins()
    }
}

private struct ScrollTop: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

/// Merkt, ob etwas unter die Kopfzeile gerollt ist. Ab iOS 18 meldet die Rollansicht ihre Lage selbst.
private struct ScrollWatch: ViewModifier {
    @Binding var isScrolled: Bool

    func body(content: Content) -> some View {
        if #available(iOS 18, *) {
            content.onScrollGeometryChange(for: Bool.self) { $0.contentOffset.y + $0.contentInsets.top > 4 } action: { _, now in isScrolled = now }
        } else {
            content.onPreferenceChange(ScrollTop.self) { isScrolled = $0 < -4 }
        }
    }
}

/// Seite mit fester Kopfzeile. Rollt etwas darunter, bekommt sie unten eine Linie.
struct PultPage<Head: View, Content: View>: View {
    /// Bildschirmfotos: rollt nach dem Aufbau ans Ende.
    var showsEnd = false
    @ViewBuilder var head: Head
    @ViewBuilder var content: Content
    @State private var isScrolled = false

    var body: some View {
        VStack(spacing: 0) {
            head.overlay(alignment: .bottom) { Hairline().opacity(isScrolled ? 1 : 0) }
            ScrollViewReader { proxy in
                ScrollView {
                    content
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(GeometryReader { geo in
                            Color.clear.preference(key: ScrollTop.self, value: geo.frame(in: .named("pultPage")).minY)
                        })
                        .id("content")
                }
                .coordinateSpace(name: "pultPage")
                .scrollBounceBehavior(.basedOnSize)
                .scrollDismissesKeyboard(.interactively)
                .modifier(ScrollWatch(isScrolled: $isScrolled))
                .task {
                    guard showsEnd else { return }
                    try? await Task.sleep(nanoseconds: 700_000_000)
                    proxy.scrollTo("content", anchor: .bottom)
                    // Auf einem langsamen Mac stand der Inhalt beim ersten Mal manchmal noch nicht.
                    try? await Task.sleep(nanoseconds: 500_000_000)
                    proxy.scrollTo("content", anchor: .bottom)
                }
            }
        }
    }
}

/// Blatt über einer Seite, genau so hoch wie sein Inhalt.
struct PultSheet<Content: View>: View {
    var action: String?
    var enabled = true
    /// Es wurde etwas eingegeben: Wischen schließt das Blatt dann nicht mehr, und das Kreuz fragt einmal nach.
    var hasChanges = false
    let onClose: () -> Void
    var onAction: () -> Void = {}
    @ViewBuilder var content: Content
    @State private var height: CGFloat = 300
    @State private var isAsking = false

    var body: some View {
        PultPage {
            SheetHead(action: action, enabled: enabled, onClose: { if hasChanges { isAsking = true } else { onClose() } }, onAction: onAction).padding(.top, 8)
        } content: {
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .pultMargins()
                .padding(.top, 4)
                .padding(.bottom, 16)
                .background(GeometryReader { geo in
                    Color.clear.onAppear { height = geo.size.height }.onChange(of: geo.size.height) { _, new in height = new }
                })
        }
        .interactiveDismissDisabled(hasChanges)
        .asksToDiscard($isAsking, title: T("draft.title"), action: onClose)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .background(Stil.sheet.ignoresSafeArea())
        .presentationDetents([.height(52 + height)])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(28)
        .presentationBackground(Stil.sheet)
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
    var height: CGFloat = 48
    /// Ohne Beschriftung: Der Titel des Blatts sagt schon, was hineinkommt.
    var isBare = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Bei sehr großer Schrift bricht auch ein kurzes Feld um, statt den Text abzuschneiden.
        let range = typeSize.isAccessibilitySize ? lines.lowerBound...max(lines.upperBound, 3) : lines
        VStack(alignment: .leading, spacing: 6) {
            if !isBare { Text(title).stil(.subheadline, .regular, Stil.muted).accessibilityHidden(true) }
            TextField(title, text: $text, prompt: Text(verbatim: ""), axis: range.upperBound > 1 ? .vertical : .horizontal)
                .lineLimit(range)
                .font(Stil.text(.body))
                .foregroundStyle(Stil.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 13)
                .frame(minHeight: height, alignment: .topLeading)
                .background(Stil.paperShade, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }
}

/// Datum oder Uhrzeit: Name links, Wert rechts wie jede andere Auswahl. Antippen klappt den Wähler des iPhones darunter auf.
struct DateRow<Picker: View>: View {
    let title: String
    let value: String
    @ViewBuilder var picker: Picker
    @State private var isOpen = false

    var body: some View {
        VStack(spacing: 0) {
            Button { isOpen.toggle() } label: { ChoiceRow(title: title, value: value) }.buttonStyle(.plain)
            if isOpen { picker.datePickerStyle(.wheel).labelsHidden().dynamicTypeSize(...DynamicTypeSize.xxxLarge).frame(maxWidth: .infinity) }
        }
    }
}

/// Schalter: Titel, rechts der Schalter des iPhones in Akzentfarbe.
struct SwitchRow: View {
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            Text(title).stil()
        }
        .tint(Stil.accentFill)
        .padding(.vertical, 4)
        .frame(minHeight: 52)
    }
}

extension View {
    /// Vor dem Verlust einer Eingabe: einmal fragen, der sichere Weg ist „Weiter bearbeiten“.
    func asksToDiscard(_ isAsking: Binding<Bool>, title: String, text: String = "", action: @escaping () -> Void) -> some View {
        confirmationDialog(title, isPresented: isAsking, titleVisibility: .visible) {
            Button(T("draft.discard"), role: .destructive, action: action)
            Button(T("draft.keep"), role: .cancel) {}
        } message: {
            if !text.isEmpty { Text(text) }
        }
    }

    /// Knopfbeschriftung bei sehr großer Schrift: höchstens rund 28 Punkte und eine Zeile, damit kein Wort bricht.
    func pultLargeLabel() -> some View { lineLimit(1).dynamicTypeSize(...DynamicTypeSize.accessibility1) }

    /// Grund jeder ganzen Seite. Text wächst bis rund 33 Punkte, darüber bräche fast jedes Wort.
    func pultBackground() -> some View { dynamicTypeSize(...DynamicTypeSize.accessibility2).background(Stil.paper.ignoresSafeArea()) }

    /// Fester Fuß mit Knopf: eine feine Linie trennt ihn vom Inhalt, der darunter wegrollt.
    func pultFooter() -> some View {
        background(Stil.paper.ignoresSafeArea(edges: .bottom)).overlay(alignment: .top) { Hairline() }
    }

    /// Rand links und rechts.
    func pultMargins() -> some View { padding(.horizontal, Stil.margin) }
}
