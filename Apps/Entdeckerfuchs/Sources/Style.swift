import Combine
import SwiftUI
import UIKit

/// Farben und Formen der App: kühles Himmelblau, eine Aktionsfarbe. Die Farben des Baus stehen in `Scenes.swift`.
extension Color {
    static let foxOrange = Color(uiColor: UIColor(red: 0xD9 / 255, green: 0x48 / 255, blue: 0x0F / 255, alpha: 1))
    static let foxInk = adaptive(light: 0x1B1F3B, dark: 0xF4F5FA)
    static let foxQuiet = adaptive(light: 0x565C73, dark: 0xB4B8C8)
    /// Leiste unten.
    static let foxBar = adaptive(light: 0xFFFFFF, dark: 0x0C0F1C)
    /// Zweite Knöpfe.
    static let foxSky = adaptive(light: 0xD9ECFF, dark: 0x3A4570)
    static let foxLine = adaptive(light: 0xE3E8F2, dark: 0x434D73)
    /// Ränder von Eingabefeldern und leeren Auswahlkreisen.
    static let foxOutline = adaptive(light: 0x7D87A3, dark: 0x8C97BD)
    static let foxDisabled = adaptive(light: 0xDDE3EE, dark: 0x2A3150)
    static let foxDisabledText = adaptive(light: 0x5F6780, dark: 0xA3ABC4)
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

/// Der eine Hauptknopf je Bildschirm: flache Kapsel, orange, weiße Schrift.
struct FoxButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    var height: CGFloat = 64
    /// Die neue Gestaltung nimmt das kräftigere `foxDeep`.
    var fill = Color.foxOrange

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.fox(.title3, .heavy))
            .multilineTextAlignment(.center)
            .foregroundStyle(isEnabled ? Color.white : Color.foxDisabledText)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: height)
            // Bei den größten Schriften bleibt der Knopf ein Knopf und füllt nicht die halbe Seite.
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .background(isEnabled ? fill : Color.foxDisabled, in: RoundedRectangle(cornerRadius: height / 2, style: .continuous))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

/// Zweiter Knopf: helles Blau, dunkle Schrift. Auf der Erde weiß wie eine Kammer, sonst verschwände er im Hellblau.
struct SkyButtonStyle: ButtonStyle {
    var height: CGFloat = 56
    var onEarth = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.fox(.headline, .bold))
            .multilineTextAlignment(.center)
            .foregroundStyle(Color.foxInk)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: height)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .background(onEarth ? Color.room : Color.foxSky, in: RoundedRectangle(cornerRadius: height / 2, style: .continuous))
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

/// Unauffälliger Textknopf mit voller Tippfläche.
struct QuietButtonStyle: ButtonStyle {
    /// Auf der Erde in voller Schriftfarbe, sonst wäre der Kontrast zu schwach.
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

/// Beschriftung jedes Knopfs, der ein Foto macht: immer Kamera und Text.
struct PhotoLabel: View {
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "camera").accessibilityHidden(true)
            Text(text).lineLimit(2).minimumScaleFactor(0.7)
        }
    }
}

/// Runder Schließen-Knopf (44 Punkt).
struct CloseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.foxInk)
                .frame(width: 44, height: 44)
                .background(Color.foxSky, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
    }
}

extension View {
    func foxBackground() -> some View { background(Color.burrowSky.ignoresSafeArea()) }

    /// Farbe hinter der Uhr, damit beim Blättern kein Text darunter durchläuft.
    func topBar(_ color: Color) -> some View {
        overlay(alignment: .top) { Color.clear.frame(height: 1).background(color, ignoresSafeAreaEdges: .top) }
    }

    /// Hält das Datum aktuell: um Mitternacht und wenn die App wieder nach vorn kommt.
    func followsTheDay(_ today: Binding<Date>) -> some View { modifier(FollowsTheDay(today: today)) }

}

/// „Vorlesen“ als Kapsel, 44 Punkt hoch. Läuft die Stimme, steht dort „Stopp“.
struct ReadCapsule: View {
    let reader: ReadAloud
    let parts: [ReadAloud.Part]
    var onEarth = false
    /// Innenabstand links und rechts.
    var inset: CGFloat = 16

    var body: some View {
        let title = T(reader.isSpeaking ? "read.stop" : "read.start")
        Button { reader.toggle(parts) } label: {
            HStack(spacing: 8) {
                Image(systemName: reader.isSpeaking ? "stop.fill" : "speaker.wave.2")
                // Ein einzelnes Wort wird bei sehr großer Schrift kleiner statt abgeschnitten, mehrere dürfen umbrechen.
                Text(title).lineLimit(title.contains(" ") ? 2 : 1).minimumScaleFactor(0.6)
            }
            .font(.fox(.headline, .heavy))
            .foregroundStyle(Color.foxInk)
            .padding(.horizontal, inset)
            .padding(.vertical, 6)
            .frame(minHeight: 44)
            .background(onEarth ? Color.room : Color.foxSky, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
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
