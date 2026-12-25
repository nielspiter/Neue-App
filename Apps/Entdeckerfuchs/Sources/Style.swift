import Combine
import SwiftUI
import UIKit

/// Farben und Formen der App: weißer Grund, eine Aktionsfarbe, Himmelblau nur für Sprechblasen.
extension Color {
    static let foxOrange = Color(uiColor: UIColor(red: 0xD9 / 255, green: 0x48 / 255, blue: 0x0F / 255, alpha: 1))
    static let foxInk = adaptive(light: 0x1B1F3B, dark: 0xF4F5FA)
    static let foxQuiet = adaptive(light: 0x565C73, dark: 0xB4B8C8)
    static let foxPaper = adaptive(light: 0xFFFFFF, dark: 0x101218)
    static let foxSky = adaptive(light: 0xE6F4FF, dark: 0x1B3247)
    static let foxLine = adaptive(light: 0xC9D3E0, dark: 0x3C4356)
    static let foxDisabled = adaptive(light: 0xE6E9EF, dark: 0x2A2E3A)
    static let foxDisabledText = adaptive(light: 0x6B7280, dark: 0x9AA1B2)
    static let foxWarnFill = Color(uiColor: UIColor(red: 1, green: 0xF0 / 255, blue: 0xC2 / 255, alpha: 1))
    static let foxWarnText = Color(uiColor: UIColor(red: 0x5C / 255, green: 0x3B / 255, blue: 0, alpha: 1))
    /// Aktionsfarbe als Schrift oder Zeichen: im Dunkeln etwas heller, damit sie lesbar bleibt.
    static let foxAccentText = adaptive(light: 0xC23F0B, dark: 0xFF8A57)

    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(rgb: dark) : UIColor(rgb: light) })
    }
}

extension UIColor {
    convenience init(rgb: UInt32) {
        self.init(red: CGFloat((rgb >> 16) & 0xFF) / 255, green: CGFloat((rgb >> 8) & 0xFF) / 255, blue: CGFloat(rgb & 0xFF) / 255, alpha: 1)
    }
}

extension Font {
    /// SF Rounded, wächst mit der Schriftgröße des iPhones.
    static func fox(_ style: Font.TextStyle, _ weight: Font.Weight = .regular) -> Font {
        .system(style, design: .rounded, weight: weight)
    }
}

/// Der eine Hauptknopf je Bildschirm: flach, orange, weiße Schrift.
struct FoxButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    var height: CGFloat = 64

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.fox(.title3, .bold))
            .multilineTextAlignment(.center)
            .foregroundStyle(isEnabled ? Color.white : Color.foxDisabledText)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(isEnabled ? Color.foxOrange : Color.foxDisabled, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

/// Zweiter Knopf: helles Blau, dunkle Schrift.
struct SkyButtonStyle: ButtonStyle {
    var height: CGFloat = 56

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.fox(.headline, .bold))
            .multilineTextAlignment(.center)
            .foregroundStyle(Color.foxInk)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(Color.foxSky, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

/// Unauffälliger Textknopf mit voller Tippfläche.
struct QuietButtonStyle: ButtonStyle {
    /// Auf der Wiese in voller Schriftfarbe, sonst wäre der Kontrast zu schwach.
    var onScene = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.fox(.body, .semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(onScene ? Color.foxInk : Color.foxQuiet)
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
            .opacity(!isEnabled ? 0.45 : configuration.isPressed ? 0.6 : 1)
    }
}

/// Runder Schließen-Knopf (44 Punkt).
struct CloseButton: View {
    var onPhoto = false
    /// Auf einem gemalten Bild: heller Kreis statt Himmelblau auf Himmelblau.
    var onScene = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(onPhoto ? Color.white : Color.foxInk)
                .frame(width: 44, height: 44)
                .background(onPhoto ? Color.black.opacity(0.45) : onScene ? Color.foxPaper : Color.foxSky, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
    }
}

extension View {
    func foxBackground() -> some View { background(Color.foxPaper.ignoresSafeArea()) }

    /// Farbe hinter der Uhr, damit beim Blättern kein Text darunter durchläuft.
    func topBar(_ color: Color) -> some View {
        overlay(alignment: .top) { Color.clear.frame(height: 1).background(color, ignoresSafeAreaEdges: .top) }
    }

    /// Hält das Datum aktuell: um Mitternacht und wenn die App wieder nach vorn kommt.
    func followsTheDay(_ today: Binding<Date>) -> some View { modifier(FollowsTheDay(today: today)) }

    /// Inhalt mittig, solange er passt; bei großer Schrift wird gescrollt statt abgeschnitten.
    func fillsScreenOrScrolls() -> some View { modifier(FillOrScroll()) }
}

private struct FillOrScroll: ViewModifier {
    func body(content: Content) -> some View {
        GeometryReader { proxy in
            ScrollView {
                content.frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

private struct FollowsTheDay: ViewModifier {
    @Environment(\.scenePhase) private var scenePhase
    @Binding var today: Date

    func body(content: Content) -> some View {
        content
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in today = Date() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { today = Date() }
            }
    }
}
