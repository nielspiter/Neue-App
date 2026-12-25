import SwiftUI
import UIKit
import PhotoCore

/// Grundstil von Valtago: ruhiger, kühler Grund, darauf die Karten als das Bunteste im Bild. Systemschrift, große Zahlen und Messwerte breit,
/// fast schwarze Knöpfe, ein Blau nur für Auswahl, Links und die Verlaufslinie. Keine Farbverläufe auf Flächen.
/// Alle Farben, Schriften und Maße stehen nur hier und in `AppRecipe.theme`.
enum KWStyle {
    // MARK: Farben (hell / dunkel)

    /// Bildschirmgrund.
    static let bg = dynamic(0xF7F9FC, 0x0B0B0F)
    /// Karten-Flächen und Listen.
    static let card = dynamic(0xFFFFFF, 0x16171C)
    /// Schrift und Hauptknöpfe.
    static let fg = dynamic(0x14181F, 0xF2F3F5)
    /// Schrift auf `fg`.
    static let onFg = dynamic(0xFFFFFF, 0x14181F)
    /// Nebentext: Quelle, Abrufzeit, Kleinschrift.
    static let mute = dynamic(0x5B6673, 0x9CA3AF)
    /// Trennlinien.
    static let line = dynamic(0xECEDF0, 0x2A2C33)
    /// Akzent: Auswahl, Links, Verlaufslinie.
    static let ac = dynamic(0x4B5BE0, 0x8F98FF)
    /// Helle Tönung des Akzents (gewählte Zeilen).
    static let acTint = dynamic(0xEEF0FF, 0x1A1D3A)
    /// Zuwachs (nur die Zahl); Verluste bleiben grau.
    static let gain = dynamic(0x0B7A3B, 0x3CCB7F)
    /// Schrift auf `ac`.
    static let onAc = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Lieblingskarte und „Grading lohnt sich“.
    static let gold = dynamic(0x9A6B00, 0xF5C431)
    /// Hinweise, die man lesen sollte.
    static let warn = dynamic(0x9A6400, 0xF2C14E)
    /// Leere Teile von Balken und Umschaltern.
    static let track = dynamic(0xE6EAF0, 0x2A2C33)
    /// Neutrale Fläche für Bilder ohne Foto.
    static let soft = dynamic(0xEEF1F5, 0x23252C)
    /// Linie der Ordnertaschen.
    static let pocket = dynamic(0xDDE3EA, 0x343843)
    /// Teilstriche der Lineale und die Winkel leerer Taschen.
    static let tick = dynamic(0xB4BECA, 0x4A5060)
    /// Gesperrter Knopf: deutlich blasser, die Schrift bleibt lesbar.
    static let off = dynamic(0xDDE3EA, 0x2A2C33)
    static let onOff = dynamic(0x4A5360, 0xB4BAC4)
    /// Achsentext im Diagramm.
    static let axis = dynamic(0x5B6673, 0x9CA3AF)

    // MARK: Maße

    static let radius: CGFloat = 20
    static let hairline: CGFloat = 1

    // MARK: Schriften (Systemschrift SF Pro, Zahlen SF Pro Expanded)

    /// Titel: halbfett. Ab 36 pt eine große Zahl.
    static func head(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        if size >= 36 { return number(size, relativeTo: style) }
        return .system(size: scaled(size, style), weight: .semibold)
    }

    /// Große Wertzahl. Sie ist schon groß und wächst darum nur um höchstens 30 %.
    static func number(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        Font.system(size: min(scaled(size, style), size * 1.3), weight: .semibold).width(.expanded).monospacedDigit()
    }

    /// Messwerte und Noten: dieselbe breite Ziffernform wie der Preis.
    static func figure(_ size: CGFloat, relativeTo style: Font.TextStyle) -> Font {
        Font.system(size: scaled(size, style), weight: .semibold).width(.expanded).monospacedDigit()
    }

    /// Preise in Listen und Zeilen.
    static func price(_ size: CGFloat, relativeTo style: Font.TextStyle = .subheadline) -> Font {
        Font.system(size: scaled(size, style), weight: .semibold).monospacedDigit()
    }

    static func body(_ size: CGFloat, weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        .system(size: scaled(size, style), weight: weight == .bold ? .semibold : weight)
    }

    /// Wächst mit der eingestellten Schriftgröße (wie `relativeTo` bei eigenen Schriften).
    static func scaled(_ size: CGFloat, _ style: Font.TextStyle) -> CGFloat {
        UIFontMetrics(forTextStyle: uiTextStyle(style)).scaledValue(for: size)
    }

    static func uiTextStyle(_ style: Font.TextStyle) -> UIFont.TextStyle {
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

    // MARK: Hilfen

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            uiColor(traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    static func uiColor(_ hex: UInt32) -> UIColor {
        UIColor(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }

    /// Sprach-Kürzel für das Etikett („Deutsch“ → „DE“). Leer, wenn keine Sprache bekannt ist.
    static func languageCode(_ language: String) -> String {
        let text = language.trimmingCharacters(in: .whitespaces).lowercased()
        guard !text.isEmpty else { return "" }
        let table: [(String, String)] = [
            ("deutsch", "DE"), ("german", "DE"), ("allemand", "DE"), ("alemán", "DE"), ("tedesco", "DE"), ("niemiecki", "DE"),
            ("englisch", "EN"), ("english", "EN"), ("anglais", "EN"), ("inglés", "EN"), ("inglese", "EN"), ("inglês", "EN"), ("angielski", "EN"),
            ("franz", "FR"), ("french", "FR"), ("fran", "FR"),
            ("japan", "JP"), ("japon", "JP"), ("giappon", "JP"), ("japo", "JP"),
            ("ital", "IT"), ("spani", "ES"), ("spanish", "ES"), ("espa", "ES"), ("portu", "PT"),
            ("nieder", "NL"), ("dutch", "NL"), ("neerl", "NL"), ("pol", "PL"),
            ("korea", "KO"), ("corea", "KO"), ("chin", "ZH"), ("cinese", "ZH")
        ]
        if let hit = table.first(where: { text.hasPrefix($0.0) || text.contains($0.0) }) { return hit.1 }
        if text.count == 2 { return text.uppercased() }
        return String(text.prefix(2)).uppercased()
    }
}

// MARK: - Grund, Etikett, Abschnittstitel

extension View {
    /// Bildschirmgrund.
    func kwScreen() -> some View {
        background(KWStyle.bg.ignoresSafeArea())
    }

    /// Für Bildschirme ohne Titelleiste: Beim Rollen verschwindet der Inhalt unter der Uhr, statt sich mit ihr zu mischen.
    func kwClockStrip() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(KWStyle.bg, ignoresSafeAreaEdges: .top)
        }
    }

    /// Weiße Fläche mit feiner Linie, ohne Schatten.
    func kwCard() -> some View {
        let shape = RoundedRectangle(cornerRadius: KWStyle.radius, style: .continuous)
        return background(KWStyle.card, in: shape)
            .overlay { shape.strokeBorder(KWStyle.line, lineWidth: KWStyle.hairline) }
    }
}

/// Inhalt auf weißer Fläche.
struct KWPanel<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .kwCard()
    }
}

/// Abschnittstitel.
struct KWSectionTitle: View {
    let text: String
    var trailing: String?

    init(_ text: String, trailing: String? = nil) {
        self.text = text
        self.trailing = trailing
    }

    var body: some View {
        VStack(spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(text)
                    .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                    .foregroundStyle(KWStyle.fg)
                Spacer(minLength: 8)
                if let trailing {
                    Text(trailing)
                        .font(KWStyle.body(13, relativeTo: .footnote))
                        .foregroundStyle(KWStyle.mute)
                        .multilineTextAlignment(.trailing)
                }
            }
        }
        .padding(.top, 12)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Feine Trennlinie.
struct KWHairline: View {
    var body: some View {
        Rectangle()
            .fill(KWStyle.line)
            .frame(height: KWStyle.hairline)
            .accessibilityHidden(true)
    }
}

// MARK: - Knöpfe

/// Hauptknopf: fast schwarze Pille.
struct KWFilledButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(KWStyle.body(16, weight: .bold, relativeTo: .headline))
            .foregroundStyle(isEnabled ? KWStyle.onFg : KWStyle.onOff)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(isEnabled ? KWStyle.fg : KWStyle.off, in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Zweiter Knopf: weiße Pille mit feiner Linie.
struct KWOutlineButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let shape = Capsule()
        return configuration.label
            .font(KWStyle.body(16, weight: .semibold, relativeTo: .headline))
            .foregroundStyle(isEnabled ? KWStyle.fg : KWStyle.onOff)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(KWStyle.card, in: shape)
            .overlay { shape.strokeBorder(KWStyle.line, lineWidth: KWStyle.hairline) }
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

extension ButtonStyle where Self == KWFilledButtonStyle {
    static var kwFilled: KWFilledButtonStyle { KWFilledButtonStyle() }
}

extension ButtonStyle where Self == KWOutlineButtonStyle {
    static var kwOutline: KWOutlineButtonStyle { KWOutlineButtonStyle() }
}

/// Zwei Knöpfe nebeneinander; bei großer Schrift rutschen sie untereinander.
struct KWButtonPair<First: View, Second: View>: View {
    var spacing: CGFloat = 10
    @ViewBuilder var first: First
    @ViewBuilder var second: Second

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
