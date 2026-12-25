import SwiftUI

/// Beim Fernseher auf Tafel und Apps: wer er ist – oder was jetzt zu tun ist.
struct StageSide: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(Connector.self) private var connector
    @Environment(\.dynamicTypeSize) private var size
    /// Steht statt des Gerätenamens (Tafel: „Schloss 2 Sekunden halten …“).
    var hint: String?
    /// Tafel: Sie hat keine Stumm-Taste. Ist der Ton aus, steht hier der Weg zurück.
    var offersSound = false
    /// Unter dem Fernseher statt daneben.
    var centered = false
    /// Auf der Tafel steht „Am Fernseher einschalten“ schon groß an der Stelle der Taste: Hier bleibt der Name.
    var saysTurnOn = true

    var body: some View {
        let large = size.isAccessibilitySize
        switch store.link {
        case .silent: button("check.open", large) { nav.open(.check) }
        case .unpaired: button("pult.pair", large) { connector.repair(store.current) }
        case .ready:
            if store.needsTurnOn && saysTurnOn { line(T("tv.turnOn"), large, 16, .semibold) } else { ready(large) }
        }
    }

    @ViewBuilder private func ready(_ large: Bool) -> some View {
        // Unter dem Fernseher (kleines iPhone) steht ein Fehler schon in ihm: Die Taste bleibt.
        if let note = store.note, !(offersSound && centered) { line(T(note.messageKey), large) } else if offersSound {
            button(store.unmuteKey, large, look: (Palette.sound, Palette.onSound, 18)) { store.press(.mute) }
        } else if let hint { line(hint, large, 17) } else {
            Text(store.current?.name ?? "").font(.system(size: large ? 26 : (centered ? 17 : 20), weight: .semibold)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(centered ? .center : .leading).lineLimit(2).minimumScaleFactor(0.75)
        }
    }

    private func line(_ text: String, _ large: Bool, _ size: CGFloat = 15, _ weight: Font.Weight = .medium) -> some View {
        Text(text).font(.system(size: large ? 20 : size, weight: weight)).foregroundStyle(Palette.ink)
            .multilineTextAlignment(centered ? .center : .leading).lineLimit(large ? 4 : 3).minimumScaleFactor(0.75)
    }

    private func button(_ key: String, _ large: Bool, look: (fill: Color, ink: Color, size: CGFloat) = (Palette.blue, Palette.onBlue, 17), action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(T(key)).font(.system(size: large ? 24 : look.size, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.7)
                .foregroundStyle(look.ink).padding(.horizontal, 12)
                .frame(maxWidth: .infinity, minHeight: 44, maxHeight: 56)
                .background(look.fill, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(PressShrink())
    }
}
