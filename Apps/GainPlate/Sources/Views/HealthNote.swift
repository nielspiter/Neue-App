import SwiftUI
import PhotoCore

/// Gesundheits-Angabe auf dem Plan und auf jeder Seite, auf der es um das Tagesziel geht (Nachprüfung 28.12., N5 und N6).
/// „Trifft zu“ (Schwangerschaft, Stillzeit, Diabetes, Erkrankung) zeigt den ganzen Hinweis, solange die Angabe gilt.
/// „Nichts davon“ und „nie geantwortet“ zeigen eine kurze Zeile ohne Warnung: Wer später schwanger wird oder erkrankt, kann es
/// hier angeben. In jedem Fall öffnet ein Tipp dieselbe Frage wie im Fragebogen.
struct HealthNote: View {
    @AppStorage(LoseHealthCheck.storageKey) private var answer = ""
    /// In einer Liste steht der Hinweis schon in einem Abschnitt und braucht keine eigene Karte.
    var inList = false
    @State private var asking = false

    var body: some View {
        // Ein fester Rahmen: Die Frage hängt an ihm und nicht an einem Inhalt, der mit der Antwort wechselt.
        VStack(alignment: .leading, spacing: 0) {
            if inList { content } else { SurfaceOrCard(padding: GPSpace.outer) { content } }
        }
        .confirmationDialog(T("all1.q.health.title"), isPresented: $asking, titleVisibility: .visible) {
            Button(T("all1.q.health.none")) { answer = LoseHealthCheck.none }
            Button(T("all1.q.health.applies")) { answer = LoseHealthCheck.applies }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("all1.q.health.sub"))
        }
    }

    @ViewBuilder
    private var content: some View {
        if answer == LoseHealthCheck.applies { note } else { row }
    }

    private var note: some View {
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
    }

    private var row: some View {
        Button { asking = true } label: {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("gp410.health.row")).font(.system(.subheadline).weight(.semibold)).foregroundStyle(.primary)
                    Text(T(Self.stateKey(answer))).font(.system(.footnote)).foregroundStyle(Color.surfaceSecondary)
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.surfaceSecondary)
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("gp409.health.change"))
    }

    /// Zeile unter dem Titel, solange nichts zutrifft.
    static func stateKey(_ answer: String) -> String {
        answer == LoseHealthCheck.none ? "gp410.health.none" : "gp410.health.open"
    }
}
