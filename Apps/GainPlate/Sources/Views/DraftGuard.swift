import SwiftUI
import PhotoCore

/// Begonnene Eingaben gehen nie still verloren: Wurde etwas geändert, schließt Wischen das Blatt nicht mehr, und „Abbrechen“
/// fragt einmal nach. Ohne Änderung schließt es sofort. Für Blätter mit eigenem Speichern.
extension View {
    /// `isPage`: auf einer aufgeschobenen Seite steht „Abbrechen“ erst nach einer Änderung da und ersetzt so lange „Zurück“.
    @MainActor
    func keepsDraft(_ hasChanges: Bool, isPage: Bool = false) -> some View {
        modifier(DraftGuard(hasChanges: hasChanges, isPage: isPage))
    }
}

private struct DraftGuard: ViewModifier {
    @Environment(\.dismiss) private var dismiss
    let hasChanges: Bool
    let isPage: Bool
    @State private var asking = false

    func body(content: Content) -> some View {
        content
            .interactiveDismissDisabled(hasChanges)
            .navigationBarBackButtonHidden(isPage && hasChanges)
            .toolbar {
                if hasChanges || !isPage {
                    ToolbarItem(placement: .cancellationAction) { cancelButton }
                }
            }
    }

    private var cancelButton: some View {
        Button(T("common.cancel")) {
            if hasChanges { asking = true } else { dismiss() }
        }
        .confirmationDialog(T("draft.title"), isPresented: $asking, titleVisibility: .visible) {
            Button(T("dec5.recipe.discard"), role: .destructive) { dismiss() }
            Button(T("draft.keep"), role: .cancel) {}
        }
    }
}
