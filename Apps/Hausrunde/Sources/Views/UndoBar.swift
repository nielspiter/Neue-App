import SwiftUI
import PhotoCore

/// Über der Menüleiste: was gerade gelöscht wurde und „Rückgängig“. Läuft nicht ab; das Kreuz nimmt es weg.
struct UndoBar: View {
    @Environment(UndoCenter.self) private var undo
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        ZStack {
            if let offer = undo.offer {
                bar(offer.text)
                    .transition(still ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                    .id(offer.id)
            }
        }
        .clipped()
        .animation(.easeOut(duration: 0.2), value: undo.offer?.id)
    }

    private func bar(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) {
                    words(text).lineLimit(1)
                    Spacer(minLength: 0)
                    action
                    close
                }
                // Große Schrift, langer Name: Der Satz bekommt seine eigene Zeile.
                VStack(alignment: .leading, spacing: 4) {
                    words(text).fixedSize(horizontal: false, vertical: true).padding(.top, 6)
                    HStack(spacing: 10) {
                        action
                        Spacer(minLength: 0)
                        close
                    }
                }
            }
            if undo.hasFailed {
                Text(T("keep.failed.text")).font(S.text(15)).foregroundStyle(S.warn).fixedSize(horizontal: false, vertical: true).padding(.vertical, 6)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .padding(.leading, 16).padding(.trailing, 6).padding(.vertical, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(S.bg)
        .overlay(alignment: .top) { Hairline() }
        .onAppear { AccessibilityNotification.Announcement("\(text). \(T("undo.action"))").post() }
    }

    private func words(_ text: String) -> some View { Text(verbatim: text).font(S.text(16)).foregroundStyle(S.ink) }

    private var action: some View {
        Button(T("undo.action")) {
            Haptics.tick()
            undo.undo()
        }
        .buttonStyle(OutlineButtonStyle(hugs: true))
    }

    private var close: some View {
        Button { undo.clear() } label: {
            Image(systemName: "xmark").font(.system(size: 15, weight: .semibold)).foregroundStyle(S.sub)
                .frame(width: 44, height: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("core.common.close"))
    }
}
