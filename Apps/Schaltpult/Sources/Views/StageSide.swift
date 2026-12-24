import SwiftUI

/// Beim Fernseher auf Tafel und Apps: wer er ist – oder was jetzt zu tun ist.
struct StageSide: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(Connector.self) private var connector
    @Environment(\.dynamicTypeSize) private var size
    /// Steht statt des Gerätenamens (Tafel: „2 s halten, dann Sender wählen“).
    var hint: String?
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
            if store.needsTurnOn && saysTurnOn { line(T("tv.turnOn"), large, 16, .semibold) } else if let note = store.note { line(T(note.messageKey), large) } else if let hint { line(hint, large) } else {
                Text(store.current?.name ?? "").font(.system(size: large ? 26 : (centered ? 17 : 20), weight: .semibold)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(centered ? .center : .leading).lineLimit(2).minimumScaleFactor(0.75)
            }
        }
    }

    private func line(_ text: String, _ large: Bool, _ size: CGFloat = 15, _ weight: Font.Weight = .medium) -> some View {
        Text(text).font(.system(size: large ? 20 : size, weight: weight)).foregroundStyle(Palette.ink)
            .multilineTextAlignment(centered ? .center : .leading).lineLimit(large ? 4 : 3).minimumScaleFactor(0.75)
    }

    private func button(_ key: String, _ large: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(T(key)).font(.system(size: large ? 24 : 17, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.7)
                .foregroundStyle(Palette.onBlue).padding(.horizontal, 12)
                .frame(maxWidth: .infinity, minHeight: 44, maxHeight: 56)
                .background(Palette.blue, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(PressShrink())
    }
}
