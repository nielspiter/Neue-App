import SwiftUI
import PhotoCore

/// Über den unteren Knöpfen: was gerade gelöscht wurde und „Rückgängig“. Läuft nicht ab; das Kreuz nimmt es weg.
struct UndoBar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var failed = false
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
        .saveFailedAlert($failed)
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
            VStack(alignment: .leading, spacing: 4) {
                label(text).fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 12) {
                    undoButton
                    Spacer(minLength: 8)
                    close
                }
            }
        }
        .padding(.horizontal, Metric.margin)
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Tone.ground)
        .overlay(alignment: .top) { Hairline() }
        .onAppear { AccessibilityNotification.Announcement("\(text). \(T("undo.action"))").post() }
    }

    private func label(_ text: String) -> some View {
        Text(text).font(.body).foregroundStyle(Tone.text)
    }

    private var undoButton: some View {
        Button(T("undo.action")) {
            Haptics.tick()
            if !undo.undo() { failed = true }
        }
        .font(.body.weight(.semibold))
        .foregroundStyle(Tone.ink)
        .frame(minHeight: 44)
        .buttonStyle(.plain)
        .accessibilityIdentifier("undo.action")
    }

    private var close: some View {
        Button { undo.clear() } label: {
            Image(systemName: "xmark")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Tone.mute)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
    }
}
