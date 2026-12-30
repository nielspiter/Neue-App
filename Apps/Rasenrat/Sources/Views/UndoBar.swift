import SwiftUI
import PhotoCore

/// Über der Leiste: was gerade geschehen ist und „Rückgängig machen“. Läuft nicht ab; das Kreuz nimmt es weg.
struct UndoBar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let undo = UndoCenter.shared
        ZStack {
            if let offer = undo.offer {
                bar(offer.text, failed: undo.hasFailed)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                    .id(offer.id)
            }
        }
        .clipped()
        .animation(.easeOut(duration: 0.25), value: undo.offer?.id)
    }

    private func bar(_ text: String, failed: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    label(text).lineLimit(1)
                    Spacer(minLength: 0)
                    undoButton
                    close
                }
                // Große Schrift, lange Sprache: Der Satz bekommt seine eigene Zeile.
                VStack(alignment: .leading, spacing: 0) {
                    label(text).padding(.top, 8)
                    HStack(spacing: 12) {
                        undoButton
                        Spacer(minLength: 0)
                        close
                    }
                }
            }
            if failed {
                Text(T("undo.failed")).font(.subheadline).foregroundStyle(Rasen.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 10)
            }
        }
        .padding(.leading, Rasen.margin)
        .padding(.trailing, 10)
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Rasen.soft)
        .overlay(alignment: .top) { Hairline() }
        .onAppear {
            guard UndoCenter.shared.shouldAnnounce() else { return }
            AccessibilityNotification.Announcement("\(text). \(T("undo.action"))").post()
        }
    }

    private func label(_ text: String) -> some View {
        Text(text).font(.body).foregroundStyle(Rasen.ink).fixedSize(horizontal: false, vertical: true)
    }

    private var undoButton: some View {
        Button(T("undo.action")) {
            Haptics.tick()
            UndoCenter.shared.undo()
        }
        .font(.body.weight(.semibold))
        .foregroundStyle(Rasen.ink)
        .underline()
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .buttonStyle(.plain)
        .accessibilityIdentifier("undo.action")
    }

    private var close: some View {
        Button { UndoCenter.shared.clear() } label: {
            Image(systemName: "xmark").font(.footnote.weight(.semibold)).foregroundStyle(Rasen.mute)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
        .accessibilityIdentifier("undo.close")
    }
}

extension View {
    /// Zeile „Rückgängig machen“ am unteren Rand; der Inhalt endet darüber. Ohne Angebot nimmt sie keinen Platz weg.
    func offersUndo() -> some View { modifier(UndoRoom()) }
}

/// Der Rand gilt auch für einen `NavigationStack` mit festen Knöpfen; `safeAreaInset` würde an ihm enden und die Zeile läge über den Knöpfen.
private struct UndoRoom: ViewModifier {
    @State private var height: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .padding(.bottom, height)
            .overlay(alignment: .bottom) {
                UndoBar().background {
                    GeometryReader { proxy in
                        Color.clear.onChange(of: proxy.size.height, initial: true) { _, new in height = new }
                    }
                }
            }
    }
}
