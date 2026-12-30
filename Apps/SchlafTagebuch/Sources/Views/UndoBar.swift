import SwiftUI
import PhotoCore

/// Über der Menüleiste: was gerade gelöscht wurde und „Rückgängig“. Läuft nicht ab; das Kreuz nimmt es weg.
struct UndoBar: View {
    @Environment(UndoCenter.self) private var undo
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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
            if undo.hasFailed {
                Text(T("diary.savefailed")).font(Typo.text(15)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 10)
            }
        }
        .padding(.leading, Metrics.side)
        .padding(.trailing, 10)
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.card)
        .onAppear { UIAccessibility.post(notification: .announcement, argument: text + ". " + T("undo.action")) }
    }

    private func label(_ text: String) -> some View {
        Text(text).font(Typo.text(16)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
    }

    private var undoButton: some View {
        WordButton(text: T("undo.action")) {
            Haptics.tick()
            undo.undo()
        }
    }

    private var close: some View {
        Button { undo.clear() } label: {
            Image(systemName: "xmark").font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.muted)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("undo.close"))
    }
}

/// An anderer Stelle weitergemacht (anderer Reiter, neue Seite, es klingelt, App verlassen): Das Angebot „Rückgängig“ hat ausgedient. Eine
/// Seite zu schließen, nimmt es nicht weg.
struct UndoEnds: ViewModifier {
    let tab: String
    /// Kennung des offenen Eintrags oder der laufenden Nacht.
    let opened: UUID?
    let hasRung: Bool
    @Environment(UndoCenter.self) private var undo
    @Environment(\.scenePhase) private var scenePhase

    func body(content: Content) -> some View {
        content
            .onChange(of: tab) { _, _ in undo.clear() }
            .onChange(of: opened) { _, page in if page != nil { undo.clear() } }
            .onChange(of: hasRung) { _, rings in if rings { undo.clear() } }
            .onChange(of: scenePhase) { _, phase in if phase == .background { undo.clear() } }
    }
}
