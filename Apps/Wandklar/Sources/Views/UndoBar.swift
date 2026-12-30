import SwiftUI
import UIKit
import PhotoCore

/// Bewegungen der App: „Bewegung reduzieren“ schaltet sie aus.
@MainActor
enum Moves {
    static var soft: Animation? { UIAccessibility.isReduceMotionEnabled ? nil : .easeInOut(duration: 0.25) }
}

/// Unten über der Leiste: was gerade weg ist und „Zurücknehmen“. Läuft nicht ab; das Kreuz nimmt es weg.
struct UndoBar: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if let offer = UndoCenter.shared.offer { bar(offer) }
    }

    private func bar(_ offer: UndoCenter.Offer) -> some View {
        let layout = typeSize >= .xxxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
        return HStack(alignment: .top, spacing: 8) {
            layout {
                Text(offer.text).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink).lineLimit(3)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                Button {
                    Haptics.tick()
                    withAnimation(Moves.soft) { UndoCenter.shared.undo() }
                } label: {
                    Text(T("undo.cta")).font(Style.text(15, relativeTo: .subheadline, bold: true)).foregroundStyle(Style.ink)
                        .underline(true, color: Style.mute.opacity(0.5))
                        .fixedSize()
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("undo.action")
            }
            Button { withAnimation(Moves.soft) { UndoCenter.shared.clear() } } label: {
                Image(systemName: "xmark").font(.system(size: 14, weight: .medium)).foregroundStyle(Style.mute)
                    .frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.close"))
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.leading, Style.gutter).padding(.trailing, 8).padding(.vertical, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Style.paper)
        .overlay(alignment: .top) { Hairline() }
        .id(offer.id)
        .transition(.opacity)
        .onAppear {
            guard UndoCenter.shared.shouldAnnounce(offer.id) else { return }
            AccessibilityNotification.Announcement(offer.text + " " + T("undo.cta")).post()
        }
    }
}

/// „Abbrechen“ auf Blättern mit eigenem Speichern: Ist schon etwas eingegeben, fragt es einmal nach, statt es still zu verwerfen.
struct DraftCancel: View {
    @Environment(\.dismiss) private var dismiss
    let hasChanges: Bool
    @State private var asking = false

    var body: some View {
        Button(T("common.cancel")) { if hasChanges { asking = true } else { dismiss() } }
            .confirmationDialog(T("draft.title"), isPresented: $asking, titleVisibility: .visible) {
                Button(T("result.discard"), role: .destructive) { dismiss() }
                Button(T("draft.keep"), role: .cancel) {}
            }
    }
}
