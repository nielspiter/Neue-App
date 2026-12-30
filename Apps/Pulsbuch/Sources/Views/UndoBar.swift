import SwiftUI
import PhotoCore

/// Unter dem Inhalt: was gerade gelöscht wurde und „Rückgängig“. Läuft nicht ab; das Kreuz nimmt es weg.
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
                Text(T("entry.failed.message")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 10)
            }
        }
        .padding(.leading, Praxis.gutter)
        .padding(.trailing, 10)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Praxis.card)
        .overlay(alignment: .top) { Rectangle().fill(Praxis.line).frame(height: 1) }
        .onAppear {
            guard undo.shouldAnnounce() else { return }
            AccessibilityNotification.Announcement("\(text). \(T("undo.action"))").post()
        }
    }

    private func label(_ text: String) -> some View {
        Text(text).font(Praxis.text(17)).foregroundStyle(Praxis.ink).fixedSize(horizontal: false, vertical: true)
    }

    private var undoButton: some View {
        Button(T("undo.action")) {
            Haptics.tick()
            undo.undo()
        }
        .buttonStyle(QuietButtonStyle())
        .accessibilityIdentifier("undo.action")
    }

    private var close: some View {
        Button { undo.clear() } label: {
            Image(systemName: "xmark").font(Praxis.text(15, .semibold, max: 24)).foregroundStyle(Praxis.mute)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
        .accessibilityIdentifier("undo.close")
    }
}

/// An anderer Stelle weitergemacht (anderer Reiter, neue Seite, andere Person): Das Angebot „Rückgängig“ hat ausgedient. Eine Seite zu
/// schließen, nimmt es nicht weg.
struct UndoEnds: ViewModifier {
    let tab: String
    let opened: String?
    let person: String
    @Environment(UndoCenter.self) private var undo

    func body(content: Content) -> some View {
        content
            .onChange(of: tab) { _, _ in undo.clear() }
            .onChange(of: opened) { _, page in if page != nil { undo.clear() } }
            .onChange(of: person) { _, _ in undo.clear() }
    }
}
