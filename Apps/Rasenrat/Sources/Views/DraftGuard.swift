import SwiftUI
import PhotoCore

/// Begonnene Eingaben gehen nie still verloren: Wurde etwas geändert, schließt Wischen das Blatt nicht mehr, und Abbrechen fragt einmal nach.
/// Ohne Änderung schließt es sofort.
extension View {
    /// Blatt mit „Abbrechen“ in der Leiste.
    func keepsDraft(_ hasChanges: Bool) -> some View { modifier(DraftGuard(hasChanges: hasChanges)) }

    /// Nur die Nachfrage, für Seiten mit eigenem Schließen-Knopf.
    func asksToDiscard(_ isAsking: Binding<Bool>, discard: @escaping () -> Void) -> some View {
        confirmationDialog(T("draft.title"), isPresented: isAsking, titleVisibility: .visible) {
            Button(T("draft.discard"), role: .destructive, action: discard)
            Button(T("draft.keep"), role: .cancel) {}
        }
    }
}

private struct DraftGuard: ViewModifier {
    @Environment(\.dismiss) private var dismiss
    let hasChanges: Bool
    @State private var isAsking = false

    func body(content: Content) -> some View {
        content
            .interactiveDismissDisabled(hasChanges)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) {
                        if hasChanges { isAsking = true } else { dismiss() }
                    }
                }
            }
            .asksToDiscard($isAsking) { dismiss() }
    }
}
