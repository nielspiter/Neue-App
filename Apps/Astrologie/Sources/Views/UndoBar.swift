import SwiftUI
import PhotoCore

/// Unten über der Menüleiste: was gerade gelöscht wurde und „Rückgängig“.
struct UndoHost: ViewModifier {
    @Environment(UndoCenter.self) private var undo: UndoCenter?
    /// Wie bei `ClearsTabBar`: In einem `NavigationStack` kommt der Platz der Menüleiste nicht an.
    @State private var lift: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if let undo, let offer = undo.offer {
                    bar(offer.text, undo: undo).padding(.bottom, lift).id(offer.id)
                }
            }
            // Außen gemessen: Die Zeile selbst zählt nicht mit.
            .background {
                GeometryReader { geo in
                    Color.clear.onChange(of: geo.safeAreaInsets.bottom, initial: true) { _, inset in lift = inset < 60 ? 76 : 0 }
                }
            }
    }

    private func bar(_ text: String, undo: UndoCenter) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    label(text).lineLimit(1)
                    Spacer(minLength: 0)
                    undoButton(undo)
                    close(undo)
                }
                // Große Schrift, lange Sprache: Der Satz bekommt seine eigene Zeile.
                VStack(alignment: .leading, spacing: 0) {
                    label(text).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                    HStack(spacing: 12) {
                        undoButton(undo)
                        Spacer(minLength: 0)
                        close(undo)
                    }
                }
            }
            if undo.hasFailed {
                Text(T("diary.save.failed")).font(InkFont.small()).foregroundStyle(Ink.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 8)
            }
        }
        .padding(.leading, Ink.gutter)
        .padding(.trailing, 10)
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Ink.card)
        .onAppear { AccessibilityNotification.Announcement(text + ". " + T("undo.action")).post() }
    }

    private func label(_ text: String) -> some View {
        Text(text).font(InkFont.text(15)).foregroundStyle(Ink.ink)
    }

    private func undoButton(_ undo: UndoCenter) -> some View {
        Button {
            Haptics.tick()
            undo.undo()
        } label: {
            Text(T("undo.action")).font(InkFont.text(17, weight: .semibold)).foregroundStyle(Ink.midnight)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func close(_ undo: UndoCenter) -> some View {
        Button { undo.clear() } label: {
            Image(systemName: "xmark").font(.system(size: 15, weight: .semibold)).foregroundStyle(Ink.mute)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(CoreText.current("common.close"))
    }
}
