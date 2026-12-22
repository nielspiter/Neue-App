import SwiftUI
import UIKit

/// Farblose Bedienung: Weiß, ein helles Grau, Tinte. Farbe kommt nur aus den Paletten.
enum Ink {
    static let ground = dynamic(0xFFFFFF, 0x101013)
    static let second = dynamic(0xF4F5F7, 0x1D1D21)
    static let text = dynamic(0x16161A, 0xF2F2F4)
    static let onText = dynamic(0xFFFFFF, 0x16161A)
    static let quiet = dynamic(0x5B6070, 0xA9ADB9)
    static let line = dynamic(0xE3E5E9, 0x34343A)

    static let margin: CGFloat = 20
    static let gap: CGFloat = 32

    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? color(dark) : color(light) })
    }

    private static func color(_ hex: UInt32) -> UIColor {
        let red = CGFloat((hex >> 16) & 0xFF) / 255
        let green = CGFloat((hex >> 8) & 0xFF) / 255
        let blue = CGFloat(hex & 0xFF) / 255
        return UIColor(red: red, green: green, blue: blue, alpha: 1)
    }
}

/// Feste Schriftgröße aus dem Entwurf, die mit der Schriftgröße des iPhones mitwächst.
private struct ScaledText: ViewModifier {
    @ScaledMetric private var size: CGFloat
    let weight: Font.Weight
    let tracking: CGFloat

    init(size: CGFloat, weight: Font.Weight, tracking: CGFloat, style: Font.TextStyle) {
        _size = ScaledMetric(wrappedValue: size, relativeTo: style)
        self.weight = weight
        self.tracking = tracking
    }

    func body(content: Content) -> some View {
        content.font(.system(size: size, weight: weight)).tracking(tracking)
    }
}

extension View {
    /// Name des Farbtyps (38 bis 40).
    func heroText(_ size: CGFloat = 38) -> some View {
        modifier(ScaledText(size: size, weight: .semibold, tracking: -0.5, style: .largeTitle))
            .foregroundStyle(Ink.text)
            .minimumScaleFactor(0.55)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .accessibilityAddTraits(.isHeader)
    }

    /// Überschrift eines Abschnitts.
    func sectionText() -> some View {
        modifier(ScaledText(size: 20, weight: .semibold, tracking: -0.2, style: .title3))
            .foregroundStyle(Ink.text)
            .accessibilityAddTraits(.isHeader)
    }

    func bodyText(_ color: Color = Ink.text, weight: Font.Weight = .regular) -> some View {
        modifier(ScaledText(size: 16, weight: weight, tracking: 0, style: .body)).foregroundStyle(color)
    }

    /// Nebenzeile 15 pt.
    func quietText(_ size: CGFloat = 15) -> some View {
        modifier(ScaledText(size: size, weight: .regular, tracking: 0, style: .subheadline)).foregroundStyle(Ink.quiet)
    }

    /// Text-Knopf ohne Fläche, gut antippbar.
    func linkText() -> some View {
        modifier(ScaledText(size: 16, weight: .medium, tracking: 0, style: .body))
            .foregroundStyle(Ink.text)
            .underline(true, color: Ink.line)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }

    func inkGround() -> some View { background(Ink.ground.ignoresSafeArea()) }
}

/// Der eine Hauptknopf eines Bildschirms.
struct InkButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(Ink.onText)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(Ink.text.opacity(isEnabled ? 1 : 0.35), in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Zweiter Weg: graue Fläche, gleiche Form.
struct QuietButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .foregroundStyle(Ink.text)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Ink.second, in: Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Unten festgehaltener Knopf auf dem Grund der Seite; der Inhalt scrollt darunter weg und wird nicht verdeckt.
struct BottomBar<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 8, content: content)
            .padding(.horizontal, Ink.margin)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
            .background(Ink.ground.ignoresSafeArea())
            .overlay(alignment: .top) { Rectangle().fill(Ink.line).frame(height: 0.5) }
    }
}
