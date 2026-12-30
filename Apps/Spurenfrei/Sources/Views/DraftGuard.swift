import SwiftUI
import PhotoCore

/// Begonnene Eingaben gehen nie still verloren: Steht schon etwas da, schließt Wischen das Blatt nicht mehr, und
/// „Abbrechen“ fragt einmal nach. Leer schließt es sofort. Für Blätter mit eigenem Sichern.
extension View {
    @MainActor
    func keepsDraft(_ hasChanges: Bool) -> some View {
        modifier(DraftGuard(hasChanges: hasChanges))
    }
}

private struct DraftGuard: ViewModifier {
    @Environment(\.dismiss) private var dismiss
    let hasChanges: Bool
    @State private var asking = false

    func body(content: Content) -> some View {
        content
            .interactiveDismissDisabled(hasChanges)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { cancelButton }
            }
    }

    private var cancelButton: some View {
        Button(T("common.cancel")) {
            if hasChanges { asking = true } else { dismiss() }
        }
        .confirmationDialog(T("draft.title"), isPresented: $asking, titleVisibility: .visible) {
            Button(T("draft.discard"), role: .destructive) { dismiss() }
            Button(T("draft.keep"), role: .cancel) {}
        }
    }
}
