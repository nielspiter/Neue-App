import SwiftUI

/// Knöpfe nach dem Projektstandard Design: Pillenform, `filled` = schwarzer Hauptknopf, sonst weiße Pille mit feiner Linie.
/// Mindesthöhe 52 pt (Bedienung im Laden mit einer Hand).
struct ZKBlockButtonStyle: ButtonStyle {
    var filled = true
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(ZKStyle.text(16, weight: .semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(filled ? ZKStyle.onInk : ZKStyle.ink)
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(filled ? ZKStyle.ink : ZKStyle.card, in: Capsule())
            .overlay(Capsule().strokeBorder(ZKStyle.line, lineWidth: filled ? 0 : 1))
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.4)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .contentShape(Capsule())
    }
}

/// Textknopf in Akzentfarbe (Nebenwege wie „Ich weiß mehr“), mindestens 44 pt hoch.
struct ZKLinkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(ZKStyle.text(15, weight: .semibold))
            .foregroundStyle(ZKStyle.accent)
            .frame(minHeight: 44, alignment: .leading)
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(Rectangle())
    }
}

/// Kleine getönte Pille in Mandarine (12 %) für Nebenwege an einer Karte („Ich weiß mehr“, „Im Lexikon“), Blindtest v2 Nr. 6.
/// Trefffläche mindestens 44 pt hoch.
struct ZKPillButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(ZKStyle.text(15, weight: .semibold))
            .foregroundStyle(ZKStyle.accent)
            .lineLimit(1)
            .padding(.horizontal, 12).padding(.vertical, 7)
            .background(ZKStyle.accent.opacity(0.12), in: Capsule())
            .opacity(configuration.isPressed ? 0.6 : 1)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }
}
