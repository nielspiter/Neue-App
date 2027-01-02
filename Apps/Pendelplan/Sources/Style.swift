import SwiftUI
import UIKit
import PhotoCore

/// Gestaltung „Zwei Häuser“ (25.12.2026, geprüfter Meisterentwurf). Alle Farben, Schriften und Maße stehen nur hier.
/// Ein Haus ist ein Aufenthalt, seine Breite sind die Nächte (oder der Anteil in Euro). Satteldach in Zinnober = du,
/// Pultdach in Blau = die andere Person. Das Licht zeigt, wo die Kinder heute schlafen, nichts anderes ist gelb. Form und Farbe
/// sagen dasselbe, die Häuser bleiben also auch ohne Farbe unterscheidbar.
enum Style {
    // MARK: Farben (hell / dunkel)
    // Weißer Grund ohne Karten. Farbe tragen nur die Häuser und ihre Kalendertage. Knöpfe, Links, Pfeile und Schalter sind
    // `ink`: So bedeutet Blau immer nur die andere Person.

    static let background = dynamic(light: 0xFFFFFF, dark: 0x0E0F14)
    static let ink = dynamic(light: 0x15161C, dark: 0xF3F4F8)
    static let onInk = dynamic(light: 0xFFFFFF, dark: 0x15161C)
    static let mute = dynamic(light: 0x646874, dark: 0xA3A8B6)
    /// Feine Trennlinie zwischen Zeilen.
    static let hairline = dynamic(light: 0xE9EBF0, dark: 0x262934)
    /// Zweiter Knopf, Kästen, Eingabefelder.
    static let soft = dynamic(light: 0xF4F5F8, dark: 0x1A1C24)
    /// Rand gestrichelter Häuser ohne Person und leerer Auswahlkreise.
    static let quiet = dynamic(light: 0xA9AEBA, dark: 0x5A6070)

    /// Eingeschalteter Schalter. Dunkel etwas dunkler als `ink`, sonst wäre der weiße Knopf darauf nicht zu sehen.
    static let toggleOn = dynamic(light: 0x15161C, dark: 0x6B7182)

    /// Du: Zinnober. Die Wände sind eine einzige ruhige Fläche, ohne Verlauf und Glanz.
    static let homeA = dynamic(light: 0xF2512D, dark: 0xF05E3C)
    static let homeAText = dynamic(light: 0xC23A17, dark: 0xFF8E73)
    /// Andere Person: Blau.
    static let homeB = dynamic(light: 0x2F45C9, dark: 0x5369E8)
    static let homeBText = dynamic(light: 0x2F45C9, dark: 0x97A6FF)

    /// Brennendes Licht: Hier schlafen die Kinder heute.
    static let light = dynamic(light: 0xFFD84D, dark: 0xFFD84D)
    /// Vorhang hinter einem großen hellen Fenster.
    static let curtain = dynamic(light: 0xFFF6D0, dark: 0xFFF6D0)
    /// Schrift auf dem Licht.
    static let onLight = dynamic(light: 0x15161C, dark: 0x15161C)

    /// Gehweg vor den Häusern: Kante und Fläche.
    static let curb = dynamic(light: 0xC9CED9, dark: 0x3A3E4B)
    static let walk = dynamic(light: 0xDDE1E9, dark: 0x2A2D38)

    /// Allergie, Warnungen und unsicher gelesene Angaben.
    static let alert = dynamic(light: 0xB3202A, dark: 0xFF9A9A)

    static func home(_ role: ParentRole) -> Color { role == .me ? homeA : homeB }
    /// Zuhause-Farbe als Schrift (Kontrast mindestens 4,5:1).
    static func homeText(_ role: ParentRole) -> Color { role == .me ? homeAText : homeBText }
    /// Dachkante.
    static func roof(_ role: ParentRole) -> Color {
        role == .me ? dynamic(light: 0xB93312, dark: 0xA8341A) : dynamic(light: 0x1E2E94, dark: 0x2F40AE)
    }
    /// Band hinter den Tagen unter einem Haus: dieselbe Farbe, ganz hell, damit graue Schrift darauf lesbar bleibt.
    static func yard(_ role: ParentRole) -> Color {
        role == .me ? dynamic(light: 0xFFEDE7, dark: 0x35190F) : dynamic(light: 0xEBEEFC, dark: 0x191F42)
    }
    /// Dunkles Fensterglas.
    static func glass(_ role: ParentRole) -> Color {
        role == .me ? dynamic(light: 0x9C3216, dark: 0x76240F) : dynamic(light: 0x1C2B88, dark: 0x1D2975)
    }
    /// Fensterrahmen.
    static func frame(_ role: ParentRole) -> Color {
        role == .me ? dynamic(light: 0xFFE4DB, dark: 0xFFD6CA) : dynamic(light: 0xDCE2FB, dark: 0xD5DCFF)
    }
    /// Schrift auf der Zuhause-Farbe.
    static func onHome(_ role: ParentRole) -> Color {
        role == .me ? dynamic(light: 0x15161C, dark: 0x15161C) : dynamic(light: 0xFFFFFF, dark: 0xFFFFFF)
    }

    // MARK: Maße

    /// Ecken von Kästen.
    static let radius: CGFloat = 20
    /// Seitenrand der Bildschirme.
    static let gutter: CGFloat = 20
    /// Mindestgröße jeder Tippfläche.
    static let tap: CGFloat = 44
    /// Höhe der großen Pillen-Knöpfe.
    static let buttonHeight: CGFloat = 54
    /// Mindesthöhe einer Zeile.
    static let rowHeight: CGFloat = 52
    /// Höhe des Gehwegs, auf dem die Häuser stehen.
    static let ground: CGFloat = 10

    /// Größte Textstufe der App: Titel etwa 50 pt, Text etwa 40 pt. Darüber brächen Wörter und Beträge auseinander.
    static let largestType = DynamicTypeSize.accessibility3

    // MARK: Schriften: iOS-Systemschrift (SF Pro), alle Größen wachsen mit der Textgröße des iPhones. Nie unter 13 pt.

    private static func minStyle(_ style: Font.TextStyle) -> Font.TextStyle {
        style == .caption || style == .caption2 ? .footnote : style
    }

    /// Überschrift: Semibold.
    static func head(_ style: Font.TextStyle) -> Font {
        .system(minStyle(style), design: .default, weight: .semibold)
    }

    /// Lesetext.
    static func text(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        .system(minStyle(style), design: .default, weight: weight)
    }

    /// Zahlen, Uhrzeiten, Beträge: gleich breite Ziffern.
    static func number(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        .system(minStyle(style), design: .default, weight: weight).monospacedDigit()
    }

    static func number(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default).monospacedDigit()
    }

    /// Titel einer Seite.
    static let hero = Font.system(.largeTitle, design: .default, weight: .semibold)

    // MARK: Lange Wörter bei großer Schrift

    /// Schriftgröße je großer Textstufe von iOS.
    enum TextKind {
        case title, body

        var steps: [(DynamicTypeSize, CGFloat)] {
            switch self {
            case .title: return [(.accessibility3, 52), (.accessibility2, 48), (.accessibility1, 44), (.xxxLarge, 40), (.xLarge, 36)]
            case .body: return [(.accessibility3, 40), (.accessibility2, 33), (.accessibility1, 28), (.xxxLarge, 23), (.xLarge, 19)]
            }
        }
    }

    /// Größte Textstufe, bei der das längste Wort noch in eine Zeile passt. SwiftUI trennt sonst mitten im Wort.
    static func largestType(for text: String, kind: TextKind, width: CGFloat = 330) -> DynamicTypeSize {
        let longest = text.split { $0 == " " || $0 == "-" || $0 == "\n" || $0 == "/" }.map(\.count).max() ?? 0
        let fits = kind.steps.first { CGFloat(longest) * $0.1 * 0.56 <= width }
        return fits?.0 ?? .large
    }

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }
}

extension View {
    /// Begrenzt die Schrift nur so weit, dass das längste Wort nicht zerbricht.
    func keepsWords(_ text: String, kind: Style.TextKind = .body, width: CGFloat = 330) -> some View {
        dynamicTypeSize(...Style.largestType(for: text, kind: kind, width: width))
    }

    /// Hintergrund jedes Bildschirms.
    func pageBackground() -> some View { background(Style.background.ignoresSafeArea()) }

    /// Ruhiger Kasten.
    func softBox(padding: CGFloat = 18) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Style.soft, in: RoundedRectangle(cornerRadius: Style.radius, style: .continuous))
    }

    /// Feine Linie unter einer Listenzeile.
    func rowRule() -> some View {
        overlay(alignment: .bottom) { Rectangle().fill(Style.hairline).frame(height: 1).accessibilityHidden(true) }
    }

    /// Deckt die Statusleiste ab, damit beim Scrollen nichts unter der Uhr steht.
    func statusBarCover() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Style.background, ignoresSafeAreaEdges: .top)
        }
    }

    /// Eingabefeld auf ruhiger Fläche.
    func fieldFrame() -> some View {
        font(Style.text(.body))
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(minHeight: Style.rowHeight)
            .background(Style.soft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

/// Kleine Überschrift über einem Feld: grau, Semibold, normale Schreibung (keine Versalien).
struct FieldLabel: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Style.text(.footnote, weight: .semibold))
            .foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Große Pille. `ink` = die eine Haupthandlung, `soft` = zweiter Knopf. Gesperrt: helle Fläche mit lesbarer Schrift.
struct PillButtonStyle: ButtonStyle {
    var fill: Color
    var foreground: Color
    var height: CGFloat = Style.buttonHeight

    func makeBody(configuration: Configuration) -> some View {
        Face(configuration: configuration, fill: fill, foreground: foreground, height: height)
    }

    private struct Face: View {
        @Environment(\.isEnabled) private var isEnabled
        let configuration: ButtonStyle.Configuration
        let fill: Color
        let foreground: Color
        let height: CGFloat

        var body: some View {
            configuration.label
                .font(Style.text(.body, weight: .semibold))
                .foregroundStyle(isEnabled ? foreground : Style.mute)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: height)
                .background(isEnabled ? fill : Style.soft, in: RoundedRectangle(cornerRadius: height / 2, style: .continuous))
                .contentShape(Rectangle())
                .opacity(configuration.isPressed ? 0.75 : 1)
        }
    }
}

extension ButtonStyle where Self == PillButtonStyle {
    static var ink: PillButtonStyle { PillButtonStyle(fill: Style.ink, foreground: Style.onInk) }
    static var soft: PillButtonStyle { PillButtonStyle(fill: Style.soft, foreground: Style.ink) }
    /// 44 pt hoch, für Antworten mitten auf einer Seite.
    static var smallInk: PillButtonStyle { PillButtonStyle(fill: Style.ink, foreground: Style.onInk, height: Style.tap) }
    static var smallSoft: PillButtonStyle { PillButtonStyle(fill: Style.soft, foreground: Style.ink, height: Style.tap) }
}

/// Textknopf in `ink`, 44 pt hoch.
struct TextButton: View {
    let title: String
    let action: () -> Void

    init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Style.text(.subheadline, weight: .semibold))
                .foregroundStyle(Style.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: Style.tap)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Zwei Knöpfe nebeneinander, bei großer Schrift untereinander. Bewusst ohne `ViewThatFits`: Im unteren Randbereich
/// schaukelte sich die Anordnung auf und der Bildschirm blieb leer (Bildschirmfoto-Lauf 50283912379).
struct ButtonPair<First: View, Second: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let first: First
    let second: Second

    init(@ViewBuilder first: () -> First, @ViewBuilder second: () -> Second) {
        self.first = first()
        self.second = second()
    }

    var body: some View {
        let layout = typeSize >= .xxxLarge ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        layout {
            first
            second
        }
    }
}

/// Seite mit Knöpfen am unteren Rand. Bei Bedienungshilfen-Schrift gibt es keinen festen Fuß: Die Knöpfe rollen mit.
struct FooterPage<Content: View, Footer: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Knopf auch bei Bedienungshilfen-Schrift fest am Rand (nur für den Hauptknopf oder die eine Antwort).
    let isPinned: Bool
    let content: Content
    let footer: Footer
    /// Läuft gerade Inhalt unter dem Knopfbereich durch?
    @State private var isCovering = false
    /// Sichtbare Höhe über dem Knopfbereich; 0 = nicht gemessen oder kein fester Fuß.
    @State private var fold: CGFloat = 0

    init(isPinned: Bool = false, @ViewBuilder content: () -> Content, @ViewBuilder footer: () -> Footer) {
        self.isPinned = isPinned
        self.content = content()
        self.footer = footer()
    }

    var body: some View {
        let large = typeSize.isAccessibilitySize && !isPinned
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                content
                if large {
                    VStack(spacing: 10) { footer }
                        .padding(.horizontal, Style.gutter)
                        .padding(.vertical, 24)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                GeometryReader { proxy in
                    Color.clear.preference(key: FooterEdges.self, value: FooterEdges(contentEnd: proxy.frame(in: .global).maxY))
                }
            }
            .padding(.bottom, large ? 0 : 20)
            .environment(\.fold, large ? 0 : fold)
        }
        .background {
            GeometryReader { proxy in
                Color.clear.preference(key: FooterEdges.self, value: FooterEdges(pageTop: proxy.frame(in: .global).minY))
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !large {
                BottomBar(showsRule: isCovering) { footer }
                    .background {
                        GeometryReader { proxy in
                            Color.clear.preference(key: FooterEdges.self, value: FooterEdges(barTop: proxy.frame(in: .global).minY))
                        }
                    }
            }
        }
        .onPreferenceChange(FooterEdges.self) { edges in
            isCovering = edges.isCovering
            if abs(edges.fold - fold) > 0.5 { fold = edges.fold }
        }
    }
}

/// Wo der Inhalt endet und wo der Knopfbereich beginnt. Daraus folgt, ob die Trennlinie nötig ist.
struct FooterEdges: Equatable, PreferenceKey {
    var contentEnd: CGFloat?
    var barTop: CGFloat?
    /// Oberkante der rollenden Seite.
    var pageTop: CGFloat?

    /// Sichtbare Höhe zwischen Seitenanfang und Knopfbereich.
    var fold: CGFloat {
        guard let barTop, let pageTop else { return 0 }
        return max(barTop - pageTop, 0)
    }

    var isCovering: Bool {
        guard let contentEnd, let barTop else { return false }
        return contentEnd > barTop + 1
    }

    static var defaultValue: FooterEdges { FooterEdges() }

    static func reduce(value: inout FooterEdges, nextValue: () -> FooterEdges) {
        let next = nextValue()
        value.contentEnd = next.contentEnd ?? value.contentEnd
        value.barTop = next.barTop ?? value.barTop
        value.pageTop = next.pageTop ?? value.pageTop
    }
}

private struct FoldKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    /// Sichtbare Höhe einer `FooterPage` über ihrem Knopfbereich.
    var fold: CGFloat {
        get { self[FoldKey.self] }
        set { self[FoldKey.self] = newValue }
    }
}

/// Spalte, in der beim Öffnen keine Zeile halb unter dem Knopfbereich liegt: Passt eine nicht mehr ganz, bekommt die Stelle mit
/// `takesSlack()` darüber etwas mehr Luft, und die Zeile beginnt erst unter der Kante. Jede Zeile ist ein eigenes Kind.
struct FoldColumn<Content: View>: View {
    @Environment(\.fold) private var fold
    /// Platz über der Spalte in derselben Seite.
    let offset: CGFloat
    let isActive: Bool
    /// So viel Luft darf über einer Zeile höchstens dazukommen.
    let limit: CGFloat
    let content: Content

    init(offset: CGFloat = 0, isActive: Bool = true, limit: CGFloat = FoldLayout.limit, @ViewBuilder content: () -> Content) {
        self.offset = offset
        self.isActive = isActive
        self.limit = limit
        self.content = content()
    }

    var body: some View {
        FoldLayout(fold: isActive && fold > 0 ? fold - offset : 0, limit: limit) { content }
    }
}

struct FoldLayout: Layout {
    struct Slack: LayoutValueKey {
        static let defaultValue = false
    }

    /// So viel von der Luft über einer Zeile nimmt sie höchstens selbst und wird dafür höher.
    struct Stretch: LayoutValueKey {
        static let defaultValue: CGFloat = 0
    }

    /// Mehr Luft als das sähe leer aus.
    static let limit: CGFloat = 130
    let fold: CGFloat
    var limit: CGFloat = FoldLayout.limit

    /// Luft über jeder Zeile.
    static func gaps(heights: [CGFloat], takesSlack: [Bool], fold: CGFloat, limit: CGFloat = FoldLayout.limit) -> [CGFloat] {
        var result = [CGFloat](repeating: 0, count: heights.count)
        var top: CGFloat = 0
        for (index, height) in heights.enumerated() {
            let isCut = top < fold - 1 && top + height > fold + 1
            if isCut {
                let missing = fold - top
                if missing <= limit, let slot = (0...index).last(where: { takesSlack[$0] }) { result[slot] = missing }
                return result
            }
            top += height
        }
        return result
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil)) }
        let extra = gaps(sizes, subviews: subviews).reduce(0, +)
        let height = sizes.reduce(0) { $0 + $1.height }
        let widest = sizes.map(\.width).max() ?? 0
        return CGSize(width: proposal.width ?? widest, height: height + extra)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let room = ProposedViewSize(width: bounds.width, height: nil)
        let sizes = subviews.map { $0.sizeThatFits(room) }
        let extra = gaps(sizes, subviews: subviews)
        var top = bounds.minY
        for index in subviews.indices {
            let grown: CGFloat = min(extra[index], subviews[index][Stretch.self])
            let size: ProposedViewSize = grown > 0 ? ProposedViewSize(width: bounds.width, height: sizes[index].height + grown) : room
            top += extra[index] - grown
            subviews[index].place(at: CGPoint(x: bounds.minX, y: top), anchor: .topLeading, proposal: size)
            top += sizes[index].height + grown
        }
    }

    private func gaps(_ sizes: [CGSize], subviews: Subviews) -> [CGFloat] {
        Self.gaps(heights: sizes.map(\.height), takesSlack: subviews.map { $0[Slack.self] }, fold: fold, limit: limit)
    }
}

extension View {
    /// Über dieser Zeile einer `FoldColumn` darf mehr Luft stehen.
    func takesSlack() -> some View { layoutValue(key: FoldLayout.Slack.self, value: true) }

    /// Diese Zeile füllt die Luft bis zu dieser Höhe selbst aus, statt sie über sich zu lassen.
    func stretches(_ most: CGFloat) -> some View { layoutValue(key: FoldLayout.Stretch.self, value: most) }
}

/// Knopfbereich am unteren Rand, 12 pt über der Menüleiste. Deckender Grund; eine feine Oberkante nur, solange
/// Inhalt darunter durchrollt: Er endet dann an einer klaren Linie, nie halb ausgeblendet.
struct BottomBar<Content: View>: View {
    var showsRule = false
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 8) { content }
            .padding(.horizontal, Style.gutter)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(Style.background)
            .overlay(alignment: .top) {
                Rectangle().fill(Style.hairline).frame(height: 1).opacity(showsRule ? 1 : 0).accessibilityHidden(true)
            }
    }
}

/// Überschrift eines Abschnitts: 20 pt.
struct SectionTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Style.head(.title3))
            .foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .keepsWords(text)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Titel einer Seite, optional mit einem farbigen Teil („Leo und Mia sind **bei dir.**“).
struct ScreenTitle: View {
    let text: String
    var highlight: String = ""
    var color: Color = Style.ink
    /// Platz für das längste Wort.
    var width: CGFloat = 340
    /// Eine Stufe kleiner, für niedrige Bildschirme.
    var isSmall = false

    init(_ text: String, highlight: String = "", color: Color = Style.ink, width: CGFloat = 340, isSmall: Bool = false) {
        self.text = text
        self.isSmall = isSmall
        self.width = width
        self.highlight = highlight
        self.color = color
    }

    var body: some View {
        Text(Highlight.text(text, highlight: highlight, color: color))
            .font(isSmall ? Style.head(.title) : Style.hero)
            .foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .keepsWords(text, kind: .title, width: width)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Text mit einem farbig hervorgehobenen Teil. Bei mehreren Fundstellen zählt die letzte.
enum Highlight {
    static func text(_ full: String, highlight: String, color: Color) -> AttributedString {
        var attributed = AttributedString(full)
        if !highlight.isEmpty, let range = attributed.range(of: highlight, options: .backwards) {
            attributed[range].foregroundColor = color
        }
        return attributed
    }
}

/// Runder Kopfknopf auf ruhiger Fläche: Schließen, Zurück, Monat blättern. Überall gleich groß.
struct RoundButton: View {
    let symbol: String
    let label: String
    let action: () -> Void
    @ScaledMetric(relativeTo: .body) private var symbolSize: CGFloat = 17

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: min(symbolSize, 24), weight: .semibold))
                .foregroundStyle(Style.ink)
                .frame(width: Style.tap, height: Style.tap)
                .background(Style.soft, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Titel links, Schließen rechts auf derselben Höhe.
struct TitleBar: View {
    let title: String
    let onClose: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            ScreenTitle(title, width: 300).frame(maxWidth: .infinity, alignment: .leading)
            RoundButton(symbol: "xmark", label: T("common.close"), action: onClose)
        }
    }
}
