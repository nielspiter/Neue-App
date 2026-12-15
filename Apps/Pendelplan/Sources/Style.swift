import SwiftUI
import UIKit
import PhotoCore

/// Gestaltung „Zeitkarte“ (Entwurf `entwuerfe/stile.json`, Stil S1): Pendler-Monatskarte mit Lochrand und
/// Entwerter-Stempel. Alle Farben, Schriften, Ecken, Linien und Maße stehen nur hier; ein Stilwechsel ändert nur diese Datei.
/// Zwei gleichwertige Farben für die zwei Zuhause: `homeA` = bei mir, `homeB` = beim anderen Elternteil.
enum Style {
    // MARK: Farben (hell / dunkel)

    static let background = dynamic(light: 0xEDEFF5, dark: 0x10121A)
    static let ink = dynamic(light: 0x121521, dark: 0xEDEFF5)
    static let mute = dynamic(light: 0x545B70, dark: 0xA9AFC2)
    static let card = dynamic(light: 0xFFFFFF, dark: 0x1A1D28)
    static let line = dynamic(light: 0x121521, dark: 0x9AA0B4)
    /// Feine Trennlinie zwischen Listenzeilen (Linie, stark aufgehellt).
    static let hairline = dynamic(light: 0xC3C7D3, dark: 0x343846)
    /// Zuhause A („bei mir“): helle Koralle. Nur für Flächen (Leiste, Waage, Kalender), nie als Schriftfarbe auf hellem
    /// Grund (Kontrast nur 3,0:1). Für Text `homeAText`, für Knopfflächen `homeAAction`.
    static let homeA = dynamic(light: 0xF2512D, dark: 0xFF6B4A)
    /// Koralle als Schrift: dunkler, Kontrast 5,2:1 auf dem Grund, 6,0:1 auf Weiß (dunkel: 7,3:1 auf der Karte).
    static let homeAText = dynamic(light: 0xB5361A, dark: 0xFF8A70)
    /// Koralle als Knopffläche mit `onHomeAAction`: weiße Schrift 6,0:1 (dunkel: dunkle Schrift 6,6:1).
    static let homeAAction = dynamic(light: 0xB5361A, dark: 0xFF6B4A)
    static let onHomeAAction = dynamic(light: 0xFFFFFF, dark: 0x10121A)
    /// Zuhause B („beim anderen Elternteil“): Kobalt.
    static let homeB = dynamic(light: 0x2F45C9, dark: 0x7B8CFF)
    /// Zarte Flächen in den Zuhause-Farben (Markierungen im Brief, Plus-Spalte).
    static let homeATint = dynamic(light: 0xFDE3DC, dark: 0x3A1F1A)
    static let homeBTint = dynamic(light: 0xDDE1F7, dark: 0x1E2448)
    /// Schrift auf den Zuhause-Farben.
    static let onHome = dynamic(light: 0xFFFFFF, dark: 0x10121A)
    /// Akzent für Knöpfe (Kobalt, Kontrast zu Weiß über 4,5:1).
    static let action = Color(hex: 0x2F45C9)
    /// Dunkler Block-Knopf (Tinte) und seine Schrift.
    static let inkFill = ink
    static let onInk = dynamic(light: 0xFFFFFF, dark: 0x10121A)
    static let warning = dynamic(light: 0xA34100, dark: 0xFFB07A)
    /// Unsicher gelesene Angaben (Foto-Auswertung): kräftiges Rot mit Kontrast über 4,5:1 auf Weiß.
    static let uncertain = dynamic(light: 0xC2361A, dark: 0xFF8A70)

    static func home(_ role: ParentRole) -> Color { role == .me ? homeA : homeB }
    /// Zuhause-Farbe als Schrift (Kontrast mindestens 4,5:1).
    static func homeText(_ role: ParentRole) -> Color { role == .me ? homeAText : homeB }
    static func homeTint(_ role: ParentRole) -> Color { role == .me ? homeATint : homeBTint }

    // MARK: Formen und Maße

    static let radius: CGFloat = 3
    static let lineWidth: CGFloat = 1.5
    /// Durchmesser der Lochung am Rand einer Karte.
    static let punch: CGFloat = 9
    /// Seitenrand der Bildschirme.
    static let gutter: CGFloat = 20
    /// Mindestgröße jeder Tippfläche.
    static let tap: CGFloat = 44
    /// Höhe der großen Block-Knöpfe.
    static let buttonHeight: CGFloat = 50
    /// Pendel-Leiste: Höhe des Bandes, Überstand der Kerbe, Breite der Kerbe.
    static let bandHeight: CGFloat = 30
    static let notchOverhang: CGFloat = 9
    static let notchWidth: CGFloat = 4
    /// Mini-Band im Plan-Assistenten (mindestens 12 pt hoch).
    static let miniBandHeight: CGFloat = 14
    /// Strichmuster für gestrichelte Linien (Abriss einer Fahrkarte).
    static let dash: [CGFloat] = [4, 3]
    /// Neigung der Stempel in Grad.
    static let stampTilt: Double = -4

    // MARK: Schriften „Zeitkarte“
    // Alata (Überschriften), Mukta (Text, 400/600/800), Anonymous Pro (Zahlen, 400/700). Liegen als .ttf in
    // Resources/Fonts (SIL Open Font License) und sind in project.yml unter UIAppFonts eingetragen. Fehlen sie,
    // nimmt die App die Systemschrift. Alle Größen wachsen mit der Textgröße des iPhones (relativeTo:).

    enum FontName {
        static let head = "Alata-Regular"
        static let text = "Mukta-Regular"
        static let textSemibold = "Mukta-SemiBold"
        static let textHeavy = "Mukta-ExtraBold"
        static let number = "AnonymousPro-Regular"
        static let numberBold = "AnonymousPro-Bold"
    }

    /// Sind die eigenen Schriften geladen? Sonst Rückfall auf Systemschriften.
    static let hasCustomFonts: Bool = [FontName.head, FontName.text, FontName.number]
        .allSatisfy { UIFont(name: $0, size: 12) != nil }

    /// Grundgröße je Textstufe (wie iOS bei Standard-Textgröße). Nebentext nie unter 13 pt.
    static func baseSize(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: return 34
        case .title: return 28
        case .title2: return 22
        case .title3: return 20
        case .headline, .body: return 17
        case .callout: return 16
        case .subheadline: return 15
        default: return 13
        }
    }

    /// Systemschrift-Stufe für den Rückfall: Bildunterschriften werden zu „footnote“ (13 pt).
    private static func fallbackStyle(_ style: Font.TextStyle) -> Font.TextStyle {
        style == .caption || style == .caption2 ? .footnote : style
    }

    private static func isStrong(_ weight: Font.Weight) -> Bool {
        weight == .bold || weight == .heavy || weight == .black
    }

    /// Überschrift (Alata).
    static func head(_ style: Font.TextStyle) -> Font {
        head(size: baseSize(style), relativeTo: style)
    }

    static func head(size: CGFloat, relativeTo style: Font.TextStyle) -> Font {
        hasCustomFonts ? .custom(FontName.head, size: size, relativeTo: style)
            : .system(fallbackStyle(style), design: .default, weight: .heavy)
    }

    /// Lesetext (Mukta).
    static func text(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        guard hasCustomFonts else { return .system(fallbackStyle(style), design: .default, weight: weight) }
        let name: String
        if isStrong(weight) {
            name = FontName.textHeavy
        } else if weight == .semibold || weight == .medium {
            name = FontName.textSemibold
        } else {
            name = FontName.text
        }
        return .custom(name, size: baseSize(style), relativeTo: style)
    }

    /// Zahlen, Uhrzeiten, Beträge, Fahrkarten-Felder (Anonymous Pro).
    static func number(_ style: Font.TextStyle, weight: Font.Weight = .bold) -> Font {
        number(size: baseSize(style), relativeTo: style, weight: weight)
    }

    static func number(size: CGFloat, relativeTo style: Font.TextStyle, weight: Font.Weight = .bold) -> Font {
        guard hasCustomFonts else { return .system(fallbackStyle(style), design: .monospaced, weight: weight) }
        let bold = isStrong(weight) || weight == .semibold
        return .custom(bold ? FontName.numberBold : FontName.number, size: size, relativeTo: style)
    }

    /// Sehr große Zeile auf „Heute“ (wächst mit der Textgröße).
    static let hero = head(size: 34, relativeTo: .largeTitle)
    /// Sehr große Zahl (Saldo, Übergabe-Tag).
    static func bigNumber(_ size: CGFloat = 48) -> Font { number(size: size, relativeTo: .largeTitle) }

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }
}

/// Karte wie eine Fahrkarte: weiße Fläche, dünne dunkle Linie, kleine Ecken, links eine Lochung.
struct TicketCard: ViewModifier {
    var punched = true
    var padding: CGFloat = 14

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .padding(.leading, punched ? 8 : 0)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Style.card, in: RoundedRectangle(cornerRadius: Style.radius))
            .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: Style.lineWidth))
            .overlay(alignment: .leading) {
                if punched {
                    PunchHoles(count: 3)
                        .offset(x: -Style.punch / 2)
                }
            }
    }
}

/// Lochung am Rand einer Karte.
struct PunchHoles: View {
    var count = 3
    var spacing: CGFloat = 10

    var body: some View {
        VStack(spacing: spacing) {
            ForEach(0..<count, id: \.self) { _ in
                Circle().fill(Style.background).frame(width: Style.punch, height: Style.punch)
                    .overlay(Circle().stroke(Style.line, lineWidth: 1))
            }
        }
        .accessibilityHidden(true)
    }
}

/// Gestrichelte Linie (Abriss einer Fahrkarte), waagerecht oder senkrecht.
struct DashedRule: View {
    var vertical = false
    var color: Color = Style.line

    var body: some View {
        DashLine(vertical: vertical)
            .stroke(color, style: StrokeStyle(lineWidth: Style.lineWidth, dash: Style.dash))
            .frame(width: vertical ? Style.lineWidth : nil, height: vertical ? nil : Style.lineWidth)
            .accessibilityHidden(true)
    }
}

struct DashLine: Shape {
    var vertical = false

    func path(in rect: CGRect) -> Path {
        var path = Path()
        if vertical {
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        } else {
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        }
        return path
    }
}

extension View {
    func ticket(punched: Bool = true, padding: CGFloat = 14) -> some View {
        modifier(TicketCard(punched: punched, padding: padding))
    }

    /// Hintergrund jedes Bildschirms.
    func timecardBackground() -> some View { background(Style.background.ignoresSafeArea()) }

    /// Feine Linie unter einer Listenzeile.
    func rowRule(_ color: Color = Style.hairline) -> some View {
        overlay(alignment: .bottom) { Rectangle().fill(color).frame(height: 1).accessibilityHidden(true) }
    }
}

/// Kleine Überschrift über einem Abschnitt, in Versalien wie auf einer Fahrkarte.
struct FieldLabel: View {
    let text: String
    var color: Color = Style.mute
    init(_ text: String, color: Color = Style.mute) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text.uppercased())
            .font(Style.number(.footnote, weight: .bold))
            .tracking(1.4)
            .foregroundStyle(color)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Entwerter-Stempel: schräger Rahmen mit Text (z. B. „offen“, „bezahlt 01.12.“). Breite folgt dem Text (8 Sprachen).
struct Stamp: View {
    enum Kind { case solid, double, dashed }

    let text: String
    let color: Color
    var detail: String?
    var kind: Kind = .solid
    var tilted = true

    var body: some View {
        VStack(spacing: 0) {
            Text(text.uppercased())
                .font(Style.number(.footnote, weight: .bold))
            if let detail {
                Text(detail).font(Style.number(.footnote, weight: .regular))
            }
        }
        .lineLimit(1)
        .fixedSize()
        .foregroundStyle(color)
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .overlay(border)
        .padding(kind == .double ? 3 : 0)
        .overlay {
            if kind == .double {
                RoundedRectangle(cornerRadius: 2).stroke(color, lineWidth: 1)
            }
        }
        .rotationEffect(.degrees(tilted ? Style.stampTilt : 0))
        .padding(.vertical, 2)
    }

    @ViewBuilder private var border: some View {
        switch kind {
        case .dashed:
            RoundedRectangle(cornerRadius: 2).stroke(color, style: StrokeStyle(lineWidth: Style.lineWidth, dash: [3, 2]))
        case .solid, .double:
            RoundedRectangle(cornerRadius: 2).stroke(color, lineWidth: Style.lineWidth)
        }
    }
}

/// Großer Knopf im Stil der Zeitkarte: Block, vollflächig.
struct BlockButtonStyle: ButtonStyle {
    var fill: Color = Style.action
    var foreground: Color = .white

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Style.text(.body, weight: .semibold))
            .foregroundStyle(foreground)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: Style.buttonHeight)
            .padding(.horizontal, 12)
            .background(fill, in: RoundedRectangle(cornerRadius: Style.radius))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

extension BlockButtonStyle {
    /// Dunkler Knopf in Tinte (Hauptknopf der Entwürfe).
    static var ink: BlockButtonStyle { BlockButtonStyle(fill: Style.inkFill, foreground: Style.onInk) }
    /// Knopf in dunkler Koralle (Belegfoto, Testwoche), Schrift mit Kontrast über 4,5:1.
    static var coral: BlockButtonStyle { BlockButtonStyle(fill: Style.homeAAction, foreground: Style.onHomeAAction) }
}

/// Schraffur (schräge Linien) für Zuhause B: So unterscheiden sich die zwei Zuhause auch ohne Farbe
/// (Graustufen, Farbschwäche). Zuhause A bleibt glatt.
struct HatchShape: Shape {
    var spacing: CGFloat = 6

    func path(in rect: CGRect) -> Path {
        var path = Path()
        var x = rect.minX - rect.height
        while x < rect.maxX {
            path.move(to: CGPoint(x: x, y: rect.maxY))
            path.addLine(to: CGPoint(x: x + rect.height, y: rect.minY))
            x += spacing
        }
        return path
    }
}

/// Fläche in der Farbe eines Zuhause; Zuhause B zusätzlich schraffiert.
struct HomeFill: View {
    let role: ParentRole

    var body: some View {
        Rectangle()
            .fill(Style.home(role))
            .overlay {
                if role == .other {
                    HatchShape()
                        .stroke(Style.onHome.opacity(0.4), lineWidth: 1.5)
                        .clipped()
                }
            }
            .accessibilityHidden(true)
    }
}

/// Kleines Farbfeld für Legenden (Zuhause B schraffiert).
struct HomeSwatch: View {
    let role: ParentRole
    var size: CGFloat = 12

    var body: some View {
        HomeFill(role: role)
            .frame(width: size, height: size)
    }
}

/// Zweiter Knopf: nur Linie.
struct LineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Style.text(.body, weight: .semibold))
            .foregroundStyle(Style.ink)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: Style.buttonHeight - 2)
            .padding(.horizontal, 12)
            .background(Style.card, in: RoundedRectangle(cornerRadius: Style.radius))
            .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: Style.lineWidth))
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Zwei Knöpfe nebeneinander; passt es nicht (große Schrift, lange Wörter), untereinander.
struct ButtonPair<First: View, Second: View>: View {
    let spacing: CGFloat
    let first: First
    let second: Second

    init(spacing: CGFloat = 10, @ViewBuilder first: () -> First, @ViewBuilder second: () -> Second) {
        self.spacing = spacing
        self.first = first()
        self.second = second()
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: spacing) {
                first
                second
            }
            VStack(spacing: spacing) {
                first
                second
            }
        }
    }
}

/// Text mit einem farbig hervorgehobenen Teil, z. B. „Leo und Mia sind **bei dir.**“.
enum Highlight {
    static func text(_ full: String, highlight: String, color: Color) -> AttributedString {
        var attributed = AttributedString(full)
        if !highlight.isEmpty, let range = attributed.range(of: highlight) {
            attributed[range].foregroundColor = color
        }
        return attributed
    }
}
