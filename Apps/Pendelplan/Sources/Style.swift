import SwiftUI
import UIKit
import PhotoCore

/// Gestaltung „Leicht Duo“ (Projektstandard Design, Entwurf `entwuerfe/v2`, Stil L1; löst „Zeitkarte“ ab).
/// Alle Farben, Schriften, Ecken, Linien und Maße stehen nur hier; ein Stilwechsel ändert nur diese Datei.
/// Zwei gleichwertige Farben für die zwei Zuhause: `homeA` = bei mir, `homeB` = beim anderen Elternteil.
enum Style {
    // MARK: Farben (hell / dunkel)
    // Projektstandard Design (koordination/DESIGN_STANDARD.md): kühles Hellgrau als Grund, weiße Karten, feine Linien,
    // Systemschrift, schwarzer Pillen-Hauptknopf. Markenzeichen: zwei gleichwertige Zuhause-Farben nur in Leiste,
    // Kalender und Waage (Aprikose = bei mir, Iris = beim anderen Elternteil). Entwurf: entwuerfe/v2 (Stil L1).

    static let background = dynamic(light: 0xF6F7F9, dark: 0x0E0F13)
    static let ink = dynamic(light: 0x111318, dark: 0xF2F3F5)
    static let mute = dynamic(light: 0x6B7280, dark: 0x9CA3AF)
    static let card = dynamic(light: 0xFFFFFF, dark: 0x1A1B21)
    /// Feine Linie um Karten und Felder.
    static let line = dynamic(light: 0xE4E6EA, dark: 0x2C2E36)
    /// Feine Trennlinie zwischen Listenzeilen.
    static let hairline = dynamic(light: 0xECEDF0, dark: 0x26282F)
    /// Zuhause A („bei mir“): Aprikose. Für Flächen (Leiste, Waage, Kalender); als Schrift `homeAText`.
    static let homeA = dynamic(light: 0xF47B3B, dark: 0xFF9A63)
    /// Aprikose als Schrift: Kontrast 5,8:1 auf Weiß, 5,0:1 auf der Tönung (dunkel 8,2:1).
    static let homeAText = dynamic(light: 0xA8481A, dark: 0xFFB287)
    /// Aprikose als Knopffläche mit `onHomeAAction` (weiße Schrift 4,9:1).
    static let homeAAction = dynamic(light: 0xB4501C, dark: 0xFF9A63)
    static let onHomeAAction = dynamic(light: 0xFFFFFF, dark: 0x0E0F13)
    /// Zuhause B („beim anderen Elternteil“): Iris-Blau, als Schrift 5,0:1 auf Weiß.
    static let homeB = dynamic(light: 0x4F6BED, dark: 0x8C9DFF)
    /// Zarte Flächen in den Zuhause-Farben (Kalendertage, Markierungen im Brief, Hinweise).
    static let homeATint = dynamic(light: 0xFDEBDF, dark: 0x3A2518)
    static let homeBTint = dynamic(light: 0xE8ECFD, dark: 0x1E2448)
    /// Schrift auf den Zuhause-Farben.
    static let onHome = dynamic(light: 0xFFFFFF, dark: 0x0E0F13)
    /// Farbe für Auswahl, Links und kleine Knöpfe (Iris, Kontrast über 4,5:1).
    static let action = dynamic(light: 0x3B55D6, dark: 0x8C9DFF)
    /// Schrift auf gesperrten Knöpfen: auf `line` in Hell 4,9:1, in Dunkel 6,1:1.
    static let disabledText = dynamic(light: 0x5B6270, dark: 0xA9AFBA)
    /// Hauptknopf: Schwarz (hell) bzw. Weiß (dunkel), wie bei Cal AI.
    static let inkFill = ink
    static let onInk = dynamic(light: 0xFFFFFF, dark: 0x0E0F13)
    static let warning = dynamic(light: 0xA34100, dark: 0xFFB07A)
    /// Unsicher gelesene Angaben (Foto-Auswertung): Rot mit Kontrast über 4,5:1 auf Weiß.
    static let uncertain = dynamic(light: 0xC42B2B, dark: 0xFF8A80)

    /// Schrift auf der Zuhause-Farbe: auf Aprikose dunkel (6,9:1, Weiß hätte nur 2,7:1), auf Iris wie `onHome`.
    static func onHome(_ role: ParentRole) -> Color { role == .me ? dynamic(light: 0x111318, dark: 0x0E0F13) : onHome }

    static func home(_ role: ParentRole) -> Color { role == .me ? homeA : homeB }
    /// Zuhause-Farbe als Schrift (Kontrast mindestens 4,5:1).
    static func homeText(_ role: ParentRole) -> Color { role == .me ? homeAText : action }
    static func homeTint(_ role: ParentRole) -> Color { role == .me ? homeATint : homeBTint }

    // MARK: Formen und Maße

    /// Ecken von Karten und Knöpfen (Standard 16–24).
    static let radius: CGFloat = 18
    static let lineWidth: CGFloat = 1
    /// Seitenrand der Bildschirme.
    static let gutter: CGFloat = 20
    /// Mindestgröße jeder Tippfläche.
    static let tap: CGFloat = 44
    /// Höhe der großen Pillen-Knöpfe.
    static let buttonHeight: CGFloat = 54
    /// Zeitband auf „Heute“: das größte Element der Seite.
    static let bandHeight: CGFloat = 56
    /// Mini-Band im Plan-Assistenten (mindestens 12 pt hoch).
    static let miniBandHeight: CGFloat = 14

    // MARK: Schriften: iOS-Systemschrift (SF Pro), Zahlen SF Pro Rounded mit gleich breiten Ziffern.
    // Alle Größen wachsen mit der Textgröße des iPhones.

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

    /// Bildunterschriften werden zu „footnote“ (13 pt).
    private static func minStyle(_ style: Font.TextStyle) -> Font.TextStyle {
        style == .caption || style == .caption2 ? .footnote : style
    }

    /// Überschrift: SF Pro Semibold.
    static func head(_ style: Font.TextStyle) -> Font {
        .system(minStyle(style), design: .default, weight: .semibold)
    }

    static func head(size: CGFloat, relativeTo style: Font.TextStyle) -> Font {
        .system(size: size, weight: .semibold, design: .default)
    }

    /// Lesetext: SF Pro.
    static func text(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        .system(minStyle(style), design: .default, weight: weight)
    }

    /// Zahlen, Uhrzeiten, Beträge: SF Pro Rounded, gleich breite Ziffern. Kräftig wird höchstens Semibold.
    static func number(_ style: Font.TextStyle, weight: Font.Weight = .semibold) -> Font {
        .system(minStyle(style), design: .rounded, weight: soften(weight)).monospacedDigit()
    }

    static func number(size: CGFloat, relativeTo style: Font.TextStyle, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: soften(weight), design: .rounded).monospacedDigit()
    }

    private static func soften(_ weight: Font.Weight) -> Font.Weight {
        weight == .bold || weight == .heavy || weight == .black ? .semibold : weight
    }

    /// Große Zeile auf „Heute“.
    static let hero = Font.system(.largeTitle, design: .default, weight: .semibold)
    /// Sehr große Zahl (Saldo, Übergabe-Tag): leicht, wie bei Cal AI.
    static func bigNumber(_ size: CGFloat = 48) -> Font {
        .system(size: size, weight: .light, design: .rounded).monospacedDigit()
    }

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }
}

/// Karte im Projektstandard: weiße Fläche, Radius 18, feine Linie, sehr leichter Schatten.
struct TicketCard: ViewModifier {
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Style.card, in: RoundedRectangle(cornerRadius: Style.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Style.radius, style: .continuous).stroke(Style.line, lineWidth: Style.lineWidth))
            .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 4)
    }
}

/// Feine Trennlinie (früher gestrichelter Abriss), waagerecht oder senkrecht.
struct DashedRule: View {
    var vertical = false
    var color: Color = Style.hairline

    var body: some View {
        Rectangle()
            .fill(color)
            .frame(width: vertical ? 1 : nil, height: vertical ? nil : 1)
            .accessibilityHidden(true)
    }
}

extension View {
    func ticket(padding: CGFloat = 16) -> some View {
        modifier(TicketCard(padding: padding))
    }

    /// Hintergrund jedes Bildschirms.
    func timecardBackground() -> some View { background(Style.background.ignoresSafeArea()) }

    /// Feine Linie unter einer Listenzeile.
    func rowRule(_ color: Color = Style.hairline) -> some View {
        overlay(alignment: .bottom) { Rectangle().fill(color).frame(height: 1).accessibilityHidden(true) }
    }
}

/// Kleine Überschrift über einem Abschnitt: grau, Semibold, normale Schreibung (keine Versalien).
struct FieldLabel: View {
    let text: String
    var color: Color = Style.mute
    init(_ text: String, color: Color = Style.mute) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text)
            .font(Style.text(.footnote, weight: .semibold))
            .foregroundStyle(color)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Schildchen: Kapsel mit neutralem Grund, Schrift in der übergebenen Farbe. Breite folgt dem Text (8 Sprachen).
struct Stamp: View {
    let text: String
    let color: Color
    var detail: String?

    var body: some View {
        HStack(spacing: 6) {
            Text(text).font(Style.text(.footnote, weight: .semibold))
            if let detail {
                Text(detail).font(Style.number(.footnote, weight: .regular)).foregroundStyle(Style.mute)
            }
        }
        .lineLimit(1)
        .fixedSize()
        .foregroundStyle(color)
        .padding(.horizontal, 10)
        .frame(minHeight: 26)
        .background(Style.hairline, in: Capsule())
    }
}

/// Großer Pillen-Knopf (Hauptknopf). Gesperrt: helle Fläche mit dunkler Schrift statt durchscheinend, bleibt lesbar.
struct BlockButtonStyle: ButtonStyle {
    var fill: Color = Style.inkFill
    var foreground: Color = Style.onInk

    func makeBody(configuration: Configuration) -> some View {
        Face(configuration: configuration, fill: fill, foreground: foreground)
    }

    private struct Face: View {
        @Environment(\.isEnabled) private var isEnabled
        let configuration: ButtonStyle.Configuration
        let fill: Color
        let foreground: Color

        var body: some View {
            configuration.label
                .font(Style.text(.body, weight: .semibold))
                .foregroundStyle(isEnabled ? foreground : Style.disabledText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: Style.buttonHeight)
                .background(isEnabled ? fill : Style.line, in: RoundedRectangle(cornerRadius: Style.buttonHeight / 2, style: .continuous))
                .opacity(configuration.isPressed ? 0.8 : 1)
        }
    }
}

extension BlockButtonStyle {
    /// Schwarzer Hauptknopf (Standard).
    static var ink: BlockButtonStyle { BlockButtonStyle(fill: Style.inkFill, foreground: Style.onInk) }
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

/// Zweiter Knopf: weiße Pille mit feiner Linie.
struct LineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Style.text(.body, weight: .semibold))
            .foregroundStyle(Style.ink)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: Style.buttonHeight - 4)
            .padding(.horizontal, 12)
            .background(Style.card, in: Capsule())
            .overlay(Capsule().stroke(Style.line, lineWidth: Style.lineWidth))
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Zwei Knöpfe nebeneinander, bei großer Schrift untereinander. Bewusst ohne `ViewThatFits`: Im unteren Randbereich
/// schaukelte sich die Anordnung auf und der Bildschirm blieb leer (Bildschirmfoto-Lauf 50283912379).
struct ButtonPair<First: View, Second: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let spacing: CGFloat
    let first: First
    let second: Second

    init(spacing: CGFloat = 10, @ViewBuilder first: () -> First, @ViewBuilder second: () -> Second) {
        self.spacing = spacing
        self.first = first()
        self.second = second()
    }

    var body: some View {
        let layout = typeSize >= .xxxLarge ? AnyLayout(VStackLayout(spacing: spacing)) : AnyLayout(HStackLayout(spacing: spacing))
        layout {
            first
            second
        }
    }
}

/// Knopfbereich am unteren Rand eines Bildschirms, 12 pt über der Menüleiste.
struct BottomBar<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 8) { content }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.horizontal, Style.gutter)
            .padding(.top, 10)
            .padding(.bottom, 12)
            .background(Style.background)
    }
}

extension View {
    /// Deckt die Statusleiste ab, damit beim Scrollen nichts unter der Uhr steht.
    func statusBarCover() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Style.background, ignoresSafeAreaEdges: .top)
        }
    }

    /// Eingabefeld mit feinem Rahmen.
    func fieldFrame() -> some View {
        font(Style.text(.body))
            .padding(12)
            .background(Style.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Style.line, lineWidth: 1))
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
