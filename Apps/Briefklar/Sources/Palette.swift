import SwiftUI
import UIKit

/// Farben von Briefklar: Postblau nur für Antippbares, Gelb nur für die markierte Stelle im Brief, Orange nur für „dringend“.
enum Palette {
    static let blue = dynamic(0x1746D1, 0x8AA6FF)
    static let onBlue = dynamic(0xFFFFFF, 0x0B0B0F)
    static let ink = dynamic(0x111418, 0xF4F5F7)
    static let onInk = dynamic(0xFFFFFF, 0x10131A)
    /// Hauptknopf: dunkle Tinte, im dunklen Modus hell.
    static let button = dynamic(0x10131A, 0xF4F5F7)
    static let soft = dynamic(0x5C6470, 0xA9AFBA)
    static let line = dynamic(0xE6E8EE, 0x2C2E36)
    static let surface = dynamic(0xFFFFFF, 0x16171C)
    static let urgent = dynamic(0xC2410C, 0xFF9A62)
    /// Markierung im Text (im Foto immer hell, dort liegt sie auf Papier).
    static let markText = dynamic(0xFFE58A, 0x5E4E12)
    static let markPhoto = UIColor(red: 1, green: 0.898, blue: 0.541, alpha: 1)
    static let photoInk = Color(red: 0.067, green: 0.078, blue: 0.094)

    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        func color(_ hex: UInt32) -> UIColor {
            UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                    blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        }
        let lightColor = color(light), darkColor = color(dark)
        return Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? darkColor : lightColor })
    }
}

/// Dünne Trennlinie.
struct Hairline: View {
    var body: some View {
        Rectangle().fill(Palette.line).frame(height: 1).accessibilityHidden(true)
    }
}

/// Abschnitt ohne Kasten: Überschrift und Inhalt, oben eine feine Linie.
struct PlainSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.title3.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 20)
        .overlay(alignment: .top) { Hairline() }
    }
}

extension View {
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
            .font(.headline)
            .multilineTextAlignment(.center)
            .foregroundStyle(Palette.onInk)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Palette.button.opacity(isEnabled ? 1 : 0.35), in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Alles andere Antippbare: blauer Text ohne Fläche, mindestens 44 Punkt hoch.
struct TextLinkStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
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
