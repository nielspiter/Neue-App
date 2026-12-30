import SwiftUI

/// Stand eines Formulars für eine Fahrt: Damit erkennt die App, ob seit dem Öffnen etwas geändert wurde.
struct TripEntry: Equatable {
    var trip: Trip
    var start: Date
    var end: Date
    var timeSet: Bool
    var reason: String
}

/// Begonnene Eingaben gehen nie still verloren: Wurde etwas geändert, schließt Wischen das Blatt nicht mehr,
/// und das X fragt einmal nach (`asking`). Ohne Änderung schließt beides sofort.
extension View {
    func keepsDraft(_ hasChanges: Bool, asking: Binding<Bool>, discard: @escaping () -> Void) -> some View {
        interactiveDismissDisabled(hasChanges)
            .confirmationDialog(T("draft.title"), isPresented: asking, titleVisibility: .visible) {
                Button(T("draft.discard"), role: .destructive, action: discard)
                Button(T("draft.keep"), role: .cancel) {}
            }
    }
}
