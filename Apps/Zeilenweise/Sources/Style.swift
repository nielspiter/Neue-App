import SwiftUI
import UIKit

/// Grundstil „UV-Licht“ (Runde 2, entwuerfe/abstimmung.md, Projektstandard Design 14.12.): Weiß und kühles Hellgrau,
/// weiße Karten mit feiner Linie und Radius 18, iOS-Systemschrift (SF Pro, SF Mono für die Abschrift) und als einzige
/// Akzentfarbe UV-Orchidee – das Licht der UV-Lampe, unter der Archive verblasste Tinte wieder lesbar machen.
/// Alle Farben und Schriften stehen nur hier, damit ein anderer Grundstil ein Austausch dieser Datei ist.
enum Ink {
    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }

    /// Fläche des Bildschirms (kühles Hellgrau, im Dunkeln echtes Dunkel ohne Braun).
    static let desk = dynamic(0xF6F7F9, 0x0E0F13)
    /// Karte / Blatt (weiß auf hellgrauem Grund).
    static let sheet = dynamic(0xFFFFFF, 0x17181D)
    /// Schrift.
    static let text = dynamic(0x111318, 0xF2F3F5)
    /// Zweitschrift (Kontrast ≥ 5:1 auf `desk`, Zielgruppe 45–75).
    static let muted = dynamic(0x5B6270, 0xA1A7B3)
    /// Feine Linien (Kartenrand, Trennlinien).
    static let rule = dynamic(0xE3E5EA, 0x2C2E35)
    static let hair = dynamic(0xECEDF0, 0x23252B)
    /// UV-Orchidee: Handlung, Auswahl, Markierung (Weiß darauf 6,4:1; dunkel #B444AF: Weiß darauf 4,8:1, auf Grund 4,0:1).
    static let accent = dynamic(0xA3229E, 0xB444AF)
    /// Helle Tönung der Akzentfarbe (Flächen hinter Auswahl und zweiten Knöpfen).
    static let tint = dynamic(0xFBEFFA, 0x2A1A2A)
    /// Unsicher gelesen (Bernstein nur als Status-Akzent; immer zusammen mit Punktmuster oder „?“, nie nur Farbe).
    static let unsure = dynamic(0xA15C00, 0xE8AE2E)
    /// Unlesbar (Status-Akzent; immer mit Schraffur oder Wort „unlesbar“).
    static let illegible = dynamic(0xB8321A, 0xE0614A)
    /// Übersetzung (tiefe Tönung der Akzentfarbe, gut lesbar).
    static let translation = dynamic(0x7A1F73, 0xDDA4D8)
    /// Unterlage hinter den Bildstreifen (kühles Grau, kein Papierton).
    static let strip = dynamic(0xECEEF1, 0x202228)
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}

/// Systemschrift (SF Pro) in wenigen Stufen: Lesung groß und regular, Titel semibold, Abschrift in SF Mono.
/// Alles wächst mit Dynamic Type (UIFontMetrics je Textstil).
enum Typo {
    private static func system(_ size: CGFloat, _ weight: UIFont.Weight, _ style: Font.TextStyle,
                               italic: Bool = false, mono: Bool = false) -> Font {
        var base: UIFont = mono ? UIFont.monospacedSystemFont(ofSize: size, weight: weight) : UIFont.systemFont(ofSize: size, weight: weight)
        if italic, let descriptor = base.fontDescriptor.withSymbolicTraits(.traitItalic) {
            base = UIFont(descriptor: descriptor, size: size)
        }
        let scaled = UIFontMetrics(forTextStyle: uiStyle(style)).scaledFont(for: base)
        return Font(scaled)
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

    static func sans(_ size: CGFloat, _ style: Font.TextStyle = .body) -> Font { system(size, .regular, style) }
    static func medium(_ size: CGFloat, _ style: Font.TextStyle = .body) -> Font { system(size, .medium, style) }
    /// Hervorhebung und Titel: semibold (kein schweres Bold).
    static func bold(_ size: CGFloat, _ style: Font.TextStyle = .body) -> Font { system(size, .semibold, style) }
    static func italic(_ size: CGFloat, _ style: Font.TextStyle = .body) -> Font { system(size, .regular, style, italic: true) }
    /// Marke, Reiter und Abschnitts-Köpfe: semibold in normaler Schreibung (keine Kapitälchen, keine Versalien).
    static func caps(_ size: CGFloat, _ style: Font.TextStyle = .headline) -> Font { system(size, .semibold, style) }
    /// Zahlen, Daten und die buchstabengetreue Abschrift (SF Mono).
    static func mono(_ size: CGFloat, _ style: Font.TextStyle = .body) -> Font { system(size, .regular, style, mono: true) }

    static var screenTitle: Font { bold(32, .largeTitle) }
    static var reading: Font { sans(20, .body) }
    static var body: Font { sans(18, .body) }
    /// Nebenzeilen: mindestens 15 pt (Zielgruppe 45–75, Pflicht-Verbesserung 2).
    static var small: Font { sans(15, .subheadline) }
    static var monoSmall: Font { mono(15, .subheadline) }
}

/// Formen: Karten Radius 18 mit feiner Linie, Knöpfe als Pille.
enum StyleMetrics {
    /// Platz unter dem Inhalt, damit der schwebende Knopf „Fotografieren“ nichts verdeckt.
    static let floatingClearance: CGFloat = 96
    static let cardRadius: CGFloat = 18
}

extension View {
    /// Hintergrund aller eigenen Bildschirme.
    func deskBackground() -> some View {
        background(Ink.desk.ignoresSafeArea())
    }

    /// Weiße Karte mit Radius 18 und feiner Linie, ohne Schatten.
    func sheetBox() -> some View {
        background(Ink.sheet, in: RoundedRectangle(cornerRadius: StyleMetrics.cardRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: StyleMetrics.cardRadius, style: .continuous).stroke(Ink.hair, lineWidth: 1))
    }
}

/// Kopf eines Abschnitts in normaler Schreibung, z. B. „Namen & Daten“ (grau, semibold, keine Versalien).
struct RuleLabel: View {
    let text: String
    var trailing: String? = nil
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(text).font(Typo.bold(15, .subheadline)).foregroundStyle(Ink.muted)
            Spacer()
            if let trailing { Text(trailing).font(Typo.sans(15, .subheadline)).foregroundStyle(Ink.muted) }
        }
        .accessibilityAddTraits(.isHeader)
    }
}

/// Pillen-Knopf: voll in UV-Orchidee (erste Wahl) oder hellgrau ohne Rahmen (zweite Wahl).
struct BlockButtonStyle: ButtonStyle {
    var filled = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.bold(18, .headline))
            .foregroundStyle(filled ? Color.white : Ink.text)
            .padding(.horizontal, 20)
            .frame(minHeight: 52)
            .background(filled ? Ink.accent : Ink.hair, in: Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(Capsule())
    }
}
