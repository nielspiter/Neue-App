import SwiftUI
import UIKit

/// Farben von Briefklar: Weiß, Tinte und ein gelber Textmarker. Gelb heißt immer „bis wann“ und nichts anderes.
/// Antippbares erkennt man an Pfeil, Knopf oder Unterstreichung, nie nur an einer Farbe.
enum Palette {
    static let surface = dynamic(0xFFFFFF, 0x0E1013)
    static let ink = dynamic(0x14171C, 0xF4F5F7)
    /// Nebentext.
    static let soft = dynamic(0x5A616B, 0xA6ADB8)
    static let line = dynamic(0xE6E8EC, 0x262A31)
    /// Ringe, Kästchen: deutlicher als eine Trennlinie.
    static let ring = dynamic(0x8A919C, 0x7C8492)
    /// Ruhige Fläche: Kopfknöpfe, Suchfeld.
    static let field = dynamic(0xF3F4F6, 0x1D2026)
    /// Hauptknopf: dunkle Tinte, im dunklen Modus hell.
    static let button = dynamic(0x14171C, 0xF4F5F7)
    static let onInk = dynamic(0xFFFFFF, 0x14171C)
    /// Textmarker, hell und dunkel gleich.
    static let marker = dynamic(0xFFE94A, 0xFFE94A)
    /// Schrift auf dem Marker und auf weißem Papier.
    static let markerInk = dynamic(0x14171C, 0x14171C)

    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        func color(_ hex: UInt32) -> UIColor {
            UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                    blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        }
        let lightColor = color(light), darkColor = color(dark)
        return Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? darkColor : lightColor })
    }
}

/// Schrift von Briefklar: Overpass, nach den Buchstaben auf Straßenschildern gezeichnet und gut lesbar (freie Lizenz, liegt bei).
/// Wächst mit der Schriftgröße des iPhones.
enum PostFont {
    static let regular = "Overpass-Regular"
    static let bold = "Overpass-Bold"

    static func size(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: return 34
        case .title: return 28
        case .title2: return 22
        case .title3: return 20
        case .subheadline: return 15
        case .footnote: return 13
        case .caption: return 12
        default: return 17
        }
    }

    /// Titel in den Leisten von iOS in derselben Schrift.
    @MainActor
    static func styleBars() {
        guard let title = UIFont(name: bold, size: 17), let large = UIFont(name: bold, size: 34) else { return }
        let bar = UINavigationBar.appearance()
        bar.titleTextAttributes = [.font: UIFontMetrics(forTextStyle: .headline).scaledFont(for: title, maximumPointSize: 24)]
        bar.largeTitleTextAttributes = [.font: UIFontMetrics(forTextStyle: .largeTitle).scaledFont(for: large, maximumPointSize: 52)]
    }
}

extension Font {
    static func post(_ style: Font.TextStyle, strong: Bool = false) -> Font {
        .custom(strong ? PostFont.bold : PostFont.regular, size: PostFont.size(style), relativeTo: style)
    }

    /// Feste Größe, die schon mit der Schriftgröße des iPhones gerechnet ist.
    static func post(fixed size: CGFloat, strong: Bool = true) -> Font {
        .custom(strong ? PostFont.bold : PostFont.regular, fixedSize: size)
    }

    /// Größe aus dem Entwurf, wächst wie der angegebene Textstil mit.
    static func post(size: CGFloat, strong: Bool = false, like style: Font.TextStyle = .body) -> Font {
        .custom(strong ? PostFont.bold : PostFont.regular, size: size, relativeTo: style)
    }

    /// Wortlaut aus einem Brief: die Schrift der Ämter, damit klar ist, was nicht von Briefklar kommt.
    static func letter(size: CGFloat, like style: Font.TextStyle = .body) -> Font {
        .custom("Helvetica", size: size, relativeTo: style)
    }
}

/// Seitenmaße aus dem Entwurf.
enum Post {
    static let margin: CGFloat = 20
}

/// Trennlinie zwischen Zeilen.
struct Rule: View {
    var body: some View {
        Rectangle().fill(Palette.line).frame(height: 1).accessibilityHidden(true)
    }
}

/// Abschnitt ohne Kasten: Überschrift und Inhalt, oben eine Linie.
struct PlainSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.post(.title3, strong: true))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 20)
        .overlay(alignment: .top) { Rule() }
    }
}

extension View {
    /// Deckt den Streifen hinter Uhr und Akku, damit rollender Text dort nie durchscheint.
    func coversStatusBar() -> some View {
        safeAreaInset(edge: .top, spacing: 0) {
            Color.clear.frame(height: 0).background(Palette.surface, ignoresSafeAreaEdges: .top)
        }
    }

    /// Erklärtext in seiner eigenen Leserichtung (z. B. Arabisch von rechts nach links).
    func readingDirection(of text: String) -> some View {
        let rtl = text.isRightToLeft
        return multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .environment(\.layoutDirection, rtl ? .rightToLeft : .leftToRight)
    }
}

/// Der eine Hauptknopf je Seite: dunkle Pille, 56 Punkt hoch.
struct InkButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.post(.body, strong: true))
            .multilineTextAlignment(.center)
            // Gesperrt: helle Fläche mit dunkler Schrift, damit das Wort lesbar bleibt.
            .foregroundStyle(isEnabled ? Palette.onInk : Palette.soft)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(isEnabled ? Palette.button : Palette.line, in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Alles andere Antippbare ohne Pfeil: unterstrichener Text, mindestens 44 Punkt hoch.
struct TextLinkStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.post(.body, strong: true))
            .underline()
            .multilineTextAlignment(.leading)
            .foregroundStyle(isEnabled ? Palette.ink : Palette.soft)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

extension ButtonStyle where Self == InkButtonStyle {
    static var ink: InkButtonStyle { InkButtonStyle() }
}

extension ButtonStyle where Self == TextLinkStyle {
    static var textLink: TextLinkStyle { TextLinkStyle() }
}
