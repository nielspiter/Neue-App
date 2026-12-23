import SwiftUI

/// Kopf von Tafel und Apps: links der Fernseher, rechts daneben wer er ist – oder was jetzt zu tun ist.
struct StageSide: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(Connector.self) private var connector
    @Environment(\.dynamicTypeSize) private var size
    /// Steht statt des Gerätenamens (Tafel: „2 s halten, dann Sender wählen“).
    var hint: String?

    var body: some View {
        let large = size.isAccessibilitySize
        switch store.link {
        case .silent: button("check.open", large) { nav.open(.check) }
        case .unpaired: button("pult.pair", large) { connector.repair(store.current) }
        case .ready:
            if let note = store.note { line(T(note.messageKey), large) } else if let hint { line(hint, large) } else {
                Text(store.current?.name ?? "").font(.system(size: large ? 26 : 20, weight: .semibold)).foregroundStyle(Palette.ink)
                    .lineLimit(2).minimumScaleFactor(0.75)
            }
        }
    }

    private func line(_ text: String, _ large: Bool) -> some View {
        Text(text).font(.system(size: large ? 20 : 15, weight: .medium)).foregroundStyle(Palette.ink)
            .lineLimit(large ? 4 : 3).minimumScaleFactor(0.75)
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
