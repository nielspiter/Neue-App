import SwiftUI
import UIKit

/// Farben von Briefklar: Postblau nur für Antippbares, Gelb nur für die markierte Stelle im Brief, Orange nur für „dringend“.
/// Die Seite ist ein ruhiger Schreibtisch, darauf liegt weißes Papier.
enum Palette {
    static let blue = dynamic(0x1746D1, 0x9DB4FF)
    static let ink = dynamic(0x14171C, 0xF2F3F1)
    static let onInk = dynamic(0xFFFFFF, 0x14171C)
    /// Hauptknopf: dunkle Tinte, im dunklen Modus hell.
    static let button = dynamic(0x14171C, 0xF2F3F1)
    static let soft = dynamic(0x565D66, 0xA9AFB7)
    /// Punkte der Lochung.
    static let line = dynamic(0xB9BEB8, 0x565C66)
    /// Schreibtisch: Hintergrund jeder Seite.
    static let surface = dynamic(0xECEEEA, 0x121417)
    /// Papier.
    static let sheet = dynamic(0xFFFFFF, 0x262A31)
    static let urgent = dynamic(0xB23A0A, 0xFF9D66)
    /// Markierung im Text (im Foto immer hell, dort liegt sie auf Papier).
    static let markText = dynamic(0xFFE266, 0x6A5A12)
    static let markPhoto = UIColor(red: 1, green: 0.886, blue: 0.4, alpha: 1)
    static let photoInk = Color(red: 0.078, green: 0.09, blue: 0.11)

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
}

/// Lochung statt Trennlinie: hier ließe sich das Papier abreißen.
struct Perforation: View {
    var body: some View {
        DotLine()
            .stroke(Palette.line, style: StrokeStyle(lineWidth: 2.6, lineCap: .round, dash: [0.01, 9]))
            .frame(height: 3)
            .accessibilityHidden(true)
    }
}

private struct DotLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + 2, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX - 1, y: rect.midY))
        return path
    }
}

/// Abschnitt ohne Kasten: Überschrift und Inhalt, oben eine Lochung.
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
        .overlay(alignment: .top) { Perforation() }
    }
}

extension View {
    /// Deckt den Streifen hinter Uhr und Akku, damit rollender Text dort nie durchscheint.
    func coversStatusBar() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Palette.surface, ignoresSafeAreaEdges: .top)
        }
    }

    /// Formular auf dem Schreibtisch statt auf dem Grau von iOS.
    func deskBackground() -> some View {
        scrollContentBackground(.hidden).background(Palette.surface.ignoresSafeArea())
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
            .background(isEnabled ? Palette.button : Palette.line.opacity(0.35), in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Alles andere Antippbare: blauer Text ohne Fläche, mindestens 44 Punkt hoch.
struct TextLinkStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.post(.body, strong: true))
            .multilineTextAlignment(.leading)
            .foregroundStyle(isEnabled ? Palette.blue : Palette.soft)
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
