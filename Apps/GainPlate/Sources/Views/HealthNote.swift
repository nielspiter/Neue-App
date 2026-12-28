import SwiftUI
import PhotoCore

/// Nachprüfung 28.12. (N5): Wer „trifft zu“ angegeben hat (Schwangerschaft, Stillzeit, Diabetes, Erkrankung), sieht den Hinweis
/// auf jeder Seite, auf der es um das Tagesziel geht, solange die Angabe gilt. Ohne die Angabe zeigt die Ansicht nichts.
struct HealthNote: View {
    @AppStorage(LoseHealthCheck.storageKey) private var answer = ""
    /// In einer Liste steht der Hinweis schon in einem Abschnitt und braucht keine eigene Karte.
    var inList = false
    @State private var asking = false

    var body: some View {
        if answer == LoseHealthCheck.applies {
            if inList { content } else { SurfaceOrCard(padding: GPSpace.outer) { content } }
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(T("gp408.plan.health"), systemImage: "stethoscope")
            Text(T("gp409.health.check"))
            Text(T("gp409.health.diabetes"))
            // Nach dem Ende einer Schwangerschaft muss die Angabe änderbar sein.
            Button(T("gp409.health.change")) { asking = true }
                .font(.system(.subheadline).weight(.semibold))
                .frame(minHeight: 44)
        }
        .font(.system(.subheadline))
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .confirmationDialog(T("all1.q.health.title"), isPresented: $asking, titleVisibility: .visible) {
            Button(T("all1.q.health.none")) { answer = LoseHealthCheck.none }
            Button(T("all1.q.health.applies")) { answer = LoseHealthCheck.applies }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("gp409.health.change.d"))
        }
    }
}
