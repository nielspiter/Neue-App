import SwiftUI

/// Knöpfe im Stil „Zutatenverzeichnis“: rechteckige Blöcke ohne Rundung und Schatten.
/// `filled` = schwarzer Hauptknopf, sonst Rahmen-Knopf. Mindesthöhe 52 pt (Bedienung im Laden mit einer Hand).
struct ZKBlockButtonStyle: ButtonStyle {
    var filled = true
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(ZKStyle.label(15))
            .tracking(1.0)
            .textCase(.uppercase)
            .multilineTextAlignment(.center)
            .foregroundStyle(filled ? ZKStyle.onInk : ZKStyle.ink)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(filled ? ZKStyle.ink : ZKStyle.paper)
            .overlay(Rectangle().strokeBorder(ZKStyle.ink, lineWidth: filled ? 0 : 2))
            .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.4)
            .contentShape(Rectangle())
    }
}

/// Textknopf mit Unterstreichung (Nebenwege wie „Ich weiß mehr“), mindestens 44 pt hoch.
struct ZKLinkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(ZKStyle.text(15, weight: .semibold))
            .underline()
            .foregroundStyle(ZKStyle.ink)
            .frame(minHeight: 44, alignment: .leading)
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(Rectangle())
    }
}
