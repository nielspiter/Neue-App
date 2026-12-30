import SwiftUI
import UIKit
import PhotoCore

/// Bewegungen der App: „Bewegung reduzieren“ schaltet sie aus.
@MainActor
enum Moves {
    static var snappy: Animation? { UIAccessibility.isReduceMotionEnabled ? nil : .snappy }
    static var soft: Animation? { UIAccessibility.isReduceMotionEnabled ? nil : .easeInOut }
}

/// Unten auf der Seite: was gerade weg ist und „Zurücknehmen“. Läuft nicht ab; das Kreuz nimmt es weg.
struct UndoBar: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if let offer = UndoCenter.shared.offer { bar(offer) }
    }

    private func bar(_ offer: UndoCenter.Offer) -> some View {
        let layout = typeSize >= .xxxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
        return HStack(alignment: .top, spacing: 8) {
            layout {
                Text(offer.text).font(.subheadline).foregroundStyle(Tone.ink).lineLimit(3)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                Button {
                    Haptics.tick()
                    withAnimation(Moves.snappy) { UndoCenter.shared.undo() }
                } label: { Text(T("common.undo")).fontWeight(.semibold) }
                    .buttonStyle(TextButtonStyle())
                    .accessibilityIdentifier("undo.action")
            }
            Button { withAnimation(Moves.snappy) { UndoCenter.shared.clear() } } label: {
                Image(systemName: "xmark").font(.system(size: 14, weight: .medium)).foregroundStyle(Tone.muted)
                    .frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.close"))
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.leading, 24).padding(.trailing, 12).padding(.vertical, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Tone.page)
        .overlay(alignment: .top) { Hairline() }
        .id(offer.id)
        .transition(.opacity)
        .onAppear {
            guard UndoCenter.shared.shouldAnnounce(offer.id) else { return }
            AccessibilityNotification.Announcement(offer.text + " " + T("common.undo")).post()
        }
    }
}

extension View {
    /// Platz für „Zurücknehmen“ unter dem Inhalt der Seite.
    func undoBar() -> some View { safeAreaInset(edge: .bottom, spacing: 0) { UndoBar() } }
}

/// Schließen auf Blättern mit eigenem Speichern: Ist schon etwas eingegeben, fragt es einmal nach, statt es still zu verwerfen.
struct DraftClose: View {
    @Environment(\.dismiss) private var dismiss
    let hasChanges: Bool
    @State private var asking = false

    var body: some View {
        CloseMark(label: T("common.cancel")) { if hasChanges { asking = true } else { dismiss() } }
            .confirmationDialog(T("draft.title"), isPresented: $asking, titleVisibility: .visible) {
                Button(T("result.leave.yes"), role: .destructive) { dismiss() }
                Button(T("draft.keep"), role: .cancel) {}
            }
    }
}
