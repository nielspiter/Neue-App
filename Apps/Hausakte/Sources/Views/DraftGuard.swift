import SwiftUI

/// Begonnene Eingaben gehen nie still verloren: Wurde etwas geändert, schließt Wischen das Blatt nicht mehr, und „Abbrechen“ fragt
/// einmal nach. Ohne Änderung schließt es sofort. Für Blätter mit eigenem „Sichern“.
extension View {
    @MainActor
    func keepsDraft(_ hasChanges: Bool) -> some View { modifier(DraftGuard(hasChanges: hasChanges)) }
}

private struct DraftGuard: ViewModifier {
    @Environment(\.dismiss) private var dismiss
    let hasChanges: Bool
    @State private var asking = false

    func body(content: Content) -> some View {
        content
            .interactiveDismissDisabled(hasChanges)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) {
                        if hasChanges { asking = true } else { dismiss() }
                    }
                    .confirmationDialog(T("pages.discard.title"), isPresented: $asking, titleVisibility: .visible) {
                        Button(T("common.discard"), role: .destructive) { dismiss() }
                        Button(T("common.cancel"), role: .cancel) {}
                    }
                }
            }
    }
}
