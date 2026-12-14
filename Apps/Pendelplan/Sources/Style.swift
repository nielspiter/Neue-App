import SwiftUI
import UIKit
import PhotoCore

/// Gestaltung „Zeitkarte“ (Entwurf `entwuerfe/stile.json`, Stil S1): Pendler-Monatskarte mit Lochrand und
/// Entwerter-Stempel. Alle Farben, Schriften, Ecken und Linien stehen nur hier; ein Stilwechsel ändert nur diese Datei.
/// Zwei gleichwertige Farben für die zwei Zuhause: `homeA` = bei mir, `homeB` = beim anderen Elternteil.
enum Style {
    // MARK: Farben (hell / dunkel)

    static let background = dynamic(light: 0xEDEFF5, dark: 0x10121A)
    static let ink = dynamic(light: 0x121521, dark: 0xEDEFF5)
    static let mute = dynamic(light: 0x545B70, dark: 0xA9AFC2)
    static let card = dynamic(light: 0xFFFFFF, dark: 0x1A1D28)
    static let line = dynamic(light: 0x121521, dark: 0x9AA0B4)
    /// Zuhause A („bei mir“): Koralle.
    static let homeA = dynamic(light: 0xF2512D, dark: 0xFF6B4A)
    /// Zuhause B („beim anderen Elternteil“): Kobalt.
    static let homeB = dynamic(light: 0x2F45C9, dark: 0x7B8CFF)
    /// Schrift auf den Zuhause-Farben.
    static let onHome = dynamic(light: 0xFFFFFF, dark: 0x10121A)
    /// Akzent für Knöpfe (Kobalt, Kontrast zu Weiß über 4,5:1).
    static let action = Color(hex: 0x2F45C9)
    static let warning = dynamic(light: 0xA34100, dark: 0xFFB07A)

    static func home(_ role: ParentRole) -> Color { role == .me ? homeA : homeB }

    // MARK: Formen

    static let radius: CGFloat = 3
    static let lineWidth: CGFloat = 1.5
    /// Durchmesser der Lochung am Rand einer Karte.
    static let punch: CGFloat = 9

    // MARK: Schriften (Systemschriften, die den Entwurfs-Schriften am nächsten kommen:
    // Alata → Standard schwer, Mukta → Standard, Anonymous Pro → Monospace)

    static func head(_ style: Font.TextStyle) -> Font { .system(style, design: .default, weight: .heavy) }
    static func text(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font { .system(style, design: .default, weight: weight) }
    static func number(_ style: Font.TextStyle, weight: Font.Weight = .bold) -> Font { .system(style, design: .monospaced, weight: weight) }
    /// Sehr große Zeile auf „Heute“ (wächst mit der Textgröße).
    static let hero = Font.system(.largeTitle, design: .default, weight: .heavy)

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

    func body(content: Content) -> some View {
        content
            .padding(14)
            .padding(.leading, punched ? 8 : 0)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Style.card, in: RoundedRectangle(cornerRadius: Style.radius))
            .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: Style.lineWidth))
            .overlay(alignment: .leading) {
                if punched {
                    VStack(spacing: 10) {
                        ForEach(0..<3, id: \.self) { _ in
                            Circle().fill(Style.background).frame(width: Style.punch, height: Style.punch)
                                .overlay(Circle().stroke(Style.line, lineWidth: 1))
                        }
                    }
                    .offset(x: -Style.punch / 2)
                    .accessibilityHidden(true)
                }
            }
    }
}

extension View {
    func ticket(punched: Bool = true) -> some View { modifier(TicketCard(punched: punched)) }

    /// Hintergrund jedes Bildschirms.
    func timecardBackground() -> some View { background(Style.background.ignoresSafeArea()) }
}

/// Kleine Überschrift über einem Abschnitt, in Versalien wie auf einer Fahrkarte.
struct FieldLabel: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text.uppercased())
            .font(Style.text(.caption, weight: .semibold))
            .tracking(1.2)
            .foregroundStyle(Style.mute)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Entwerter-Stempel: schräger Rahmen mit Text (z. B. „offen“, „bezahlt“).
struct Stamp: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text.uppercased())
            .font(Style.number(.caption, weight: .bold))
            .foregroundStyle(color)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .overlay(RoundedRectangle(cornerRadius: 2).stroke(color, style: StrokeStyle(lineWidth: 1.5, dash: [3, 1.5])))
            .rotationEffect(.degrees(-4))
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
            .frame(maxWidth: .infinity, minHeight: 50)
            .padding(.horizontal, 12)
            .background(fill, in: RoundedRectangle(cornerRadius: Style.radius))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Zweiter Knopf: nur Linie.
struct LineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Style.text(.body, weight: .semibold))
            .foregroundStyle(Style.ink)
            .frame(maxWidth: .infinity, minHeight: 48)
            .padding(.horizontal, 12)
            .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: Style.lineWidth))
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}
