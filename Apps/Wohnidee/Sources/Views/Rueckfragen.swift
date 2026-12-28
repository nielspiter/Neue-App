import SwiftUI
import PhotoCore

/// Fragt nur nach, wenn wirklich etwas ungesichert ist; dann schließt auch Wischen das Blatt nicht mehr.
private struct Ungesichert: ViewModifier {
    let hasChanges: Bool
    @Binding var asks: Bool
    let onDiscard: () -> Void

    func body(content: Content) -> some View {
        content
            .interactiveDismissDisabled(hasChanges)
            .confirmationDialog(T("layout.discard.q"), isPresented: $asks, titleVisibility: .visible) {
                Button(T("layout.discard"), role: .destructive, action: onDiscard)
                Button(T("common.cancel"), role: .cancel) {}
            }
    }
}

/// Etwas Gekauftes wird zurückgenommen: aus der Liste oder weil der Schritt wieder offen sein soll.
struct KaufFrage: Identifiable {
    let room: SavedRoom
    let index: Int
    /// Der Schritt war erledigt und soll wieder offen sein.
    let isReopening: Bool
    var id: String { "\(room.id.uuidString)-\(index)-\(isReopening)" }

    var change: InteriorProposal.Change? { room.step(at: index) }

    var title: String {
        if isReopening { return T("reopen.q", change?.title ?? "") }
        return T("buy.remove.q", (change?.paid ?? 0).euro)
    }

    var message: String {
        if !isReopening { return T("buy.remove.d", change?.title ?? "") }
        return change?.paid.map { T("reopen.paid.d", $0.euro) } ?? ""
    }
}

private struct KaufRueckfrage: ViewModifier {
    @Binding var question: KaufFrage?
    let onChange: () -> Void

    func body(content: Content) -> some View {
        content.confirmationDialog(
            question?.title ?? "", isPresented: Binding(get: { question != nil }, set: { if !$0 { question = nil } }),
            titleVisibility: .visible, presenting: question
        ) { asked in
            if asked.isReopening {
                Button(T("reopen.keep")) {
                    asked.room.reopenKeepingPurchase(at: asked.index)
                    onChange()
                }
            }
            Button(asked.isReopening ? T("reopen.remove") : T("buy.remove"), role: asked.change?.paid == nil ? nil : .destructive) {
                asked.room.takeBack(at: asked.index)
                onChange()
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { asked in
            if !asked.message.isEmpty { Text(asked.message) }
        }
    }
}

extension View {
    func ungesichert(_ hasChanges: Bool, asks: Binding<Bool>, onDiscard: @escaping () -> Void) -> some View {
        modifier(Ungesichert(hasChanges: hasChanges, asks: asks, onDiscard: onDiscard))
    }

    func kaufRueckfrage(_ question: Binding<KaufFrage?>, onChange: @escaping () -> Void) -> some View {
        modifier(KaufRueckfrage(question: question, onChange: onChange))
    }
}
