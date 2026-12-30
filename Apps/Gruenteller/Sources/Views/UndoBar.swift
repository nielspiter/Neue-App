import SwiftUI
import PhotoCore

/// Am unteren Rand: was gerade gelöscht wurde und „Rückgängig“. Läuft nicht ab; das Kreuz nimmt es weg.
struct UndoBar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var undo: UndoCenter { .shared }

    var body: some View {
        ZStack {
            if let offer = undo.offer {
                bar(offer.text)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                    .id(offer.id)
            }
        }
        .clipped()
        .animation(.easeOut(duration: 0.25), value: undo.offer?.id)
    }

    private func bar(_ text: String) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                label(text).lineLimit(1)
                Spacer(minLength: 8)
                undoButton
                close
            }
            // Große Schrift, lange Sprache: Der Satz bekommt seine eigene Zeile.
            VStack(alignment: .leading, spacing: 6) {
                label(text).fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 12) {
                    undoButton
                    Spacer(minLength: 8)
                    close
                }
            }
        }
        .padding(.horizontal, Gruen.margin)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Gruen.page)
        .overlay(alignment: .top) { Rule() }
        .onAppear { AccessibilityNotification.Announcement("\(text). \(T("undo.action"))").post() }
    }

    private func label(_ text: String) -> some View {
        Text(text).font(.body).foregroundStyle(Gruen.ink)
    }

    private var undoButton: some View {
        Button(T("undo.action")) {
            Haptics.tick()
            undo.undo()
        }
        .buttonStyle(PillButtonStyle())
        .accessibilityIdentifier("undo.action")
    }

    private var close: some View {
        Button { undo.clear() } label: { RoundSymbol(systemImage: "xmark") }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.close"))
    }
}
